unit uWinProbe;

interface

uses
  System.SysUtils, Winapi.Windows;

function FindWindowsInstallDrive(out DriveRoot: string): Boolean;

implementation

function DirExists(const Path: string): Boolean;
var
  attr: DWORD;
begin
  attr := GetFileAttributes(PChar(Path));
  Result := (attr <> INVALID_FILE_ATTRIBUTES) and ((attr and FILE_ATTRIBUTE_DIRECTORY) <> 0);
end;

function FileExistsWin(const Path: string): Boolean;
var
  attr: DWORD;
begin
  attr := GetFileAttributes(PChar(Path));
  Result := (attr <> INVALID_FILE_ATTRIBUTES) and ((attr and FILE_ATTRIBUTE_DIRECTORY) = 0);
end;

function IsGoodFixedDrive(const Root: string): Boolean;
var
  dt: UINT;
begin
  // WinPE에서는 USB도 흔하니 DRIVE_REMOVABLE도 후보로 둘지 고민인데,
  // "Windows 설치"를 찾는 목적이면 일단 FIXED만 우선.
  dt := GetDriveType(PChar(Root));
  Result := (dt = DRIVE_FIXED);
end;

function FindWindowsInstallDrive(out DriveRoot: string): Boolean;
var
  buf: array[0..1023] of Char;
  p: PChar;
  root: string;
  sysHive: string;
begin
  DriveRoot := '';
  FillChar(buf, SizeOf(buf), 0);
  if GetLogicalDriveStrings(Length(buf), buf) = 0 then
    Exit(False);

  p := buf;
  while p^ <> #0 do
  begin
    root := string(p); // e.g. "C:\"
    Inc(p, Length(root) + 1);

    // PE RAM드라이브 X:\는 제외
    if SameText(root, 'X:\') then
      Continue;

    // 너무 옛날/특수 드라이브는 제외
    if (Length(root) < 3) or (root[2] <> ':') then
      Continue;

    if not IsGoodFixedDrive(root) then
      Continue;

    // Windows 설치 판별(가장 확실한: SYSTEM 하이브)
    sysHive := IncludeTrailingPathDelimiter(root) + 'Windows\System32\config\SYSTEM';
    if FileExistsWin(sysHive) then
    begin
      DriveRoot := root;
      Exit(True);
    end;
  end;

  Result := False;
end;

end.
