unit uUserProbe;

interface

uses
  System.SysUtils, System.Classes, Winapi.Windows;

function EnumerateUserProfiles(const WindowsDriveRoot: string; Users: TStrings;
  out ErrorText: string): Boolean;

function DirExistsWin(const Path: string): Boolean;

implementation

function IsDotName(const S: string): Boolean;
begin
  Result := (S = '.') or (S = '..');
end;

function IsExcludedUserFolder(const Name: string): Boolean;
var
  n: string;
begin
  n := LowerCase(Name);

  // 흔히 제외하는 프로필/가짜 폴더들
  Result :=
    (n = 'public') or
    (n = 'default') or
    (n = 'default user') or
    (n = 'all users') or
    (n = 'defaultapppool');
end;

function DirExistsWin(const Path: string): Boolean;
var
  attr: DWORD;
begin
  attr := GetFileAttributes(PChar(Path));
  Result := (attr <> INVALID_FILE_ATTRIBUTES) and ((attr and FILE_ATTRIBUTE_DIRECTORY) <> 0);
end;

function EnumerateUserProfiles(const WindowsDriveRoot: string; Users: TStrings;
  out ErrorText: string): Boolean;
var
  usersRoot: string;
  sr: TWin32FindData;
  h: THandle;
  item: string;
begin
  Result := False;
  ErrorText := '';
  Users.Clear;

  if WindowsDriveRoot = '' then
  begin
    ErrorText := 'WindowsDriveRoot가 비어있습니다.';
    Exit;
  end;

  usersRoot := IncludeTrailingPathDelimiter(WindowsDriveRoot) + 'Users\';
  if not DirExistsWin(usersRoot) then
  begin
    ErrorText := 'Users 폴더가 없습니다: ' + usersRoot;
    Exit;
  end;

  h := FindFirstFile(PChar(usersRoot + '*'), sr);
  if h = INVALID_HANDLE_VALUE then
  begin
    ErrorText := 'Users 열거 실패. Error=' + IntToStr(GetLastError);
    Exit;
  end;

  try
    repeat
      if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0 then
        Continue;

      item := string(sr.cFileName);
      if IsDotName(item) then
        Continue;

      if IsExcludedUserFolder(item) then
        Continue;

      // 사용자 폴더 추가(풀 경로로 넣는 게 다음 단계에서 편함)
      Users.Add(usersRoot + item);
    until not FindNextFile(h, sr);

    Result := Users.Count > 0;
    if not Result then
      ErrorText := '사용자 폴더를 찾지 못했습니다(제외 규칙/환경 확인 필요).';

  finally
    FindClose(h);
  end;
end;

end.
