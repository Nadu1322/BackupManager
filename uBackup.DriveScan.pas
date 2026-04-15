unit uBackup.DriveScan;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  uBackup.Types,
  Winapi.ShellAPI,
  Winapi.CommCtrl,
  Vcl.Graphics;


type
  TBackupDriveScanner = class
  private
    const BACKUP_FOLDER_PREFIX = 'NadhBackup_';
    const BACKUP_INFO_FILE = 'backup.info';
  public
    class function GetDrives(ANeededBytes: Int64): TArray<TDriveItem>;
    class function FindExistingBackupSet(out ABackupPath: string): Boolean;
    Class function DriveTypeToText(ADriveType: Cardinal): string;
    Class function FormatByteSize(const ABytes: Int64): string;
    Class function GetDriveIconIndex(const ADriveRoot: string): Integer;
    Class function GetSystemSmallImageListHandle: HIMAGELIST;
    Class procedure EvaluateDriveForBackup(var AItem: TDriveItem; ANeededBytes: Int64);
  end;

implementation


Class function TBackupDriveScanner.FormatByteSize(const ABytes: Int64): string;
const
  KB = Int64(1024);
  MB = KB * 1024;
  GB = MB * 1024;
  TB = GB * 1024;
begin
  if ABytes >= TB then
    Result := FormatFloat('0.## TB', ABytes / TB)
  else if ABytes >= GB then
    Result := FormatFloat('0.## GB', ABytes / GB)
  else if ABytes >= MB then
    Result := FormatFloat('0.## MB', ABytes / MB)
  else if ABytes >= KB then
    Result := FormatFloat('0.## KB', ABytes / KB)
  else
    Result := IntToStr(ABytes) + ' B';
end;



Class function TBackupDriveScanner.DriveTypeToText(ADriveType: Cardinal): string;
begin
  case ADriveType of
    DRIVE_REMOVABLE: Result := '이동식 디스크';
    DRIVE_FIXED:     Result := '로컬 디스크';
    DRIVE_REMOTE:    Result := '네트워크';
    DRIVE_CDROM:     Result := 'CD/DVD';
    DRIVE_RAMDISK:   Result := 'RAM 디스크';
  else
    Result := '알 수 없음';
  end;
end;

function BusTypeToText(ABusType: Byte): string;
begin
  case ABusType of
    BusTypeUsb:     Result := 'USB';
    BusTypeAta:     Result := 'ATA';
    BusTypeSata:    Result := 'SATA';
    BusTypeNvme:    Result := 'NVMe';
    BusTypeRAID:    Result := 'RAID';
    BusTypeSd:      Result := 'SD';
    BusTypeMmc:     Result := 'MMC';
    BusTypeVirtual: Result := '가상 디스크';
  else
    Result := '알 수 없음';
  end;
end;



Class function TBackupDriveScanner.GetDriveIconIndex(const ADriveRoot: string): Integer;
var
  SFI: SHFILEINFO;
begin
  ZeroMemory(@SFI, SizeOf(SFI));

  SHGetFileInfo(
    PChar(ADriveRoot),
    0,
    SFI,
    SizeOf(SFI),
    SHGFI_SYSICONINDEX or SHGFI_SMALLICON
  );

  Result := SFI.iIcon;
end;

Class function TBackupDriveScanner.GetSystemSmallImageListHandle: HIMAGELIST;
var
  SFI: SHFILEINFO;
begin
  Result := SHGetFileInfo(
    '',
    0,
    SFI,
    SizeOf(SFI),
    SHGFI_SYSICONINDEX or SHGFI_SMALLICON
  );
end;

function GetDriveBusType(const ADriveRoot: string): Byte;
var
  H: THandle;
  Query: TStoragePropertyQuery;
  Buffer: array[0..511] of Byte;
  BytesReturned: DWORD;
  DevPath: string;
  Desc: ^TStorageDeviceDescriptorHeader;
begin
  Result := BusTypeUnknown;

  DevPath := '\\.\' + Copy(ExcludeTrailingPathDelimiter(ADriveRoot), 1, 2);

  H := CreateFile(
    PChar(DevPath),
    0,
    FILE_SHARE_READ or FILE_SHARE_WRITE,
    nil,
    OPEN_EXISTING,
    0,
    0
  );
  if H = INVALID_HANDLE_VALUE then
    Exit;

  try
    ZeroMemory(@Query, SizeOf(Query));
    Query.PropertyId := StorageDeviceProperty;
    Query.QueryType := PropertyStandardQuery;

    ZeroMemory(@Buffer, SizeOf(Buffer));
    BytesReturned := 0;

    if DeviceIoControl(
         H,
         IOCTL_STORAGE_QUERY_PROPERTY,
         @Query,
         SizeOf(Query),
         @Buffer,
         SizeOf(Buffer),
         BytesReturned,
         nil
       ) then
    begin
      Desc := @Buffer[0];
      Result := Desc^.BusType;
    end;
  finally
    CloseHandle(H);
  end;
end;


Class procedure TBackupDriveScanner.EvaluateDriveForBackup(var AItem: TDriveItem; ANeededBytes: Int64);
const
  MIN_FREE_BYTES = Int64(10) * 1024 * 1024 * 1024; // 최소 10GB
begin
  AItem.IsRecommended := False;
  AItem.ReasonText := '';

  if not AItem.IsReady then
  begin
    AItem.ReasonText := '준비되지 않음';
    Exit;
  end;

  if not (AItem.DriveType in [DRIVE_FIXED, DRIVE_REMOVABLE]) then
  begin
    AItem.ReasonText := '부적합';
    Exit;
  end;

  if AItem.IsSystemDrive then
  begin
    AItem.ReasonText := '운영체제';
    Exit;
  end;

  if AItem.FreeBytes < MIN_FREE_BYTES then
  begin
    AItem.ReasonText := '공간 부족';
    Exit;
  end;

  if (ANeededBytes > 0) and (AItem.FreeBytes < ANeededBytes) then
  begin
    AItem.ReasonText := '용량 부족';
    Exit;
  end;

  AItem.IsRecommended := True;
  AItem.ReasonText := '적합';
