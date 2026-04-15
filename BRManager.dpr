program BRManager;

uses
  Vcl.Forms,
  uMain in 'uMain.pas' {frmMain},
  uWinProbe in 'uWinProbe.pas',
  uUserProbe in 'uUserProbe.pas',
  Vcl.Themes,
  Vcl.Styles,
  uBackup.Utils in 'uBackup.Utils.pas',
  uBackup.DriveScan in 'uBackup.DriveScan.pas',
  uBackup.Types in 'uBackup.Types.pas',
  uBackup.Cloud in 'uBackup.Cloud.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
