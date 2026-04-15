unit uBackup.Utils;

interface

uses
  System.SysUtils, Winapi.Windows, System.IOUtils, uBackup.Types;

type
  TDirUtils = Class
  public
    Class function GetHBDFolderName: string;
    Class function DetectOfflineOSDrive: string;
    Class function MakeRelativePath(const BasePath, FullPath: string): string;
    Class function ExtractUserProfileRoot(const FullPath: string): string;
    Class function ClassifyBackupPath(const DriveRoot, FullPath: string; out Item: TBackupItem): Boolean;
    Class function BackupPathKindToString(AKind: TBackupPathKind): string;
    Class function BuildRestorePath(const DriveRoot, UserProfileRoot,
                            AppDataRoamingRoot, AppDataLocalRoot: string;
                            const Item: TBackupItem): string;
    Class function GetShortPath(Path: string; Count: Integer): string;
    Class procedure ExecuteSystemPowerAction(ActionType: Integer);
  End;

implementation


Class procedure TDirUtils.ExecuteSystemPowerAction(ActionType: Integer);
var
  hToken: THandle;
  tkp: TTokenPrivileges;
  ReturnLength: Cardinal;
begin
  // 1. 윈도우 커널에 '시스템을 종료할 수 있는 특수 권한'을 요청합니다.
  if OpenProcessToken(GetCurrentProcess(), TOKEN_ADJUST_PRIVILEGES or TOKEN_QUERY, hToken) then
  begin
    LookupPrivilegeValue(nil, 'SeShutdownPrivilege', tkp.Privileges[0].Luid);
    tkp.PrivilegeCount := 1;
    tkp.Privileges[0].Attributes := SE_PRIVILEGE_ENABLED;
    AdjustTokenPrivileges(hToken, False, tkp, 0, nil, ReturnLength);
    CloseHandle(hToken);
  end;

  // 2. 권한을 얻었으니 실제로 전원을 끕니다.
  // EWX_FORCEIFHUNG: 응답 없는 프로그램이 있어도 강제로 닫고 진행합니다.
  if ActionType = 0 then
    ExitWindowsEx(EWX_POWEROFF or EWX_FORCEIFHUNG, 0)
  else if ActionType = 1 then
    ExitWindowsEx(EWX_REBOOT or EWX_FORCEIFHUNG, 0);
end;


function NormalizePathNoTrail(const S: string): string;
begin
  Result := ExcludeTrailingPathDelimiter(Trim(S));
end;