end;

function GetSystemDriveRoot: string;
begin
  Result := IncludeTrailingPathDelimiter(GetEnvironmentVariable('SystemDrive'));
  if Result = '\' then
    Result := 'C:\';
end;

class function TBackupDriveScanner.GetDrives(ANeededBytes: Int64): TArray<TDriveItem>;
var
  Mask: DWORD;
  I: Integer;
  DriveRoot: string;
  DriveType: Cardinal;
  VolumeNameBuf: array[0..MAX_PATH] of Char;
  FileSystemBuf: array[0..MAX_PATH] of Char;
  SerialNo, MaxCompLen, FSFlags: DWORD;
  FreeAvail, TotalBytes, TotalFree: Int64;
  Item: TDriveItem;
  List: TList<TDriveItem>;
  SystemDrive: string;
begin
  List := TList<TDriveItem>.Create;
  try
    SystemDrive := GetSystemDriveRoot;
    Mask := GetLogicalDrives;

    for I := 0 to 25 do
    begin
      if (Mask and (1 shl I)) = 0 then
        Continue;

      DriveRoot := Char(Ord('A') + I) + ':\';
      DriveType := GetDriveType(PChar(DriveRoot));

      Item.Drive := DriveRoot;
      Item.DriveType := DriveType;
      Item.IsReady := False;
      Item.VolumeLabel := '';
      Item.TotalBytes := 0;
      Item.FreeBytes := 0;
      Item.IsSystemDrive := SameText(DriveRoot, SystemDrive);
      Item.IsRecommended := False;
      Item.ReasonText := '';
      Item.IconIndex := GetDriveIconIndex(DriveRoot);
      Item.BusType := GetDriveBusType(DriveRoot);
      Item.BusText := BusTypeToText(Item.BusType);


      if DriveType <> DRIVE_NO_ROOT_DIR then
      begin
        Item.IsReady := DirectoryExists(DriveRoot);

        if Item.IsReady then
        begin
          if GetVolumeInformation(
               PChar(DriveRoot),
               VolumeNameBuf,
               Length(VolumeNameBuf),
               @SerialNo,
               MaxCompLen,
               FSFlags,
               FileSystemBuf,
               Length(FileSystemBuf)
             ) then
            Item.VolumeLabel := VolumeNameBuf;

          if GetDiskFreeSpaceEx(
               PChar(DriveRoot),
               FreeAvail,
               TotalBytes,
               @TotalFree
             ) then
          begin
            Item.TotalBytes := TotalBytes;
            Item.FreeBytes := FreeAvail;
          end;
        end;
      end;

      EvaluateDriveForBackup(Item, ANeededBytes);
      List.Add(Item);
    end;

    Result := List.ToArray;
  finally
    List.Free;
  end;
end;

class function TBackupDriveScanner.FindExistingBackupSet(out ABackupPath: string): Boolean;
var
  Drives: TArray<TDriveItem>;
  D: TDriveItem;
  SR: TSearchRec;
  CandidatePath: string;
begin
  Result := False;
  ABackupPath := '';

  Drives := GetDrives(0);

  for D in Drives do
  begin
    if not D.IsReady then
      Continue;

    if not (D.DriveType in [DRIVE_FIXED, DRIVE_REMOVABLE, DRIVE_RAMDISK]) then
      Continue;

    if FindFirst(IncludeTrailingPathDelimiter(D.Drive) + BACKUP_FOLDER_PREFIX + '*',
      faDirectory, SR) = 0 then
    begin
      try
        repeat
          if (SR.Name = '.') or (SR.Name = '..') then
            Continue;

          if (SR.Attr and faDirectory) = 0 then
            Continue;

          CandidatePath := IncludeTrailingPathDelimiter(D.Drive) + SR.Name;

          if FileExists(IncludeTrailingPathDelimiter(CandidatePath) + BACKUP_INFO_FILE) then
          begin
            ABackupPath := CandidatePath;
            Exit(True);
          end;

        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
    end;
  end;
end;


procedure EvaluateDriveForBackup(var AItem: TDriveItem; ANeededBytes: Int64);
const
  MIN_FREE_BYTES = Int64(10) * 1024 * 1024 * 1024; // 10GB
begin
  AItem.IsRecommended := False;
  AItem.ReasonText := '';

  if not AItem.IsReady then
  begin
    AItem.ReasonText := '준비되지 않음';
    Exit;
  end;

  if not (AItem.DriveType in [DRIVE_FIXED, DRIVE_REMOVABLE]) then
  begin
    AItem.ReasonText := '백업용 드라이브 아님';
    Exit;
  end;

  if AItem.IsSystemDrive then
  begin
    AItem.ReasonText := '운영체제 드라이브';
    Exit;
  end;

  if AItem.FreeBytes < MIN_FREE_BYTES then
  begin
    AItem.ReasonText := '여유 공간 부족';
    Exit;
  end;

  if (ANeededBytes > 0) and (AItem.FreeBytes < ANeededBytes) then
  begin
    AItem.ReasonText := '예상 백업 용량 부족';
    Exit;
  end;

  AItem.IsRecommended := True;

  if AItem.BusType = BusTypeUsb then
    AItem.ReasonText := '백업 대상 적합 (USB)'
  else
    AItem.ReasonText := '백업 대상 적합';
end;



end.
