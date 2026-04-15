unit uBackup.Cloud;


interface
uses
  System.SysUtils, Winapi.Windows, IOUtils, System.StrUtils;



type
  TCloudPresence = (
    cpUnknown,
    cpLocal,
    cpPartial,
    cpCloudOnly
  );

  TCloudFileState = record
    FileAttributes: DWORD;
    PlaceholderState: Cardinal;

    IsPlaceholder: Boolean;
    IsInSync: Boolean;
    IsPartial: Boolean;
    IsPartiallyOnDisk: Boolean;

    IsPinned: Boolean;
    IsUnpinned: Boolean;
    IsOffline: Boolean;
    IsRecallOnDataAccess: Boolean;

    Presence: TCloudPresence;
    UsedCfApi: Boolean;
    IsWinPEFallback: Boolean;
  end;

  const
  FILE_ATTRIBUTE_PINNED                = $00080000;
  FILE_ATTRIBUTE_UNPINNED              = $00100000;
  FILE_ATTRIBUTE_RECALL_ON_OPEN        = $00040000;
  FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS = $00400000;

  CF_PLACEHOLDER_STATE_NO_STATES         = $00000000;
  CF_PLACEHOLDER_STATE_PLACEHOLDER       = $00000001;
  CF_PLACEHOLDER_STATE_SYNC_ROOT         = $00000002;
  CF_PLACEHOLDER_STATE_ESSENTIAL_PROP_PRESENT = $00000004;
  CF_PLACEHOLDER_STATE_IN_SYNC           = $00000008;
  CF_PLACEHOLDER_STATE_PARTIAL           = $00000010;
  CF_PLACEHOLDER_STATE_PARTIALLY_ON_DISK = $00000020;

type
  TCfGetPlaceholderStateFromFindData = function(
    FindData: PWin32FindDataW
  ): Cardinal; stdcall;

var
  G_CldApi: HMODULE = 0;
  G_CfGetPlaceholderStateFromFindData: TCfGetPlaceholderStateFromFindData = nil;

type
  TEstimateOptions = record
    SkipJunkFiles: Boolean;
    SkipCloudOnlyFiles: Boolean;
  end;


implementation


function IsRunningInWinPE: Boolean;
var
  Buf: array[0..MAX_PATH] of Char;
  S: string;
begin
  Result := False;

  if GetWindowsDirectory(Buf, MAX_PATH) = 0 then
    Exit;

  S := UpperCase(string(Buf));
  Result := StartsText('X:\WINDOWS', S);
end;

function EnsureCfApiLoaded: Boolean;
begin
  if Assigned(G_CfGetPlaceholderStateFromFindData) then
    Exit(True);

  if G_CldApi = 0 then
    G_CldApi := LoadLibrary('cldapi.dll');

  if G_CldApi <> 0 then
G_CfGetPlaceholderStateFromFindData :=
  TCfGetPlaceholderStateFromFindData(
    GetProcAddress(G_CldApi, 'CfGetPlaceholderStateFromFindData')
  );

  Result := Assigned(G_CfGetPlaceholderStateFromFindData);
end;

function GetCloudFileStateFromFindDataSafe(const FD: WIN32_FIND_DATAW;
  out State: TCloudFileState): Boolean;
var
  Attr: DWORD;
  PState: Cardinal;
  InWinPE: Boolean;
begin
  FillChar(State, SizeOf(State), 0);
  Result := True;

  Attr := FD.dwFileAttributes;
  State.FileAttributes := Attr;

  State.IsPinned := (Attr and FILE_ATTRIBUTE_PINNED) <> 0;
  State.IsUnpinned := (Attr and FILE_ATTRIBUTE_UNPINNED) <> 0;
  State.IsOffline := (Attr and FILE_ATTRIBUTE_OFFLINE) <> 0;
  State.IsRecallOnDataAccess := (Attr and FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS) <> 0;

  InWinPE := IsRunningInWinPE;
  State.IsWinPEFallback := InWinPE;

  // 기본값
  State.PlaceholderState := CF_PLACEHOLDER_STATE_NO_STATES;
  State.UsedCfApi := False;
  State.Presence := cpUnknown;

  // 1) 일반 Windows에서는 가능하면 CFAPI 사용
  if (not InWinPE) and EnsureCfApiLoaded then
  begin
    PState := G_CfGetPlaceholderStateFromFindData(@FD);
    State.PlaceholderState := PState;
    State.UsedCfApi := True;

    State.IsPlaceholder := (PState and CF_PLACEHOLDER_STATE_PLACEHOLDER) <> 0;
    State.IsInSync := (PState and CF_PLACEHOLDER_STATE_IN_SYNC) <> 0;
    State.IsPartial := (PState and CF_PLACEHOLDER_STATE_PARTIAL) <> 0;
    State.IsPartiallyOnDisk := (PState and CF_PLACEHOLDER_STATE_PARTIALLY_ON_DISK) <> 0;

    // 정밀 분류
    if State.IsPlaceholder then
    begin
      if State.IsPartiallyOnDisk or State.IsPartial then
        State.Presence := cpPartial
      else if State.IsRecallOnDataAccess or State.IsOffline or State.IsUnpinned then
        State.Presence := cpCloudOnly
      else
        State.Presence := cpLocal;
    end
    else
    begin
      if State.IsRecallOnDataAccess or State.IsOffline then
        State.Presence := cpCloudOnly
      else
        State.Presence := cpLocal;
    end;

    // pinned면 로컬 유지 의도
    if State.IsPinned and (State.Presence = cpCloudOnly) then
      State.Presence := cpPartial;

    Exit;
  end;

  // 2) WinPE / CFAPI 없음: 보수적 fallback
  // recall/offline이면 cloud-only 쪽으로 보고,
  // pinned면 local,
  // unpinned만 있으면 unknown 쪽으로 둠
  if State.IsRecallOnDataAccess or State.IsOffline then
    State.Presence := cpCloudOnly
  else if State.IsPinned then
    State.Presence := cpLocal
  else if State.IsUnpinned then
    State.Presence := cpUnknown
  else
    State.Presence := cpLocal;
end;

function ShouldSkipByCloudPolicySafe(const FD: WIN32_FIND_DATAW;
  const Opt: TEstimateOptions; out CloudState: TCloudFileState): Boolean;
begin
  Result := False;

  GetCloudFileStateFromFindDataSafe(FD, CloudState);

  // 정확히 cloud-only로 판명된 경우만 제외
  if Opt.SkipCloudOnlyFiles and (CloudState.Presence = cpCloudOnly) then
    Exit(True);

  // WinPE fallback에서 cpUnknown은 제외하지 않음
end;

function CloudPresenceToString(P: TCloudPresence): string;
begin
  case P of
    cpUnknown:   Result := 'Unknown';
    cpLocal:     Result := 'Local';
    cpPartial:   Result := 'Partial';
    cpCloudOnly: Result := 'CloudOnly';
  else
    Result := 'Unknown';
  end;
end;

{
finalization
  if G_CldApi <> 0 then
    FreeLibrary(G_CldApi);
 }


end.
