unit uUtils;

interface

uses
  System.SysUtils;

type
  TDirUtils = Class
  public
    Class function GetHBDFolderName: string;




  End;

implementation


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

end.