Class function TDirUtils.GetShortPath(Path: string; Count: Integer): string;     // Working Good

  procedure Slashes(var Str: string; var Num: Integer);
  var
    Position, Index: Integer;
  begin
    Index:=0;
    repeat
      Position:=Pos('\', Str);
      Delete(Str,1,Position);
      if Position<>0 then Inc(Index);
      if (Index=Num)and(Num<>0) then break;
    until Position=0;
    Num:=Index;
  end;

var
  Num, NewNum, P: Integer;
  Str: string;
begin
  Str:=Path;
  Num:=0;
  Slashes(Path, Num);
  while (Length(Str)>Count)and(Num>2) do
  begin
    NewNum:=Num div 2;
    Path:=Str;
    Slashes(Path, NewNum);
    P:=Pos(Path, Str);
    Delete(Str,P, Length(Path));
    NewNum:=2;
    Slashes(Path, NewNum);
    Str:=Str+'...\'+Path;
    Dec(Num);
  end;
  Result:=Str;
end;


//특정 기준 경로 밑인지 확인
function IsUnderPath(const BasePath, FullPath: string): Boolean;
var
  B, F: string;
begin
  B := IncludeTrailingPathDelimiter(NormalizePathNoTrail(BasePath));
  F := IncludeTrailingPathDelimiter(NormalizePathNoTrail(FullPath));
  Result := SameText(Copy(F, 1, Length(B)), B);
end;


Class function TDirUtils.GetHBDFolderName: string;
const
  DayNames: array[1..7] of string = ('일', '월', '화', '수', '목', '금', '토');
var
  DT: TDateTime;
begin
  DT := Now;
  // FormatDateTime으로 기본 날짜/시간을 뽑고, DayOfWeek로 요일을 알아내어 조립
  Result := FormatDateTime('"HBD["yyyy-mm-dd hh-nn" ["', DT) + DayNames[DayOfWeek(DT)] + ']]';
end;


//기준 경로 기준 상대경로 만들기
Class function TDirUtils.MakeRelativePath(const BasePath, FullPath: string): string;
var
  B, F: string;
begin
  B := IncludeTrailingPathDelimiter(NormalizePathNoTrail(BasePath));
  F := NormalizePathNoTrail(FullPath);

  if SameText(Copy(F, 1, Length(B)), B) then
    Result := Copy(F, Length(B) + 1, MaxInt)
  else
    Result := F;
end;

//C:\Users\<계정> 경로 찾기
//이 함수는 C:\Users\JY\Documents 같은 경로에서 C:\Users\JY를 뽑아냅니다.
Class function TDirUtils.ExtractUserProfileRoot(const FullPath: string): string;
var
  P, Rest: string;
  Parts: TArray<string>;
begin
  Result := '';

  P := NormalizePathNoTrail(FullPath);
  Parts := P.Split(['\']);

  // 예: C:, Users, JY, Documents ...
  if Length(Parts) < 3 then
    Exit;

  if not SameText(Parts[1], 'Users') then
    Exit;

  Result := Parts[0] + '\' + Parts[1] + '\' + Parts[2];
end;


//  핵심 함수: 경로 분류
Class function TDirUtils.ClassifyBackupPath(const DriveRoot, FullPath: string; out Item: TBackupItem): Boolean;
var
  P: string;
  UserRoot: string;
  RoamingRoot: string;
  LocalRoot: string;
begin
  Result := False;
  FillChar(Item, SizeOf(Item), 0);

  P := NormalizePathNoTrail(FullPath);
  if P = '' then
    Exit;

  Item.OriginalPath := P;

  // 1) 사용자 프로필 루트 추출
  UserRoot := ExtractUserProfileRoot(P);

  if UserRoot <> '' then
  begin
    RoamingRoot := IncludeTrailingPathDelimiter(UserRoot) + 'AppData\Roaming';
    LocalRoot   := IncludeTrailingPathDelimiter(UserRoot) + 'AppData\Local';

    // AppData\Roaming
    if IsUnderPath(RoamingRoot, P) or SameText(NormalizePathNoTrail(RoamingRoot), P) then
    begin
      Item.Kind := bkAppDataRoaming;
      Item.RelativePath := MakeRelativePath(RoamingRoot, P);
      Result := True;
      Exit;
    end;

    // AppData\Local
    if IsUnderPath(LocalRoot, P) or SameText(NormalizePathNoTrail(LocalRoot), P) then
    begin
      Item.Kind := bkAppDataLocal;
      Item.RelativePath := MakeRelativePath(LocalRoot, P);
      Result := True;
      Exit;
    end;

    // 일반 UserProfile 하위
    if IsUnderPath(UserRoot, P) or SameText(NormalizePathNoTrail(UserRoot), P) then
    begin
      Item.Kind := bkUserProfile;
      Item.RelativePath := MakeRelativePath(UserRoot, P);
      Result := True;
      Exit;
    end;
  end;

  // 2) 그 외는 드라이브 기준 상대경로
  Item.Kind := bkDriveRelative;
  Item.RelativePath := MakeRelativePath(DriveRoot, P);
  Result := True;
end;

// 표시용 문자열 함수 디버깅이나 로그에 유용
Class function TDirUtils.BackupPathKindToString(AKind: TBackupPathKind): string;
begin
  case AKind of
    bkDriveRelative:  Result := 'DriveRelative';
    bkUserProfile:    Result := 'UserProfile';
    bkAppDataRoaming: Result := 'AppDataRoaming';
    bkAppDataLocal:   Result := 'AppDataLocal';
  else
    Result := 'Unknown';
  end;
end;


//복원 시에는 현재 대상 환경에 맞는 루트를 받아서 물리 경로를 다시 만듭니다
Class function TDirUtils.BuildRestorePath(const DriveRoot, UserProfileRoot,
  AppDataRoamingRoot, AppDataLocalRoot: string;
  const Item: TBackupItem): string;
begin
  case Item.Kind of
    bkDriveRelative:
      Result := IncludeTrailingPathDelimiter(NormalizePathNoTrail(DriveRoot)) + Item.RelativePath;

    bkUserProfile:
      Result := IncludeTrailingPathDelimiter(NormalizePathNoTrail(UserProfileRoot)) + Item.RelativePath;

    bkAppDataRoaming:
      Result := IncludeTrailingPathDelimiter(NormalizePathNoTrail(AppDataRoamingRoot)) + Item.RelativePath;

    bkAppDataLocal:
      Result := IncludeTrailingPathDelimiter(NormalizePathNoTrail(AppDataLocalRoot)) + Item.RelativePath;
  else
    Result := Item.OriginalPath;
  end;
end;

Class function TDirUtils.DetectOfflineOSDrive: string;
var
  DriveChar: Char;
  DrivePath: string;
  DriveType: UINT;
begin
  Result := ''; // 찾지 못했을 경우의 기본값

  // C드라이브부터 Z드라이브까지 순회합니다.
  for DriveChar := 'C' to 'Z' do
  begin
    // WinPE의 램디스크인 X드라이브는 무조건 스캔에서 제외합니다!
    if DriveChar = 'X' then Continue;

    DrivePath := DriveChar + ':\';
    DriveType := GetDriveType(PChar(DrivePath));

    // 고정 디스크(SSD/HDD)이거나 이동식 디스크(Windows To Go 등)인 경우만 검사
    if DriveType in [DRIVE_FIXED, DRIVE_REMOVABLE] then
    begin
      // 1. Windows 폴더와 Users 폴더가 있는지 1차 확인
      if DirectoryExists(DrivePath + 'Windows') and
         DirectoryExists(DrivePath + 'Users') then
      begin
        // 2. 가짜 폴더가 아닌지, 실제 레지스트리 핵심 파일이 있는지 2차 철통 검증
        if FileExists(DrivePath + 'Windows\System32\config\SOFTWARE') then
        begin
          // 모든 조건을 만족하면 이것이 진짜 타겟 윈도우 드라이브입니다.
          Result := DrivePath;
          Exit;
        end;
      end;
    end;
  end;

  // 만약 못 찾았다면, 최후의 보루로 현재 실행 중인 OS의 시스템 드라이브를 반환합니다.
  if Result = '' then
    Result := ExtractFileDrive(GetEnvironmentVariable('SystemRoot')) + '\';
end;

end.
