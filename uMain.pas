unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ActiveX, WinApi.ShellAPI, WinApi.ShlObj, Winapi.CommCtrl,

  System.SysUtils, System.Classes, System.Math, System.StrUtils, System.IniFiles, System.ImageList,  System.IOUtils,
  System.Generics.Collections, System.Masks, System.SyncObjs,

  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.ImgList, Vcl.WinXPanels, Vcl.Mask, Vcl.Menus, Vcl.WinXCtrls, vcl.Themes, Vcl.Styles,

  scControls, scAppPager, scGPExtControls,scGPControls, scShellControls, scModernControls,

  VirtualTrees, VirtualTrees.Types, VirtualTrees.BaseAncestorVCL, VirtualTrees.BaseTree, VirtualTrees.AncestorVCL,

  uBackup.Utils, uBackup.DriveScan, uBackup.Types, uWinProbe, uUserProbe,
  RzShellDialogs, RzPanel, RzSplit, RzListVw, RzShellCtrls, RzBckgnd,
  scStyledForm, scStyleManager, scExtControls, SVGIconImage,
  Vcl.VirtualImageList, SVGIconVirtualImageList, Vcl.BaseImageCollection,
  SVGIconImageCollection, scDrawUtils, scGPImages

  ;

const
  WM_START_WARMUP = WM_APP + 101;

type
  // ★ 포인터와 레코드를 버리고 클래스로 만듭니다!
  TBackupVault = class
  public
    Lock: TCriticalSection; // 자물쇠를 아예 금고 안에 내장
    LogList: TStringList;   // 로그 장부도 내장

    CurrentSource: string;
    CurrentTarget: string;

    FileTotalBytes: UInt64;
    FileCopiedBytes: UInt64;
    TotalJobBytes: UInt64;
    TotalCopiedBytes: UInt64;

    CopiedFileCount: Integer;
    FailCount: Integer;
    SkipCount: Integer;

    IsCancelRequested: Boolean;
    IsFinished: Boolean;

    constructor Create;
    destructor Destroy; override;
    procedure AddLog(const Msg: string); // 로그 추가 전용 안전 함수
    procedure Reset; // 시작 전 초기화 함수
  end;

type
  TBackupThread = class(TThread)
  private
    FSourcePaths: TStringList;
    FTargetPaths: TStringList;
    FVault: TBackupVault; // ★ 금고 객체 연결
    procedure DoBackupRecursive(const ASource, ATarget: string);
  public
    constructor Create(ASources, ATargets: TStringList; AVault: TBackupVault);
    destructor Destroy; override;
  protected
    procedure Execute; override;
  end;

type
  TBackupPolicy = record
    ExcludeTop: TStringList;
    ExcludeSubtrees: TStringList;
    ExcludeFiles: TStringList;

    SkipCloudOnlyFiles: Boolean;
    ExcludeCrossDevice: Boolean;
    IncludeOneDrive: Boolean;
  end;

type
  TSizeState = (ssUnknown, ssQueued, ssScanning, ssDone, ssDenied, ssError);
type
  TVSTCheckedEvent = procedure(Sender: TBaseVirtualTree; Node: PVirtualNode) of object;
{
// API에서 호출하는 콜백 함수 (폼 객체를 lpData로 전달받아 UI를 제어합니다)
function CopyProgressRoutine(
  TotalFileSize,
  TotalBytesTransferred,
  StreamSize,
  StreamBytesTransferred: LARGE_INTEGER;
  dwStreamNumber: DWORD;
  dwCallbackReason: DWORD;
  hSourceFile: THandle;
  hDestinationFile: THandle;
  lpData: Pointer): DWORD; stdcall;
}

type
  PEntry = ^TEntry;
  TEntry = record
    DisplayName: string;
    FullPath: string;
    SizeBytes: UInt64;
    SizeState: TSizeState;
    IsFolder: Boolean;
    HasChildren: Boolean;
    ChildrenLoaded: Boolean;
    Parent: PEntry;
    Children: TList;             // PEntry 저장
    IconIndex: Integer;
    IsRoot: Boolean;
    CheckedState: TCheckState;   // ★ 체크 연동용
    PendingChildState: TCheckState;
  end;

  PNodeData = ^TNodeData;
  TNodeData = record
    Entry: PEntry;
  end;

type
  PSizeTask = ^TSizeTask;
  TSizeTask = record
    Node: PVirtualNode;
    Path: string;
  end;

type
  PFileJob = ^TFileJob;
  TFileJob = record
    SourcePath: string;
    DestRelativePath: string;
    SizeBytes: UInt64;
  end;

  TfrmMain = class(TForm)
    AppPager: TscAppPager;
    pgScan: TscAppPagerPage;
    pgSelect: TscAppPagerPage;
    pgBackup: TscAppPagerPage;
    pgExecute: TscAppPagerPage;
    pbScanProcess: TProgressBar;
    scLabelL1: TscLabel;
    scLabelL2: TscLabel;
    scLabelL3: TscLabel;
    tmGuard: TTimer;
    pmVST: TPopupMenu;
    miOpen: TMenuItem;
    miOpenExplorer: TMenuItem;
    miCopyPath: TMenuItem;
    miProperties: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    pnlTopHalf: TPanel;
    Splitter1: TSplitter;
    pgLog: TscAppPagerPage;
    btnCancel: TButton;
    pnlBackupResult: TPanel;
    lblResultFileCount: TLabel;
    lblResultFailCount: TLabel;
    lblResultTotalSize: TLabel;
    lblResultTime: TLabel;
    lblResultAvgSpeed: TLabel;
    pnlResultHeader: TscGPPanel;
    pnkProgressBoard: TPanel;
    lblSourcePath: TscLabel;
    lblTargetPath: TscLabel;
    rbExit: TscCheckBox;
    rbPowerOff: TscCheckBox;
    rbReBoot: TscCheckBox;
    ilShell: TImageList;
    pgSettings: TscAppPagerPage;
    scGPLabel2: TscGPLabel;
    Label1: TLabel;
    scSwitch1: TscSwitch;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    scSwitch2: TscSwitch;
    scSwitch3: TscSwitch;
    scSwitch4: TscSwitch;
    Label5: TLabel;
    scSwitch5: TscSwitch;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    SelectFolderDialog1: TRzSelectFolderDialog;
    Button3: TButton;
    btnCancelSettings: TButton;
    btnSettingsSave: TButton;
    lblFinalStatus: TLabel;
    Panel4: TPanel;
    pbTotal: TscGPProgressBar;
    lblPercent: TscLabel;
    lblCopySpeed: TscLabel;
    lblRemainTime: TscLabel;
    RzSplitter1: TRzSplitter;
    vstFolders: TVirtualStringTree;
    pnlLogHeader: TscPanel;
    scPanel4: TscPanel;
    pbFile: TscGPProgressBar;
    lblSummary: TscLabel;
    lblETA: TscLabel;
    tmrProgress: TTimer;
    lblCurrentFile: TscLabel;
    lvLog: TscListView;
    pnTopRight: TscGPPanel;
    pnlBackupDriveHeader: TscPanel;
    pnlRightBottom: TscGPPanel;
    StackPanel3: TStackPanel;
    pnlPreview: TscGPPanel;
    pnlConfirmSettings: TscGPPanel;
    pnlLeftLabel: TscPanel;
    pnlBackupName: TscGPPanel;
    pnlSettinsHeader: TscPanel;
    pnlLeftHeader: TscPanel;
    scPanel2: TscPanel;
    scLabel4: TscLabel;
    lblNeededSize: TscLabel;
    btnCancelBackup: TscGPButton;
    pnlWarmUpBotton: TscGPPanel;
    RzSeparator1: TRzSeparator;
    scGPPanel3: TscGPPanel;
    scLabel10: TscLabel;
    pnlHeader: TscGPPanel;
    pnlSelectBottom: TscGPPanel;
    btnBackupStart: TscGPButton;
    scGPPanel1: TscGPPanel;
    scLabel3: TscLabel;
    lblFinalTargetPath: TscGPLabel;
    scLabel2: TscLabel;
    edtBackupNameUserDefined: TEdit;
    pgRestore: TscAppPagerPage;
    scGPPanel5: TscGPPanel;
    scGPPanel2: TscGPPanel;
    scGPPanel6: TscGPPanel;
    lblTitle: TscLabel;
    scGPPanel7: TscGPPanel;
    lvTargetDrives: TscListView;
    lblSubTitle: TscLabel;
    SVGIconImageCollection1: TSVGIconImageCollection;
    SVGIconVirtualImageList1: TSVGIconVirtualImageList;
    SVGIconImage1: TSVGIconImage;
    scGPVirtualImageList1: TscGPVirtualImageList;
    VirtualImageList1: TVirtualImageList;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure tmGuardTimer(Sender: TObject);
    procedure vstFoldersMeasureItem(Sender: TBaseVirtualTree;
      TargetCanvas: TCanvas; Node: PVirtualNode; var NodeHeight: TDimension);
    procedure vstFoldersInitNode(Sender: TBaseVirtualTree; ParentNode,
      Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
    procedure vstFoldersInitChildren(Sender: TBaseVirtualTree;
      Node: PVirtualNode; var ChildCount: Cardinal);
    procedure vstFoldersGetText(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
      var CellText: string);
    procedure vstFoldersGetImageIndex(Sender: TBaseVirtualTree;
      Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
      var Ghosted: Boolean; var ImageIndex: TImageIndex);
    procedure AppPagerItems4Click(Sender: TObject);
    procedure btnBackupStart_1Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure AppPagerItems1Click(Sender: TObject);
    procedure lvTargetDrives2SelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure edtTargetPathChange(Sender: TObject);
    procedure edtBackupNameUserDefinedChange(Sender: TObject);
    procedure vstFoldersChecking(Sender: TBaseVirtualTree; Node: PVirtualNode;
      var NewState: TCheckState; var Allowed: Boolean);
    procedure vstFoldersChecked(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure vstFoldersPaintText(Sender: TBaseVirtualTree;
      const TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
      TextType: TVSTTextType);
    procedure pgSelectESnter(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure btnCancelBackupClick(Sender: TObject);
    procedure AppPagerItems0Click(Sender: TObject);
    procedure tmrProgressTimer(Sender: TObject);
    procedure lvLogDrawItem(Sender: TCustomListView; Item: TListItem;
      Rect: TRect; State: TOwnerDrawState);
    procedure btnBackupStartClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure lvTargetDrivesSelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
  private
    FWarmupDone: Boolean;
    FDrive: string;
    FTopList: TList; // list of PTopFolderSize
    FUpdatingChecks: Boolean;
    FExcludeTop: TStringList;
    FIncludeTop: TStringList;
    FAppDataMode: TAppDataMode;
    FAppDataWhite: TStringList; // lower-case, relative to AppData\ root (e.g. "local\google\chrome\user data")
    FNavHistory: TStringList;
    FNavIndex: Integer;
    FSizeQueue: TList;  // 경로 큐(중복 제거용)
    FSizeLock: TRTLCriticalSection;
    FSizeThreadRunning: Boolean;

    FShowProgramDataFolder: Boolean;
    FRootEntry: PEntry;
    FShuttingDown: Boolean;

    FBackupMode: Integer;
    FShowWindowsFolder: Boolean;
    FShowFontsFolder: Boolean;
    FShowRoamingFolder: Boolean;
    FTotalBackupSize: Int64;         // 스캔할 때 구한 '전체' 백업 용량
    FPreviousCopiedSize: Int64;      // '이전에' 복사 완료된 파일들의 누적 용량
    FStartTick: UInt64;              // 복사 시작 시간 (속도 계산용)
    FLastUITick: UInt64;             // 화면 깜빡임 방지용 타이머
    FCancelBackup: BOOL;             // 취소 버튼 누르면 True로 바꿀 변수

    FBackupFound: Boolean;
    FFoundBackupPath: string;
    FScannedSize: Int64;
    FTargetDrives: TArray<TDriveItem>;
    FVisibleDrives: TArray<TDriveItem>;
    FTargetDrive: string;
    // ★ 로그 및 통계용 변수 추가
    FSuccessCount: Integer;
    FFailCount: Integer;
    FSkipCount: Integer;
    FLogList: TStringList; // 화면의 로그창(Memo)에 한 번에 쏟아부을 리스트
    FExcludeSubtrees: TStringList;
    FPolicy: TBackupPolicy;
    FBackupCancel: BOOL;

    FCurrentCopySource: string;
    FCurrentCopyDest: string;

    FTotalBytesToCopy: UInt64;
    FTotalBytesCopied: UInt64;
    FTotalFileCount: Integer;
    FCopiedFileCount: Integer;

    FProgressStartTick: UInt64;
    FLastUiUpdateTick: UInt64;
    FSmoothedSpeed: Double;
    FLastShownEtaSec: Integer;

    FBackupRunning: Boolean;
    FCurrentFilePercent: Integer;
    FCurrentTotalPercent: Integer;

    FBackupThread: TBackupThread;
    FCurrentBackupDest: String;

    FLastLogIndex: Integer; // ★ 추가: 실시간 로그를 그리기 위한 인덱스
    FSyncLock: TCriticalSection; // ★ 자물쇠 변수 추가

    FVault: TBackupVault; // ★ 이거 딱 하나면 됩니다! 기존 FSharedProgress, FLogList, FSyncLock 모두 삭제!

    procedure InitBackupPolicy;
    procedure DoneBackupPolicy;
    procedure LoadBackupPolicyFromIni;

    function MatchPatternList(const Name: string; List: TStringList): Boolean;
    function IsExcludedFileByPolicy(const FileName: string): Boolean;
    function IsExcludedSubtreePath(const FullPath: string): Boolean;
    procedure WMStartWarmup(var Msg: TMessage); message WM_START_WARMUP;
    procedure GoWarmup;
    procedure GoSelect;
    procedure SetWarmupLines(const A1, A2, A3: string);
    function FormatBytes(B: UInt64): string;
    procedure EnsureVSTColumns;
    procedure LoadScanIni;
    // Helpers
    function IsTopExcluded(const TopName: string): Boolean;
    function AddSlash(const S: string): string;
    function StartsWithTextCI(const S, Prefix: string): Boolean;
    // Scan
    procedure ClearTopList;
    procedure DriveScanAllWithProgress(const DriveRoot: string);
    // AppData whitelist behavior
    procedure BuildDefaultAppDataWhitelistFromSwitches(const Ini: TMemIniFile; White: TStrings);
    procedure AddWhitelistEntriesFromIni(const Ini: TMemIniFile; White: TStrings);
    procedure EnqueueWhitelistedAppDataSubDirs(const AppDataRoot: string; Stack: TStrings; var DirsCount: UInt64);
    procedure NavPush(const Path: string);
    procedure UIUpdateQueued(const L1, L2, L3: string);
    procedure UIUpdateThrottled(const L1, L2, L3: string; var LastTick: Cardinal; IntervalMS: Cardinal);
    function GetExplorerDisplayName(const FullPath, FallbackName: string): string;
    procedure FreeTopList(var List: TList);
    procedure ScanAllItemsWithProgress;
    procedure DoWarmup_ScanAllThenShow;
    procedure EnterWarmupUI;
    procedure LeaveWarmupUI;
    function CalcParentState(Parent: PVirtualNode): TCheckState;
    procedure SetChildrenCheckState(Node: PVirtualNode; State: TCheckState);
    procedure UpdateParentsCheckState(Node: PVirtualNode);
    function HasVisibleChildren(const FolderPath: string): Boolean;
    procedure LoadProgramIni;
    function IsChildExcluded(const ParentPath, Name: string): Boolean;
    procedure ClearTreeModel;
    procedure FreeEntryRecursive(AEntry: PEntry);
    function NewEntry(const ADisplay, APath: string; AIsFolder: Boolean; AParent: PEntry): PEntry;
    procedure BuildRootModelFromTopList(const DriveRoot: string; List: TList);
    procedure EnsureChildrenLoaded(AEntry: PEntry);
    procedure StartBranchSizeWorker(AParentEntry: PEntry);
    procedure InitShellImageList;
//    function GetShellSmallImageListHandle: THandle;
    procedure SetCustomUI;
    procedure ApplyCheckToEntryAndLoadedChildren(AEntry: PEntry; AState: TCheckState);
    function RecalcEntryFromChildren(AEntry: PEntry): TCheckState;
    procedure UpdateAncestorChecks(AEntry: PEntry);
    procedure UpdateSelectedSizeCaption;
    procedure CalculateSelectedSize(out TotalSize: UInt64; out PendingCount: Integer);
    function HasCheckedAncestor(Node: PVirtualNode): Boolean;
    procedure ApplyCheckDown(AEntry: PEntry; AState: TCheckState);
    function CalcEntryStateFromChildren(AEntry: PEntry): TCheckState;
    procedure UpdateAncestorsFromEntry(AEntry: PEntry);
    procedure GenerateBackupList;
    procedure GoToPage(APage: TscAppPagerPage);
    procedure LoadTargetDrives;
//    procedure WMMoving(var Msg: TMessage); message WM_MOVING;
    function ShouldSkipBackupNode(E: PEntry): Boolean;
    function CollectCheckedBackupItems(AList: TList): Integer;
    procedure FreeBackupItemList(AList: TList);
    function IsHiddenJunkFile(const FileName: string): Boolean;
    procedure UpdateBackupPreview;
    procedure EnterBackupSelectPage;
    procedure InitDriveIcons;
    procedure CalculateTotalBackupSize;
    procedure InitTargetDriveList;
    procedure ApplyTheme;
    function GetFileIdentity(const FileName: string; out ID: TFileIdentity): Boolean;
    function MakeFileIdentityKey(const ID: TFileIdentity): string;
    function EnumerateFilesForBackup(BackupItems, FileJobs: TList): Integer;
    function ShouldSkipScanSubtree(const ParentPath, Name: string): Boolean;
    procedure LoadExcludeSubtreesFromIni;
    function ShouldSkipFileByPolicy(const FileName: string): Boolean;
    function ShouldSkipFolderByPolicy(const ParentPath, Name: string): Boolean;
    procedure EnsureTargetFolder(const FilePath: string);
    function BuildBackupDestFileName(const BackupRoot, DestRelativePath: string): string;
    procedure BuildEstimateFromFileJobs(FileJobs: TList; out FileCount: Integer;
      out TotalBytes: UInt64);
    procedure InitBackupProgressUI;
    function RunBackupJobsWithCopyFileEx(FileJobs: TList;
      const BackupRoot: string): Boolean;
    function CopyOneFileWithProgress(const SrcFile, DstFile: string;
      FileSize: UInt64): Boolean;
    procedure UpdateOverallBackupUI;
    function FormatSpeed(BytesPerSec: Double): string;
    function FormatEta(Seconds: Integer): string;
    procedure UpdateTransferStatsUI;
    procedure RefreshBackupProgressUI;
    procedure UpdateHeaderByPage(APage: TscAppPagerPage);


  public

  end;

var
  frmMain: TfrmMain;

implementation


{$R *.dfm}

{ TBackupVault }
constructor TBackupVault.Create;
begin
  Lock := TCriticalSection.Create;
  LogList := TStringList.Create;
end;

destructor TBackupVault.Destroy;
begin
  LogList.Free;
  Lock.Free;
  inherited;
end;

procedure TBackupVault.AddLog(const Msg: string);
begin
  Lock.Acquire; // 스스로 자물쇠를 잠그고 로그를 씁니다. 안전 100%
  try
    LogList.Add(Msg);
  finally
    Lock.Release;
  end;
end;

procedure TBackupVault.Reset;
begin
  Lock.Acquire;
  try
    LogList.Clear;
    CurrentSource := '';
    CurrentTarget := '';
    FileTotalBytes := 0; FileCopiedBytes := 0;
    TotalJobBytes := 0; TotalCopiedBytes := 0;
    CopiedFileCount := 0; FailCount := 0; SkipCount := 0;
    IsCancelRequested := False;
    IsFinished := False;
  finally
    Lock.Release;
  end;
end;

// =======================================================
// ★ 콜백 함수도 객체(Vault)를 받도록 수정합니다.
// =======================================================
function ThreadCopyProgressRoutine(
  TotalFileSize, TotalBytesTransferred, StreamSize, StreamBytesTransferred: LARGE_INTEGER;
  dwStreamNumber, dwCallbackReason: DWORD;
  hSourceFile, hDestinationFile: THandle;
  lpData: Pointer): DWORD; stdcall;
var
  Vault: TBackupVault;
begin
  Vault := TBackupVault(lpData); // 포인터 대신 안전한 객체로 캐스팅

  if Vault.IsCancelRequested then
    Exit(PROGRESS_CANCEL);

  // 진행률 업데이트 (단순 숫자이므로 락 없이도 안전함)
  Vault.FileTotalBytes := TotalFileSize.QuadPart;
  Vault.FileCopiedBytes := TotalBytesTransferred.QuadPart;

  Result := PROGRESS_CONTINUE;
end;

{ TBackupThread }


{ TBackupThread }
constructor TBackupThread.Create(ASources, ATargets: TStringList; AVault: TBackupVault);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FSourcePaths := TStringList.Create; FSourcePaths.Assign(ASources);
  FTargetPaths := TStringList.Create; FTargetPaths.Assign(ATargets);
  FVault := AVault;
end;

destructor TBackupThread.Destroy;
begin
  FSourcePaths.Free;
  FTargetPaths.Free;
  inherited;
end;

procedure TBackupThread.DoBackupRecursive(const ASource, ATarget: string);
var
  SearchRec: TSearchRec;
  NewSource, NewTarget: string;
  FileAttr: Integer;
  pbCancel: BOOL;
begin
  if Terminated or FVault.IsCancelRequested then Exit;

  FileAttr := FileGetAttr(ASource);
  if FileAttr = -1 then Exit;

  if (FileAttr and faDirectory) <> 0 then
  begin
    // 클라우드 필터링
    if ((FileAttr and $1000) <> 0) or ((FileAttr and $400000) <> 0) then
    begin
      FVault.Lock.Acquire;
      try Inc(FVault.SkipCount); finally FVault.Lock.Release; end;
      FVault.AddLog('[건너뜀] 클라우드 항목: ' + ExtractFileName(ASource));
      Exit;
    end;

    ForceDirectories(ATarget);
    FVault.AddLog('[폴더] 생성: ' + ATarget);

    if FindFirst(ASource + '\*', faAnyFile, SearchRec) = 0 then
    try
      repeat
        if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
        begin
          if (SearchRec.Attr and faSymLink) <> 0 then Continue;
          DoBackupRecursive(ASource + '\' + SearchRec.Name, ATarget + '\' + SearchRec.Name);
        end;
      until FindNext(SearchRec) <> 0;
    finally FindClose(SearchRec); end;
  end
  else
  begin
    ForceDirectories(ExtractFilePath(ATarget));

    // 문자열 대입 시 Lock 필수 (이게 AV의 주범입니다)
    FVault.Lock.Acquire;
    try
      FVault.CurrentSource := ASource;
      FVault.CurrentTarget := ATarget;
      FVault.FileCopiedBytes := 0;
    finally FVault.Lock.Release; end;

    pbCancel := False;
    // 콜백 함수에 FVault를 넘깁니다.
    if CopyFileEx(PChar(ASource), PChar(ATarget), @ThreadCopyProgressRoutine, FVault, @pbCancel, COPY_FILE_RESTARTABLE) then
    begin
      FVault.Lock.Acquire;
      try
        Inc(FVault.CopiedFileCount);
        FVault.TotalCopiedBytes := FVault.TotalCopiedBytes + FVault.FileTotalBytes;
        FVault.FileCopiedBytes := 0; FVault.FileTotalBytes := 0;
      finally FVault.Lock.Release; end;
      FVault.AddLog('[성공] ' + ExtractFileName(ASource));
    end
    else if not FVault.IsCancelRequested then
    begin
      FVault.Lock.Acquire;
      try Inc(FVault.FailCount); finally FVault.Lock.Release; end;
      FVault.AddLog('[실패] 복사 오류: ' + ExtractFileName(ASource));
    end;
  end;
end;


procedure TBackupThread.Execute;
var i: Integer;
begin
  try
    for i := 0 to FSourcePaths.Count - 1 do
    begin
      if Terminated or FVault.IsCancelRequested then Break;
      DoBackupRecursive(FSourcePaths[i], FTargetPaths[i]);
    end;
  finally
    FVault.IsFinished := True; // 끝나면 플래그만 세팅
  end;
end;

procedure TfrmMain.InitBackupPolicy;
begin
  FPolicy.ExcludeTop := TStringList.Create;
  FPolicy.ExcludeTop.CaseSensitive := False;
  FPolicy.ExcludeTop.Duplicates := dupIgnore;

  FPolicy.ExcludeSubtrees := TStringList.Create;
  FPolicy.ExcludeSubtrees.CaseSensitive := False;
  FPolicy.ExcludeSubtrees.Duplicates := dupIgnore;

  FPolicy.ExcludeFiles := TStringList.Create;
  FPolicy.ExcludeFiles.CaseSensitive := False;
  FPolicy.ExcludeFiles.Duplicates := dupIgnore;

  FPolicy.SkipCloudOnlyFiles := True;
  FPolicy.ExcludeCrossDevice := True;
  FPolicy.IncludeOneDrive := True;
end;


procedure TfrmMain.DoneBackupPolicy;
begin
  FreeAndNil(FPolicy.ExcludeTop);
  FreeAndNil(FPolicy.ExcludeSubtrees);
  FreeAndNil(FPolicy.ExcludeFiles);
end;

procedure TfrmMain.LoadBackupPolicyFromIni;
var
  Ini: TIniFile;
  IniPath: string;

  procedure LoadList(const Section, Key: string; List: TStringList);
  var
    S: string;
    Parts: TStringList;
    i: Integer;
    P: string;
  begin
    List.Clear;

    S := Trim(Ini.ReadString(Section, Key, ''));
    if S = '' then
      Exit;

    Parts := TStringList.Create;
    try
      Parts.StrictDelimiter := True;
      Parts.Delimiter := ';';
      Parts.DelimitedText := S;

      for i := 0 to Parts.Count - 1 do
      begin
        P := Trim(Parts[i]);
        if P = '' then
          Continue;

        P := StringReplace(P, '/', '\', [rfReplaceAll]);

        while (P <> '') and (P[1] = '\') do
          Delete(P, 1, 1);

        while (P <> '') and (P[Length(P)] = '\') do
          Delete(P, Length(P), 1);

        if P <> '' then
          List.Add(P);
      end;
    finally
      Parts.Free;
    end;
  end;

begin
  IniPath := ChangeFileExt(Application.ExeName, '.ini');
  if not FileExists(IniPath) then
    Exit;

  Ini := TIniFile.Create(IniPath);
  try
    LoadList('Scan', 'Exclude', FPolicy.ExcludeTop);
    LoadList('Scan', 'ExcludeSubtrees', FPolicy.ExcludeSubtrees);
    LoadList('Scan', 'ExcludeFiles', FPolicy.ExcludeFiles);

    FPolicy.SkipCloudOnlyFiles := Ini.ReadBool('Scan', 'SkipCloudOnlyFiles', True);
    FPolicy.ExcludeCrossDevice := Ini.ReadBool('Scan', 'ExcludeCrossDevice', True);
    FPolicy.IncludeOneDrive := Ini.ReadBool('Scan', 'IncludeOneDrive', True);

  finally
    Ini.Free;
  end;
end;

function TfrmMain.MatchPatternList(const Name: string; List: TStringList): Boolean;
var
  i: Integer;
begin
  Result := False;
  if List = nil then
    Exit;

  for i := 0 to List.Count - 1 do
  begin
    if MatchesMask(Name, List[i]) then
      Exit(True);
  end;
end;

function TfrmMain.IsExcludedFileByPolicy(const FileName: string): Boolean;
begin
  Result := MatchPatternList(FileName, FPolicy.ExcludeFiles);
end;

function TfrmMain.IsExcludedSubtreePath(const FullPath: string): Boolean;
var
  P: string;
  i: Integer;
begin
  Result := False;

  P := ExcludeTrailingPathDelimiter(FullPath);

  if (Length(P) >= 3) and (P[2] = ':') and (P[3] = '\') then
    Delete(P, 1, 3);

  for i := 0 to FPolicy.ExcludeSubtrees.Count - 1 do
  begin
    if SameText(P, FPolicy.ExcludeSubtrees[i]) then
      Exit(True);
  end;
end;

function TfrmMain.ShouldSkipScanSubtree(const ParentPath, Name: string): Boolean;
var
  FullPath: string;
  P: string;
begin
  Result := False;

  FullPath := IncludeTrailingPathDelimiter(ParentPath) + Name;

  // 서브트리 제외
  if IsExcludedSubtreePath(FullPath) then
    Exit(True);

  // CrossDevice 기본 제외
  if FPolicy.ExcludeCrossDevice then
  begin
    P := ExcludeTrailingPathDelimiter(ParentPath);
    if SameText(Name, 'CrossDevice') and (Pos('\Users\', UpperCase(P)) > 0) then
      Exit(True);
  end;

  // OneDrive 제외 옵션
  if not FPolicy.IncludeOneDrive then
  begin
    if StartsText('OneDrive', Name) then
      Exit(True);
  end;
end;

function TfrmMain.ShouldSkipFolderByPolicy(const ParentPath, Name: string): Boolean;
begin
  Result := ShouldSkipScanSubtree(ParentPath, Name);
end;

function TfrmMain.ShouldSkipFileByPolicy(const FileName: string): Boolean;
begin
  Result := IsExcludedFileByPolicy(FileName);
end;

procedure TfrmMain.EnsureTargetFolder(const FilePath: string);
var
  Dir: string;
begin
  Dir := ExtractFileDir(FilePath);
  if (Dir <> '') and (not DirectoryExists(Dir)) then
    ForceDirectories(Dir);
end;

function TfrmMain.BuildBackupDestFileName(const BackupRoot, DestRelativePath: string): string;
begin
  Result := IncludeTrailingPathDelimiter(BackupRoot) + DestRelativePath;
end;

procedure TfrmMain.BuildEstimateFromFileJobs(FileJobs: TList; out FileCount: Integer; out TotalBytes: UInt64);
var
  i: Integer;
  J: PFileJob;
begin
  FileCount := 0;
  TotalBytes := 0;

  if FileJobs = nil then
    Exit;

  for i := 0 to FileJobs.Count - 1 do
  begin
    J := PFileJob(FileJobs[i]);
    if J = nil then
      Continue;

    Inc(FileCount);
    Inc(TotalBytes, J^.SizeBytes);
  end;
end;

procedure TfrmMain.InitBackupProgressUI;
begin
  FBackupRunning := True;
  FBackupCancel := False;

  FCurrentCopySource := '';
  FCurrentCopyDest := '';
  FCurrentFilePercent := 0;
  FCurrentTotalPercent := 0;

  FTotalBytesCopied := 0;
  FCopiedFileCount := 0;

  FProgressStartTick := GetTickCount64;
  FLastUiUpdateTick := 0;
  FSmoothedSpeed := 0;
  FLastShownEtaSec := -1;

  pbFile.Value := 0;
  pbTotal.Value := 0;

  lblCurrentFile.Caption := '';
  lblSourcePath.Caption := '';
  lblTargetPath.Caption := '';
  lblSummary.Caption := '준비 중...';
  lblCopySpeed.Caption := '-';
  lblEta.Caption := '계산 중...';
end;
procedure TfrmMain.UpdateOverallBackupUI;
var
  TotalPercent: Integer;
begin
  TotalPercent := 0;
  if FTotalBytesToCopy > 0 then
    TotalPercent := Round((FTotalBytesCopied * 100.0) / FTotalBytesToCopy);

  pbTotal.Value := TotalPercent;

  lblSummary.Caption :=
    Format('파일 %d / %d, %s / %s',
      [FCopiedFileCount, FTotalFileCount,
       FormatBytes(FTotalBytesCopied),
       FormatBytes(FTotalBytesToCopy)]);
end;

procedure TfrmMain.RefreshBackupProgressUI;
const
  UI_UPDATE_INTERVAL_MS = 400;
  ETA_SHOW_DELAY_MS = 4000;
  ALPHA = 0.15;
var
  NowTick: UInt64;
  ElapsedSec: Double;
  InstSpeed: Double;
  RemainingBytes: UInt64;
  EtaSec: Integer;
begin
  if not FBackupRunning then
    Exit;

  NowTick := GetTickCount64;

  if (NowTick - FLastUiUpdateTick) < UI_UPDATE_INTERVAL_MS then
    Exit;

  FLastUiUpdateTick := NowTick;

  pbFile.Value := FCurrentFilePercent;
  pbTotal.Value := FCurrentTotalPercent;

  lblCurrentFile.Caption := '파일: ' + ExtractFileName(FCurrentCopySource);
  lblSourcePath.Caption := ExcludeTrailingPathDelimiter(ExtractFilePath(FCurrentCopySource)) + '에서';
  lblTargetPath.Caption := ExcludeTrailingPathDelimiter(ExtractFilePath(FCurrentCopyDest)) + '(의)로 복사';

  lblSummary.Caption :=
    Format('파일 %d / %d, %s / %s',
      [FCopiedFileCount, FTotalFileCount,
       FormatBytes(FTotalBytesCopied),
       FormatBytes(FTotalBytesToCopy)]);

  ElapsedSec := (NowTick - FProgressStartTick) / 1000.0;
  if ElapsedSec > 0 then
  begin
    InstSpeed := FTotalBytesCopied / ElapsedSec;

    if FSmoothedSpeed <= 0 then
      FSmoothedSpeed := InstSpeed
    else
      FSmoothedSpeed := (FSmoothedSpeed * (1.0 - ALPHA)) + (InstSpeed * ALPHA);

    lblCopySpeed.Caption := FormatSpeed(FSmoothedSpeed);

    if (NowTick - FProgressStartTick) < ETA_SHOW_DELAY_MS then
    begin
      lblEta.Caption := '계산 중...';
    end
    else
    begin
      if FTotalBytesToCopy > FTotalBytesCopied then
        RemainingBytes := FTotalBytesToCopy - FTotalBytesCopied
      else
        RemainingBytes := 0;

      if FSmoothedSpeed > 0 then
        EtaSec := Round(RemainingBytes / FSmoothedSpeed)
      else
        EtaSec := -1;

      if FLastShownEtaSec < 0 then
        FLastShownEtaSec := EtaSec
      else if EtaSec >= 0 then
        FLastShownEtaSec := Round(FLastShownEtaSec * 0.75 + EtaSec * 0.25);

      lblEta.Caption := FormatEta(FLastShownEtaSec);
    end;
  end;
end;

function TfrmMain.CopyOneFileWithProgress(const SrcFile, DstFile: string; FileSize: UInt64): Boolean;
var
  Context: TCopyContext;
  Flags: DWORD;
begin
  EnsureTargetFolder(DstFile);

  FCurrentCopySource := SrcFile;
  FCurrentCopyDest := DstFile;
  FCurrentFilePercent := 0;

  FillChar(Context, SizeOf(Context), 0);
  Context.SourceFile := SrcFile;
  Context.DestFile := DstFile;
  Context.CancelFlag := False;
  Context.LastPercent := -1;
  Context.Owner := Self;

  Flags := COPY_FILE_RESTARTABLE;

  Result := CopyFileEx(
    PChar(SrcFile),
    PChar(DstFile),
    @ThreadCopyProgressRoutine,
    @Context,
    @Context.CancelFlag,
    Flags
  );

  if Result then
  begin
    Inc(FTotalBytesCopied, FileSize);
    FCurrentFilePercent := 100;
  end
  else
  begin
//    if FBackupCancel then
//      MemoLog.Lines.Add('사용자 취소: ' + SrcFile)
//    else
//      MemoLog.Lines.Add('복사 실패: ' + SrcFile + ' -> ' + DstFile +
//        ' / Error=' + IntToStr(GetLastError));
  end;
end;

function TfrmMain.FormatSpeed(BytesPerSec: Double): string;
begin
  if BytesPerSec <= 0 then
    Exit('-');

  Result := FormatBytes(Round(BytesPerSec)) + '/s';
end;

function TfrmMain.FormatEta(Seconds: Integer): string;
var
  H, M, S: Integer;
begin
  if Seconds < 0 then
    Exit('-');

  H := Seconds div 3600;
  M := (Seconds mod 3600) div 60;
  S := Seconds mod 60;

  if H > 0 then
    Result := Format('%d시간 %d분', [H, M])
  else if M > 0 then
    Result := Format('%d분 %d초', [M, S])
  else
    Result := Format('%d초', [S]);
end;

procedure TfrmMain.UpdateTransferStatsUI;
const
  UI_UPDATE_INTERVAL_MS = 500;   // 0.5초마다만 갱신
  ETA_SHOW_DELAY_MS     = 4000;  // 시작 후 4초 지나야 ETA 표시
  ALPHA                 = 0.18;  // EMA smoothing
var
  NowTick: UInt64;
  ElapsedSec: Double;
  InstSpeed: Double;
  RemainingBytes: UInt64;
  EtaSec: Integer;
begin
  NowTick := GetTickCount64;

  // 너무 자주 UI를 안 흔들기
  if (NowTick - FLastUiUpdateTick) < UI_UPDATE_INTERVAL_MS then
    Exit;

  FLastUiUpdateTick := NowTick;

  ElapsedSec := (NowTick - FProgressStartTick) / 1000.0;
  if ElapsedSec <= 0 then
    Exit;

  // 순간 속도 대신 전체 누적 기준 속도
  InstSpeed := FTotalBytesCopied / ElapsedSec;

  // EMA로 부드럽게
  if FSmoothedSpeed <= 0 then
    FSmoothedSpeed := InstSpeed
  else
    FSmoothedSpeed := (FSmoothedSpeed * (1.0 - ALPHA)) + (InstSpeed * ALPHA);

  RemainingBytes := 0;
  if FTotalBytesToCopy > FTotalBytesCopied then
    RemainingBytes := FTotalBytesToCopy - FTotalBytesCopied;

  // 시작 직후엔 ETA를 숨김
  if (NowTick - FProgressStartTick) < ETA_SHOW_DELAY_MS then
  begin
    lblCopySpeed.Caption := FormatSpeed(FSmoothedSpeed);
    lblEta.Caption := '남은 시간 계산 중...';
    Exit;
  end;

  if FSmoothedSpeed > 0 then
    EtaSec := Round(RemainingBytes / FSmoothedSpeed)
  else
    EtaSec := -1;

  // ETA가 너무 요동치지 않게 완충
  if FLastShownEtaSec < 0 then
    FLastShownEtaSec := EtaSec
  else if EtaSec >= 0 then
    FLastShownEtaSec := Round((FLastShownEtaSec * 0.7) + (EtaSec * 0.3));

  lblCopySpeed.Caption := FormatSpeed(FSmoothedSpeed);
  lblEta.Caption := FormatEta(FLastShownEtaSec);
end;



function TfrmMain.RunBackupJobsWithCopyFileEx(FileJobs: TList; const BackupRoot: string): Boolean;
var
  i: Integer;
  J: PFileJob;
  SrcFile, DstFile: string;
begin
  Result := False;

  if (FileJobs = nil) or (FileJobs.Count = 0) then
    Exit(True);

  BuildEstimateFromFileJobs(FileJobs, FTotalFileCount, FTotalBytesToCopy);
  InitBackupProgressUI;
  RefreshBackupProgressUI;

  try
    for i := 0 to FileJobs.Count - 1 do
    begin
      if FBackupCancel then
        Exit(False);

      J := PFileJob(FileJobs[i]);
      if J = nil then
        Continue;

      SrcFile := J^.SourcePath;
      DstFile := BuildBackupDestFileName(BackupRoot, J^.DestRelativePath);

      FCurrentCopySource := SrcFile;
      FCurrentCopyDest := DstFile;
      FCurrentFilePercent := 0;

      RefreshBackupProgressUI;
      Application.ProcessMessages;

      if not CopyOneFileWithProgress(SrcFile, DstFile, J^.SizeBytes) then
        Exit(False);

      Inc(FCopiedFileCount);

      if FTotalBytesToCopy > 0 then
        FCurrentTotalPercent := Round((FTotalBytesCopied * 100.0) / FTotalBytesToCopy)
      else
        FCurrentTotalPercent := 0;

      RefreshBackupProgressUI;
      Application.ProcessMessages;
    end;

    FCurrentFilePercent := 100;
    FCurrentTotalPercent := 100;
    RefreshBackupProgressUI;

    lblEta.Caption := '완료';
    Result := True;

  finally
    FBackupRunning := False;
  end;
end;




procedure TfrmMain.tmrProgressTimer(Sender: TObject);
var
  TempLog: TStringList;
  i: Integer;
  LogLine: string;
  Item: TListItem;

  // ★ 스레드와 충돌을 막기 위해 가져올 복사본 변수들
  LocalSrc, LocalDest: string;
  LocalFileTotal, LocalFileDone: UInt64;
  LocalJobTotal, LocalJobDone: UInt64;
  LocalIsFinished, LocalIsCanceled: Boolean;
  LocalCopiedCount, LocalFailCount, LocalSkipCount: Integer;

  TotalCurrentCopied, ElapsedSec, SpeedBytes, RemainSec: UInt64;
  AvgSpeed: Double;
begin
  TempLog := TStringList.Create;
  try
    // ==========================================================
    // 1. 자물쇠를 잠그고 모든 데이터를 순식간에 복사해옵니다.
    // ==========================================================
    FVault.Lock.Acquire;
    try
      LocalSrc := FVault.CurrentSource;
      LocalDest := FVault.CurrentTarget;
      LocalFileTotal := FVault.FileTotalBytes;
      LocalFileDone := FVault.FileCopiedBytes;
      LocalJobTotal := FVault.TotalJobBytes;
      LocalJobDone := FVault.TotalCopiedBytes;

      LocalIsFinished := FVault.IsFinished;
      LocalIsCanceled := FVault.IsCancelRequested;

      LocalCopiedCount := FVault.CopiedFileCount;
      LocalFailCount := FVault.FailCount;
      LocalSkipCount := FVault.SkipCount;

      while FLastLogIndex < FVault.LogList.Count do
      begin
        TempLog.Add(FVault.LogList[FLastLogIndex]);
        Inc(FLastLogIndex);
      end;
    finally
      FVault.Lock.Release; // 데이터 확보 완료! 자물쇠 즉시 해제
    end;

    // ==========================================================
    // 2. 화면 갱신 (자물쇠가 풀린 안전한 상태)
    // ==========================================================
    lblSourcePath.Caption := ExcludeTrailingPathDelimiter(ExtractFilePath(LocalSrc)) + '에서';
    lblTargetPath.Caption := ExcludeTrailingPathDelimiter(ExtractFilePath(LocalDest)) + '(으)로 복사';
    lblCurrentFile.Caption := '파일: ' + ExtractFileName(LocalSrc);

    // 로그 ListView 갱신
    if TempLog.Count > 0 then
    begin
      lvLog.Items.BeginUpdate;
      try
        for i := 0 to TempLog.Count - 1 do
        begin
          LogLine := TempLog[i];
          Item := lvLog.Items.Add;
          if Pos('[실패]', LogLine) > 0 then Item.Caption := '실패'
          else if Pos('[폴더]', LogLine) > 0 then Item.Caption := '폴더'
          else if Pos('[성공]', LogLine) > 0 then Item.Caption := '성공'
          else if Pos('[건너뜀]', LogLine) > 0 then Item.Caption := '건너뜀'
          else Item.Caption := '안내';

          Item.SubItems.Add(LogLine);
        end;
      finally
        lvLog.Items.EndUpdate;
      end;

      if lvLog.Items.Count > 0 then
        lvLog.Items[lvLog.Items.Count - 1].MakeVisible(False);
    end;

    // ==========================================================
    // 3. 잃어버렸던 디테일: 진행률 및 속도 계산 부활!
    // ==========================================================

    // (A) 단일 파일 진행률
    if LocalFileTotal > 0 then
      pbFile.Value := Round((LocalFileDone / LocalFileTotal) * 100)
    else if LocalSrc <> '' then
      pbFile.Value := 100;

    // (B) 전체 파일 진행률
    TotalCurrentCopied := LocalJobDone + LocalFileDone; // 완료된 용량 + 현재 굽고 있는 용량
    if LocalJobTotal > 0 then
    begin
      pbTotal.Value := Round((TotalCurrentCopied / LocalJobTotal) * 100);
      lblPercent.Caption := IntToStr(pbTotal.Value) + '% 완료';
    end;

    // (C) 복사 속도 및 남은 시간(ETA)
    ElapsedSec := (GetTickCount64 - FStartTick) div 1000;
    if (ElapsedSec > 0) and (TotalCurrentCopied > 0) then
    begin
      SpeedBytes := TotalCurrentCopied div ElapsedSec;
      lblCopySpeed.Caption := FormatBytes(SpeedBytes) + '/초';

      if LocalJobTotal > TotalCurrentCopied then
      begin
        RemainSec := (LocalJobTotal - TotalCurrentCopied) div SpeedBytes;
        lblRemainTime.Caption := Format('남은 시간: %d분 %d초', [RemainSec div 60, RemainSec mod 60]);
      end
      else
        lblRemainTime.Caption := '마무리 중...';
    end;

    // ==========================================================
    // 4. 작업 종료 처리 및 요약 라벨 업데이트
    // ==========================================================
    if LocalIsFinished then
    begin
      tmrProgress.Enabled := False; // 타이머 멈춤

      if ElapsedSec = 0 then ElapsedSec := 1; // 0 나누기 방지
      AvgSpeed := (TotalCurrentCopied / 1024 / 1024) / ElapsedSec;

      // 결과 요약 라벨에 예쁘게 채워넣기
      lblResultFileCount.Caption := Format('복사된 파일: %d 개', [LocalCopiedCount]);
      lblResultFailCount.Caption := Format('실패/건너뜀: %d 개 / %d 개', [LocalFailCount, LocalSkipCount]);
      lblResultTotalSize.Caption := Format('총 복사 크기: %s', [FormatBytes(TotalCurrentCopied)]);
      lblResultTime.Caption := Format('소요 시간: %d분 %d초', [ElapsedSec div 60, ElapsedSec mod 60]);
      lblResultAvgSpeed.Caption := Format('평균 속도: %.2f MB/초', [AvgSpeed]);

      // 취소/성공 분기 처리
      if LocalIsCanceled then
      begin
        pbFile.Value := 0;
        lblPercent.Caption := '취소됨';
        lblRemainTime.Caption := '-';
        pnlResultHeader.Caption := '백업이 사용자에 의해 취소되었습니다.';
        btnCancelBackup.Enabled := False;
        lblSummary.Font.Color := clRed;
      end
      else
      begin
        pbFile.Value := 100;
        pbTotal.Value := 100;
        lblPercent.Caption := '100% 완료';
        lblRemainTime.Caption := '완료되었습니다.';
        pnlResultHeader.Caption := '백업이 정상적으로 완료되었습니다.';
        lblSummary.Font.Color := clBlue;
      end;
      if pnlBackupResult.Visible = False then
        pnlBackupResult.Visible := True;

      // 로그 파일 저장 시도
      try
        FVault.LogList.SaveToFile(FCurrentBackupDest + 'BackupLog.txt', TEncoding.UTF8);
      except
      end;

      Application.ProcessMessages;
    end;

  finally
    TempLog.Free;
  end;
end;











{
procedure TfrmMain.DoBackupRecursive(const ASource, ATarget: string);
var
  SearchRec: TSearchRec;
  NewSource, NewTarget: string;
  FileSizeStr: string;
  LogIndex: Integer;
begin
  if FCancelBackup then Exit;

  if (FileGetAttr(ASource) and faDirectory) <> 0 then
  begin
    // 디렉토리 생성 및 로그 기록
    if ForceDirectories(ATarget) then
    begin
      // [스크린샷 7번] 디렉토리 생성 로그 (예: 1175. 디렉토리 생성 -> E:\HBD[...]\Users\...)
      LogIndex := FSuccessCount + FFailCount + FSkipCount + 1;
      FLogList.Add(Format('%d. 디렉토리 생성 -> %s', [LogIndex, ATarget]));
    end
    else
    begin
    // =========================================================
    // ★ 방어 코드: 클라우드 전용(온라인) 가짜 파일 건너뛰기
    // =========================================================
    var FileAttr := FileGetAttr(ASource);

    // $1000 = FILE_ATTRIBUTE_OFFLINE (데이터가 오프라인 상태임)
    // $400000 = FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS (윈도우 10 온디맨드 파일)
    if ((FileAttr and $1000) <> 0) or ((FileAttr and $400000) <> 0) then
    begin
      Inc(FSkipCount); // 아까 만들어둔 '건너 뛴 파일' 통계를 1 올림.

      // 스캔 단계에서 총 용량에 합산되었을 수 있으므로,
      // 진행률(%)이 꼬이지 않게 누적 용량은 더해주고 복사만 건너뜁.
      if TFile.Exists(ASource) then
        FPreviousCopiedSize := FPreviousCopiedSize + TFile.GetSize(ASource);
       LogIndex := FSuccessCount + FFailCount + FSkipCount;
       FLogList.Add(Format('%d. [클라우드 파일 건너뜀] %s', [LogIndex, ExtractFileName(ASource)]));

      Exit; // ★ 여기서 함수를 빠져나가므로 API가 에러를 뿜지 않음!
    end;


    end;

    if FindFirst(ASource + '\*', faAnyFile, SearchRec) = 0 then
    try
      repeat
        if (SearchRec.Name <> '.') and (SearchRec.Name <> '..') then
        begin

          // ★ 추가된 방어 코드: 가짜 폴더(정션 포인트)는 건너 뜀!
          if (SearchRec.Attr and faSymLink) <> 0 then
            Continue;

          NewSource := ASource + '\' + SearchRec.Name;
          NewTarget := ATarget + '\' + SearchRec.Name;
          DoBackupRecursive(NewSource, NewTarget);
        end;
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end
  else
  begin
    ForceDirectories(ExtractFilePath(ATarget));

    // =========================================================
    // ★ [실시간 UI 업데이트] 현재 복사 중인 경로와 파일명 표시
    // 델파이 내장 함수를 이용해 전체 경로에서 폴더와 파일명을 분리합니다.
    // =========================================================

    // ExtractFilePath: 'C:\Users\JY\Desktop\test.txt' -> 'C:\Users\JY\Desktop\'
    // ExtractFileName: 'C:\Users\JY\Desktop\test.txt' -> 'test.txt'

    // (라벨 이름은 실제 폼에 디자인해 두신 이름으로 맞춰주세요)
//    lblSourcePath.Caption := ExtractFilePath(ASource) + ' 에서';
//    lblTargetPath.Caption := ExtractFilePath(ATarget) + ' (으)로 복사';
//    lblCurrentFile.Caption := '파일: ' + ExtractFileName(ASource);

    // 라벨에 텍스트를 넣은 후 화면이 즉시 갱신되도록 숨통을 틔워줍니다.

    // UI 파일명 표시 (스크린샷 5번의 "파일: ijwhost.dll")
    // lblCurrentFile.Caption := '파일: ' + ExtractFileName(ASource);
    Application.ProcessMessages;

    // ★ 파일 복사 실행 및 결과 확인 ★
    if CopyFileEx(
      PChar(ASource), PChar(ATarget), @ThreadCopyProgressRoutine, Self, @FCancelBackup, COPY_FILE_RESTARTABLE) then
    begin
      // 복사 성공!
      Inc(FSuccessCount);
      if TFile.Exists(ASource) then
      begin
        FPreviousCopiedSize := FPreviousCopiedSize + TFile.GetSize(ASource);
        FileSizeStr := FormatBytes(TFile.GetSize(ASource)); // uUtils에 만든 FormatBytes 사용
      end;

      // [스크린샷 7번] 파일 복사 성공 로그
      LogIndex := FSuccessCount + FFailCount + FSkipCount;
      FLogList.Add(Format('%d. %s(%s) 복사 완료.', [LogIndex, ExtractFileName(ASource), FileSizeStr]));
    end
    else
    begin
      // 복사 실패! (권한 문제, 파일 사용 중 등)
      if not FCancelBackup then
      begin
        Inc(FFailCount);
        LogIndex := FSuccessCount + FFailCount + FSkipCount;
        FLogList.Add(Format('%d. %s 복사 실패! (경로: %s)', [LogIndex, ExtractFileName(ASource), SysErrorMessage(GetLastError)]));
      end;
    end;
  end;
end;



// API에서 호출하는 콜백 함수 (폼 객체를 lpData로 전달받아 UI를 제어한다)
function CopyProgressRoutine(
  TotalFileSize: LARGE_INTEGER;
  TotalBytesTransferred: LARGE_INTEGER;
  StreamSize: LARGE_INTEGER;
  StreamBytesTransferred: LARGE_INTEGER;
  dwStreamNumber: DWORD;
  dwCallbackReason: DWORD;
  hSourceFile: THandle;
  hDestinationFile: THandle;
  lpData: Pointer
): DWORD; stdcall;
var
  Context: PCopyContext;
  Main: TfrmMain;
  FilePercent: Integer;
  TotalPercent: Integer;
  ProjectedCopied: UInt64;
begin
  Result := PROGRESS_CONTINUE;

  Context := PCopyContext(lpData);
  if Context = nil then
    Exit;

  Main := TfrmMain(Context^.Owner);
  if (Main = nil) or (not Main.FBackupRunning) then
    Exit;

  if Main.FBackupCancel or Context^.CancelFlag then
  begin
    Context^.CancelFlag := True;
    Exit(PROGRESS_CANCEL);
  end;

  if TotalFileSize.QuadPart > 0 then
    FilePercent := Round((TotalBytesTransferred.QuadPart * 100.0) / TotalFileSize.QuadPart)
  else
    FilePercent := 0;

  if Main.FTotalBytesToCopy > 0 then
  begin
    ProjectedCopied := Main.FTotalBytesCopied + UInt64(TotalBytesTransferred.QuadPart);
    TotalPercent := Round((ProjectedCopied * 100.0) / Main.FTotalBytesToCopy);
  end
  else
    TotalPercent := 0;

  Main.FCurrentFilePercent := FilePercent;
  Main.FCurrentTotalPercent := TotalPercent;
end;
}




procedure TfrmMain.UpdateHeaderByPage(APage: TscAppPagerPage);
begin
  if APage = pgScan then
  begin
    lblTitle.Caption := '스캔';
    lblSubtitle.Caption := '백업할 드라이브와 대상 드라이브 정보를 수집합니다';
  end
  else if APage = pgSelect then
  begin
    if not FWarmupDone then Exit;
    lblTitle.Caption := '선택';
    lblSubtitle.Caption := '백업할 항목을 선택하고 대상 드라이브를 검토합니다';
  end
  else if APage = pgExecute then
  begin
    lblTitle.Caption := '백업';
    lblSubtitle.Caption := '설정을 확인하고 백업을 시작합니다';
  end
  else if APage = pgLog then
  begin
    lblTitle.Caption := '로그';
    lblSubtitle.Caption := '실행 결과와 오류를 확인합니다';
  end
  else
  begin
    lblTitle.Caption := 'Backup Manager';
    lblSubtitle.Caption := '';
  end;
end;

procedure TfrmMain.GoToPage(APage: TscAppPagerPage);
begin
  if AppPager.ActivePage = APage then
    Exit;

  AppPager.ActivePage := APage;
  UpdateHeaderByPage(APage);
end;


procedure TfrmMain.GenerateBackupList;
var
  Node: PVirtualNode;
  Data: PNodeData;
  TotalBackupSize: Int64;
  BackupList: TStringList;
begin
  TotalBackupSize := 0;
  BackupList := TStringList.Create;
  try
    // VST에 내장된 함수를 사용하면 체크된 노드만 빠르게 순회할 수 있음.
    Node := vstFolders.GetFirstChecked;

    while Assigned(Node) do
    begin
      Data := vstFolders.GetNodeData(Node);
      if Assigned(Data) and Assigned(Data.Entry) then
      begin
        // 1. 완전히 체크된 상태 (csCheckedNormal, csCheckedPressed)
        if vstFolders.CheckState[Node] in [csCheckedNormal, csCheckedPressed] then
        begin
          // 파일이거나, '완전히 체크된 폴더'라면 리스트에 추가하고 용량 합산
          // (폴더가 완전히 체크되었다면 그 하위 항목은 스킵해도 Magenta가 통째로 복사할 수 있음)
          BackupList.Add(Data.Entry.FullPath);
          TotalBackupSize := TotalBackupSize + Data.Entry.SizeBytes;

          // 핵심: 폴더가 완전히 체크되었다면, 그 하위 자식 노드들은 중복 합산하지 않도록 건너뛴다.
          if Data.Entry.IsFolder then
            Node := vstFolders.GetNextSibling(Node) // 자식들을 무시하고 다음 형제 노드로 점프
          else
            Node := vstFolders.GetNextChecked(Node);

          Continue;
        end
        else if vstFolders.CheckState[Node] in [csMixedNormal, csMixedPressed] then
        begin
          // 2. 부분 체크된 상태 (Mixed)
          // 이 폴더 자체의 용량을 더하거나 백업 리스트에 넣지 않는다.
          // 대신 하위 노드로 진입해서 '진짜 체크된' 알맹이만 찾도록 그냥 넘어감.
        end;
      end;

      Node := vstFolders.GetNextChecked(Node);
    end;

    // TODO: TotalBackupSize를 UI에 표시 (예: uUtils의 FormatSize 활용)
    // LabelTotalSize.Caption := FormatSize(TotalBackupSize);

    // TODO: 완성된 BackupList를 Magenta File Transfer 컴포넌트의 큐(Queue)에 전달

  finally
    BackupList.Free;
  end;
end;

{$REGION '경로나 파일 이름 등과 같이 Path와 관련된 함수들을 모아둔다.}

function ConvertToLogicalPath(const AFullPath: string): string;
var
  PathParts: TArray<string>;
  DriveLetter, TailPath: string;
begin
  // 예: 'C:\Users\Jy\AppData\Roaming\Test.txt'
  // '\'를 기준으로 경로를 쪼개어 배열(PathParts)에 담습니다.
  PathParts := AFullPath.Split(['\'], TStringSplitOptions.ExcludeEmpty);

  if Length(PathParts) = 0 then
    Exit(AFullPath);

  // PathParts[0] = 'C:'
  // PathParts[1] = 'Users'
  // PathParts[2] = 'Jy' (계정명)

  // 1. 사용자 프로필(Users) 폴더 하위인지 검사 (대소문자 무시)
  if (Length(PathParts) >= 3) and SameText(PathParts[1], 'Users') then
  begin
    // AppData 하위인지 추가 검사
    if (Length(PathParts) >= 5) and SameText(PathParts[3], 'AppData') then
    begin
      if SameText(PathParts[4], 'Roaming') then
      begin
        // 남은 뒷부분 경로 조립
        TailPath := string.Join('\', Copy(PathParts, 5, Length(PathParts) - 5));
        if TailPath <> '' then Exit('<AppDataRoaming>\' + TailPath)
        else Exit('<AppDataRoaming>');
      end
      else if SameText(PathParts[4], 'Local') then
      begin
        TailPath := string.Join('\', Copy(PathParts, 5, Length(PathParts) - 5));
        if TailPath <> '' then Exit('<AppDataLocal>\' + TailPath)
        else Exit('<AppDataLocal>');
      end;
    end;

    // AppData가 아닌 일반 User Profile (바탕화면, 문서 등)
    TailPath := string.Join('\', Copy(PathParts, 3, Length(PathParts) - 3));
    if TailPath <> '' then Exit('<UserProfile>\' + TailPath)
    else Exit('<UserProfile>');
  end;

  // 2. Users 폴더가 아닌 일반 드라이브 경로 처리 (예: C:\Work\...)
  DriveLetter := Copy(PathParts[0], 1, 1); // 'C:' 에서 'C'만 추출
  TailPath := string.Join('\', Copy(PathParts, 1, Length(PathParts) - 1));

  if TailPath <> '' then
    Result := '<Drive_' + DriveLetter + '>\' + TailPath
  else
    Result := '<Drive_' + DriveLetter + '>';
end;

// 1. 함수 정의 (shlwapi.dll 연결)
function PathCompactPathEx(pszOut: LPTSTR; pszSrc: LPCTSTR; cchMax: UINT; dwFlags: DWORD): BOOL; stdcall;
  external 'shlwapi.dll' name 'PathCompactPathExW'; // 유니코드 환경

function CompactPath(const APath: string; ALimit: Integer): string;
var
  Buffer: array[0..MAX_PATH] of Char;
begin
  // APath: 원본 경로
  // ALimit: 최대 문자 수 (null 종료 문자 포함)
  if PathCompactPathEx(Buffer, PChar(APath), ALimit, 0) then
    Result := Buffer
  else
    Result := APath; // 실패 시 원본 반환
end;


function TfrmMain.IsTopExcluded(const TopName: string): Boolean;
var
  S: string;
begin
  S := LowerCase(Trim(TopName));
  Result := False;

  // 기본 제외 폴더
  if SameText(S, '$recycle.bin') then Exit(True);
  if SameText(S, 'system volume information') then Exit(True);
  if SameText(S, 'recovery') then Exit(True);
  if SameText(S, 'perflogs') then Exit(True);
  if SameText(S, 'programdata') then Exit(True);
  if SameText(S, 'config.msi') then Exit(True);
  if SameText(S, ')N4L@0_') then Exit(True);
//  if SameText(S, 'Windows') then Exit(True);
  // 백업 모드
  if FBackupMode = 0 then
  begin
    // 기본 폴더만 표시
    if not SameText(S, 'Users') then
      Exit(True);
  end;

  // Windows 폴더 표시 옵션
  if (S = 'Windows') and (not FShowWindowsFolder) then
    Exit(True);

end;

function TfrmMain.IsChildExcluded(const ParentPath, Name: string): Boolean;
var
  P: string;
begin
  Result := False;
  P := ExcludeTrailingPathDelimiter(ParentPath);

  // AppData\Roaming 숨김
  if (not FShowRoamingFolder) and
     SameText(Name, 'Roaming') and
     SameText(ExtractFileName(P), 'AppData') then
    Exit(True);

  // C:\Windows\Fonts 숨김
  if (not FShowFontsFolder) and
     SameText(Name, 'Fonts') and
     SameText(P, IncludeTrailingPathDelimiter(ExtractFileDrive(P)) + 'Windows') then
    Exit(True);

  if //(not FShowFontsFolder) and
     SameText(Name, 'WinSxS') and
     SameText(P, IncludeTrailingPathDelimiter(ExtractFileDrive(P)) + 'Windows') then
    Exit(True);
end;


{$ENDREGION}




procedure TfrmMain.SetCustomUI;
begin

  // 1. 크기 조절 금지 스타일 설정
  Self.BorderStyle := bsSingle;
  // 2. 현재 폼이 있는 모니터의 작업 영역(Taskbar 제외 영역) 가져오기
  var WorkRect := Self.Monitor.WorkareaRect;
  // 3. 좌표와 크기 설정
//  Self.Left := WorkRect.Left;
//  Self.Top := WorkRect.Top;
//  Self.Width := WorkRect.Width;
//  Self.Height := WorkRect.Height;

  Self.Caption :=  'BackupRestore Manager version 2.0';//Format('Width: %d, Height: %d', [Self.Width, Self.Height]);

//  var PageWidth := AppPager.ActivePage.Width;

//  vstFolders.Width := PageWidth div 2;
//  vstFolders.Header.Columns[0].Width :=
//    vstFolders.Width - vstFolders.Header.Columns[1].Width -25;
//  pnlLeftBottom.Width := PageWidth div 2 -2;

//  scLabelL2.AutoSize := True;
  scLabelL2.AutoSize := false;
  scLabelL2.Width:= AppPager.Width -200;
end;

function GetShellSmallImageListHandle: THandle;
var
  SFI: SHFILEINFOW;
begin
  ZeroMemory(@SFI, SizeOf(SFI));
  Result := SHGetFileInfoW(
    PWideChar('C:\'),
    FILE_ATTRIBUTE_DIRECTORY,
    SFI,
    SizeOf(SFI),
    SHGFI_SYSICONINDEX or SHGFI_SMALLICON or SHGFI_USEFILEATTRIBUTES
  );
end;


procedure TfrmMain.InitShellImageList;
var
  H: THandle;
begin
  H := GetShellSmallImageListHandle;
  if H <> 0 then
  begin
    ilShell.ShareImages := True;
    ilShell.Handle := H;
    vstFolders.Images := ilShell;
  end;
end;


procedure TfrmMain.BuildRootModelFromTopList(const DriveRoot: string; List: TList);
var
  i: Integer;
  Top: PTopFolderSize;
  E: PEntry;
begin
  ClearTreeModel;

  FRootEntry := NewEntry(UpperCase(ExcludeTrailingPathDelimiter(DriveRoot)),
                         IncludeTrailingPathDelimiter(DriveRoot),
                         True, nil);
  FRootEntry^.IsRoot := True;
  FRootEntry^.HasChildren := True;
  FRootEntry^.ChildrenLoaded := True;
  FRootEntry^.SizeState := ssDone;

  for i := 0 to List.Count - 1 do
  begin
    Top := PTopFolderSize(List[i]);
    if Top = nil then Continue;

    // <Root Files>는 일단 제외 (원하면 나중에 가상 노드로 추가)
    if Top^.IsRootFiles then
      Continue;

    if IsTopExcluded(Top^.NameDisplay) then
      Continue;

    E := NewEntry(
      GetExplorerDisplayName(Top^.FullPath, Top^.NameDisplay),
      Top^.FullPath,
      True,
      FRootEntry
    );
    E^.SizeBytes := Top^.Bytes;
    E^.SizeState := ssDone;
    E^.HasChildren := HasVisibleChildren(E^.FullPath);

    FRootEntry^.Children.Add(E);
    Inc(FRootEntry^.SizeBytes, E^.SizeBytes);
  end;
end;


procedure TfrmMain.Button1Click(Sender: TObject);
var
  Item: TBackupItem;
begin
  if TDirUtils.ClassifyBackupPath('C:\', 'C:\Users\JY\Documents\Test.docx', Item) then
  begin
    ShowMessage(
      'Kind=' + TDirUtils.BackupPathKindToString(Item.Kind) + sLineBreak +
      'Relative=' + Item.RelativePath + sLineBreak +
      'Original=' + Item.OriginalPath
    );
  end;
end;


procedure TfrmMain.Button3Click(Sender: TObject);
begin
  if SelectFolderDialog1.Execute then
    Caption := SelectFolderDialog1.SelectedPathName;

end;

{
function CompareEntryNames(Item1, Item2: Pointer): Integer;
var
  A, B: PEntry;
begin
  A := Item1;
  B := Item2;
  Result := CompareText(A^.DisplayName, B^.DisplayName);
end;
}



function CompareEntriesFolderFirst(Item1, Item2: Pointer): Integer;
var
  A, B: PEntry;
begin
  A := PEntry(Item1);
  B := PEntry(Item2);

  if (A = nil) and (B = nil) then
    Exit(0);
  if A = nil then
    Exit(1);
  if B = nil then
    Exit(-1);

  // 폴더 먼저
  if A^.IsFolder <> B^.IsFolder then
  begin
    if A^.IsFolder then
      Exit(-1)
    else
      Exit(1);
  end;

  // 이름순
  Result := CompareText(A^.DisplayName, B^.DisplayName);
end;

procedure TfrmMain.EnsureChildrenLoaded(AEntry: PEntry);
var
  sr: TWin32FindDataW;
  h: THandle;
  mask, name, full: string;
  Child: PEntry;
  IsDir: Boolean;
begin
  if (AEntry = nil) or (not AEntry^.IsFolder) then
    Exit;

  if AEntry^.ChildrenLoaded then
    Exit;

  mask := IncludeTrailingPathDelimiter(AEntry^.FullPath) + '*';

  h := Winapi.Windows.FindFirstFileW(PWideChar(mask), sr);
  if h = INVALID_HANDLE_VALUE then
  begin
    AEntry^.HasChildren := False;
    AEntry^.ChildrenLoaded := True;
    Exit;
  end;

  try
    repeat
      // . / ..
      if (sr.cFileName[0] = '.') and
         ((sr.cFileName[1] = #0) or
         ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
        Continue;

      // 정션/심볼릭 링크 제외
      if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
        Continue;

      name := string(sr.cFileName);

      // junk 파일 제외
      if IsExcludedFileByPolicy(name) then
        Continue;

      // 기존 사용자 정의 제외 규칙
      if IsExcludedFileByPolicy(name) then
        Continue;

      full := IncludeTrailingPathDelimiter(AEntry^.FullPath) + name;
      IsDir := (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0;

      Child := NewEntry(name, full, IsDir, AEntry);

      if IsDir then
      begin
        // ★ 성능 핵심:
        // 자식 폴더 존재 여부를 여기서 다시 검사하지 않음
        // 폴더면 일단 확장 가능으로 둠
        Child^.HasChildren := True;
        Child^.SizeState := ssQueued;
      end
      else
      begin
        Child^.HasChildren := False;
        Child^.SizeBytes := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);
        Child^.SizeState := ssDone;
      end;

      AEntry^.Children.Add(Child);

    until not Winapi.Windows.FindNextFileW(h, sr);
  finally
    Winapi.Windows.FindClose(h);
  end;

  AEntry^.ChildrenLoaded := True;

  // ★ 한 번만 정렬
  if AEntry^.Children.Count > 1 then
    AEntry^.Children.Sort(@CompareEntriesFolderFirst);

  // ★ 직계 자식 폴더 용량 계산 시작
  StartBranchSizeWorker(AEntry);
end;



{
procedure TfrmMain.EnsureChildrenLoaded(AEntry: PEntry);
var
  sr: TWin32FindDataW;
  h: THandle;
  mask, name, full: string;
  Child: PEntry;
  IsDir: Boolean;
begin
  if (AEntry = nil) or (not AEntry^.IsFolder) then Exit;
  if AEntry^.ChildrenLoaded then Exit;

  mask := IncludeTrailingPathDelimiter(AEntry^.FullPath) + '*';

  h := Winapi.Windows.FindFirstFileW(PWideChar(mask), sr);
  if h = INVALID_HANDLE_VALUE then
  begin
    AEntry^.HasChildren := False;
    AEntry^.ChildrenLoaded := True;
    Exit;
  end;

  try
    repeat
      if (sr.cFileName[0] = '.') and
         ((sr.cFileName[1] = #0) or
         ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
        Continue;

      if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
        Continue;

      name := string(sr.cFileName);

      if IsHiddenJunkFile(name) then
        Continue;

      if IsChildExcluded(AEntry^.FullPath, name) then
        Continue;

      full := IncludeTrailingPathDelimiter(AEntry^.FullPath) + name;
      IsDir := (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0;

      Child := NewEntry(name, full, IsDir, AEntry);

      Child^.PendingChildState := Child^.CheckedState;

      if Child^.IsFolder then
      begin
        Child^.HasChildren := HasVisibleChildren(full);
        Child^.SizeState := ssQueued;
      end
      else
      begin
        Child^.SizeBytes := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);
        Child^.SizeState := ssDone;
      end;

      AEntry^.Children.Add(Child);

      AEntry^.Children.Sort(@CompareEntriesFolderFirst);  // 폴더  파일 순으로 정렬
      StartBranchSizeWorker(AEntry);

    until not Winapi.Windows.FindNextFileW(h, sr);
  finally
    Winapi.Windows.FindClose(h);
  end;

  AEntry^.ChildrenLoaded := True;

  // 자식 로딩 후 부모 상태 다시 계산
  AEntry^.CheckedState := RecalcEntryFromChildren(AEntry);
  UpdateAncestorChecks(AEntry);

  StartBranchSizeWorker(AEntry);
end;
}


function GetFolderSizeFast(const Path: string): UInt64;
var
  sr: TWin32FindDataW;
  h: THandle;
  full: string;
begin
  Result := 0;

  h := FindFirstFileW(PWideChar(Path + '\*'), sr);
  if h = INVALID_HANDLE_VALUE then Exit;

  try
    repeat
      // 1. '.' 와 '..' 폴더 건너뛰기 (기존과 동일)
      if (sr.cFileName[0] = '.') and
         ((sr.cFileName[1] = #0) or ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
        Continue;

      // =========================================================
      // ★ 핵심 추가: 바로가기 폴더(정션 포인트) 스캔 제외!
      // 이 한 줄이 Application Data 같은 가짜 폴더 진입을 막아줍니다.
      // =========================================================
      if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
        Continue;

      full := Path + '\' + string(sr.cFileName);

      // 3. 폴더면 재귀 호출, 파일이면 용량 합산 (기존과 동일)
      if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
        Inc(Result, GetFolderSizeFast(full))
      else
        Inc(Result, (UInt64(sr.nFileSizeHigh) shl 32) + sr.nFileSizeLow);

    until not FindNextFileW(h, sr);
  finally
    WinApi.Windows.FindClose(h);
  end;
end;

function IsDotDir(const Data: TWin32FindDataW): Boolean;
begin
  Result :=
    (Data.cFileName[0] = '.') and
    ((Data.cFileName[1] = #0) or
     ((Data.cFileName[1] = '.') and (Data.cFileName[2] = #0)));
end;

function GetSysIconIndex(const APath: string; IsFolder: Boolean): Integer;
var
  SFI: SHFILEINFOW;
  Flags: UINT;
  P: string;
begin
  Result := -1;
  ZeroMemory(@SFI, SizeOf(SFI));

  P := ExcludeTrailingPathDelimiter(APath);
  Flags := SHGFI_SYSICONINDEX or SHGFI_SMALLICON or SHGFI_USEFILEATTRIBUTES;

  if IsFolder then
  begin
    if SHGetFileInfoW(PWideChar(P), FILE_ATTRIBUTE_DIRECTORY, SFI, SizeOf(SFI), Flags) <> 0 then
      Result := SFI.iIcon;
  end
  else
  begin
    if SHGetFileInfoW(PWideChar(P), FILE_ATTRIBUTE_NORMAL, SFI, SizeOf(SFI), Flags) <> 0 then
      Result := SFI.iIcon;
  end;
end;




function AddOrFindTop(List: TList; const ANameDisplay, AFullPath: string; IsRootFiles: Boolean): Integer;
var
  i: Integer;
  p: PTopFolderSize;
begin
  // FullPath로 유일성 보장
  for i := 0 to List.Count - 1 do
  begin
    p := PTopFolderSize(List[i]);
    if (p <> nil) and SameText(p^.FullPath, AFullPath) then
      Exit(i);
  end;

  New(p);
  p^.NameDisplay := ANameDisplay;
  p^.FullPath := AFullPath;
  p^.Bytes := 0;
  p^.IsRootFiles := IsRootFiles;
  Result := List.Add(p);
end;

function RootTopNameFromFull(const RootPath, FullPath: string): string;
var
  s: string;
  p: Integer;
begin
  // RootPath는 반드시 'C:\' 형태로 들어온다고 가정
  s := FullPath;

  // 혹시 FullPath가 RootPath로 시작하지 않으면 빈값
  if not StartsText(RootPath, s) then
    Exit('');

  // 'C:\' 이후 문자열
  s := Copy(s, Length(RootPath) + 1, MaxInt);  // ex) 'Windows\WinSxS\...'
  p := Pos('\', s);
  if p = 0 then
    Result := s
  else
    Result := Copy(s, 1, p - 1);
end;

function EnsureRootFilesIndex(List: TList): Integer;
var
  i: Integer;
  p: PTopFolderSize;
begin
  // 이미 있으면 그 인덱스
  for i := 0 to List.Count - 1 do
  begin
    p := PTopFolderSize(List[i]);
    if (p <> nil) and p^.IsRootFiles then
      Exit(i);
  end;

  // 없으면 생성
  New(p);
  p^.NameDisplay := '<Root Files>';
  p^.FullPath := '<ROOTFILES>';
  p^.Bytes := 0;
  p^.IsRootFiles := True;
  Result := List.Add(p);
end;

{
function CompareTopNames(Item1, Item2: Pointer): Integer;          // <-------------- 사용하지 않는 함수
var
  a, b: PTopFolderSize;
begin
  a := PTopFolderSize(Item1);
  b := PTopFolderSize(Item2);

  if (a = nil) or (b = nil) then
  begin
    Result := 0;
    Exit;
  end;
  // <Root Files>는 맨 아래
  if a^.IsRootFiles <> b^.IsRootFiles then
  begin
    if a^.IsRootFiles then
      Result := 1
    else
      Result := -1;
    Exit;
  end;

  Result := CompareText(a^.NameDisplay, b^.NameDisplay);
end;
}

function GetExplorerDisplayName(const FullPath: string): string;
var
  pidl: PItemIDList;
  sfga: ULONG;
  buf: array[0..MAX_PATH-1] of WideChar;
begin
  Result := '';
  pidl := nil;

  // 파일시스템 경로 -> PIDL
  if FAILED(SHParseDisplayName(PWideChar(FullPath), nil, pidl, 0, sfga)) then
    Exit;
  try
    // 탐색기 표시 이름
    if SHGetPathFromIDListW(pidl, buf) then
    begin
      // 위 줄은 경로 확인용이고
      // 표시명은 SHGetFileInfo가 더 간단히 가져옵니다.
    end;

    // SHGetFileInfo로 DisplayName 받기
    // (PIDL 기반 호출)
    var sfi: SHFILEINFO;
    ZeroMemory(@sfi, SizeOf(sfi));
    SHGetFileInfo(PChar(pidl), 0, sfi, SizeOf(sfi), SHGFI_PIDL or SHGFI_DISPLAYNAME);
    Result := sfi.szDisplayName;

  finally
    CoTaskMemFree(pidl);
  end;
end;


{$REGION 'Form UI Functions'}

procedure TfrmMain.ApplyTheme;
begin
  TStyleManager.TrySetStyle('Windows11 Modern Light');

  if TStyleManager.IsCustomStyleActive then       // 윈도우가 다크 모드인지 확인 후 스타일 적용 (델파이 최신 버전은 이를 자동으로 감지하는 기능을 제공)
  begin
    TStyleManager.TrySetStyle('Windows11 Modern Dark');
  end;
  {
  else
  begin

  with pnlBackupDriveHeader do
  begin
    StyleElements := [seBorder];
    Color := clActiveCaption;
    Font.Color := clBtnText;
  end;

  with pnlCheckSettingsHeader do
  begin
    StyleElements := [seBorder];
    Color := clActiveCaption;
    Font.Color := clMaroon;
  end;
  end;}


end;

procedure TfrmMain.EnterWarmupUI;
begin
  AppPager.ActivePage := pgScan;

  pbScanProcess.Visible := True;
  pbScanProcess.Min := 0;
  pbScanProcess.Max := 100;
  pbScanProcess.Position := 0;

  // Marquee
  pbScanProcess.Style := pbstMarquee;
  pbScanProcess.MarqueeInterval := 30;

//  Label6.Font.Color := RGB(72, 178, 233);
end;

procedure TfrmMain.LeaveWarmupUI;
begin
  // Select로 넘어가기 직전에 꺼도 되고 유지해도 됨
  pbScanProcess.Style := pbstNormal;
  pbScanProcess.Position := 0;
end;

procedure TfrmMain.SetWarmupLines(const A1, A2, A3: string);
begin
  scLabelL1.Caption := A1;
  scLabelL2.Caption := A2;
  scLabelL3.Caption := A3;
end;


procedure TfrmMain.GoWarmup;
begin
end;

procedure TfrmMain.GoSelect;
begin
  if not FWarmupDone then Exit;
  AppPager.ActivePage := pgSelect;
end;

procedure TfrmMain.InitTargetDriveList;
begin
  lvTargetDrives.ViewStyle := vsReport;
  lvTargetDrives.ReadOnly := True;
  lvTargetDrives.RowSelect := True;
  lvTargetDrives.HideSelection := False;
  lvTargetDrives.MultiSelect := False;

  lvTargetDrives.Columns.Clear;

  with lvTargetDrives.Columns.Add do
  begin
    Alignment := taLeftJustify;
    Caption := '드라이브';
    Width := 206;
  end;

  with lvTargetDrives.Columns.Add do
  begin
    Alignment := taCenter;
    Caption := '유형';
    Width := 54;
  end;

  with lvTargetDrives.Columns.Add do
  begin
    Alignment := taRightJustify;
    Caption := '총 크기';
    Width := 72;
  end;

  with lvTargetDrives.Columns.Add do
  begin
    Alignment := taRightJustify;
    Caption := '여유 공간';
    Width := 72;
  end;

  with lvTargetDrives.Columns.Add do
  begin
    Alignment := taLeftJustify;
    Caption := '상태';
    Width := 72;
  end;
end;

{$ENDREGION}


procedure TfrmMain.LoadExcludeSubtreesFromIni;
begin

end;

//=================================================================================================================

procedure TfrmMain.LoadProgramIni;
var
  Ini: TIniFile;
  IniPath: string;
begin
  IniPath := ChangeFileExt(Application.ExeName, '.ini');

  FBackupMode := 1;
  FShowWindowsFolder := True;
  FShowFontsFolder := False;
  FShowRoamingFolder := False;

  if not FileExists(IniPath) then
    Exit;

  Ini := TIniFile.Create(IniPath);
  try
    FBackupMode := Ini.ReadInteger('프로그램 설정', '백업 모드', 1);
    FShowWindowsFolder := Ini.ReadInteger('프로그램 설정', 'Windows 폴더 표시', 1) <> 0;
    FShowFontsFolder := Ini.ReadInteger('프로그램 설정', 'Fonts 폴더 표시', 0) <> 0;
    FShowRoamingFolder := Ini.ReadInteger('프로그램 설정', 'Roaming 폴더 표시', 0) <> 0;
  finally
    Ini.Free;
  end;
end;

procedure TfrmMain.StartBranchSizeWorker(AParentEntry: PEntry);
var
  TaskList: TList;
  i: Integer;
begin
  if AParentEntry = nil then Exit;
  if AParentEntry^.Children.Count = 0 then Exit;

  TaskList := TList.Create;
  for i := 0 to AParentEntry^.Children.Count - 1 do
    if PEntry(AParentEntry^.Children[i])^.IsFolder then
      TaskList.Add(AParentEntry^.Children[i]);

  if TaskList.Count = 0 then
  begin
    TaskList.Free;
    Exit;
  end;

  TThread.CreateAnonymousThread(
    procedure
    var
      j: Integer;
      E: PEntry;
      SizeCopy: UInt64;
    begin
      try
        for j := 0 to TaskList.Count - 1 do
        begin
          if FShuttingDown then Exit;

          E := PEntry(TaskList[j]);
          if E = nil then Continue;

          TThread.Synchronize(nil,
            procedure
            begin
              if FShuttingDown then Exit;
              E^.SizeState := ssScanning;
              vstFolders.Invalidate;
            end);

          SizeCopy := GetFolderSizeFast(E^.FullPath);

          TThread.Synchronize(nil,
            procedure
            begin
              if FShuttingDown then Exit;

              // 0바이트 폴더를 숨기고 싶지 않으면 그대로 둠
              E^.SizeBytes := SizeCopy;
              E^.SizeState := ssDone;
              vstFolders.Invalidate;
            end);
        end;
      finally
        TaskList.Free;
      end;
    end).Start;
end;

function TfrmMain.HasVisibleChildren(const FolderPath: string): Boolean;
var
  sr: TWin32FindDataW;
  h: THandle;
  mask, name: string;
begin
  Result := False;
  mask := IncludeTrailingPathDelimiter(FolderPath) + '*';

  h := Winapi.Windows.FindFirstFileW(PWideChar(mask), sr);
  if h = INVALID_HANDLE_VALUE then
    Exit;

  try
    repeat
      if (sr.cFileName[0] = '.') and
         ((sr.cFileName[1] = #0) or
         ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
        Continue;

      if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
        Continue;

      name := string(sr.cFileName);
      if IsChildExcluded(FolderPath, name) then
        Continue;

      Result := True;
      Exit;

    until not Winapi.Windows.FindNextFileW(h, sr);
  finally
    Winapi.Windows.FindClose(h);
  end;
end;


function TfrmMain.NewEntry(const ADisplay, APath: string; AIsFolder: Boolean; AParent: PEntry): PEntry;
begin
  New(Result);

  Result^.DisplayName := ADisplay;
  Result^.FullPath := APath;
  Result^.SizeBytes := 0;
  Result^.SizeState := ssUnknown;
  Result^.IsFolder := AIsFolder;
  Result^.HasChildren := False;
  Result^.ChildrenLoaded := False;
  Result^.Parent := AParent;
  Result^.Children := TList.Create;
  Result^.IconIndex := GetSysIconIndex(APath, AIsFolder);
  Result^.IsRoot := False;

  Result^.CheckedState := csUncheckedNormal;
  Result^.PendingChildState := csUncheckedNormal;
end;

procedure TfrmMain.pgSelectESnter(Sender: TObject);
begin
  if lvTargetDrives.Items.Count > 1 then
  begin
    lvTargetDrives.ItemIndex := 1;
    lvTargetDrives.Selected := lvTargetDrives.Items[1];
    lvTargetDrives.Items[1].Focused := True;
    lvTargetDrivesSelectItem(lvTargetDrives, lvTargetDrives.Items[1], True);
  end;
end;

procedure TfrmMain.ApplyCheckDown(AEntry: PEntry; AState: TCheckState);
var
  i: Integer;
  Child: PEntry;
begin
  if AEntry = nil then
    Exit;

  AEntry^.CheckedState := AState;
  AEntry^.PendingChildState := AState;

  for i := 0 to AEntry^.Children.Count - 1 do
  begin
    Child := PEntry(AEntry^.Children[i]);
    ApplyCheckDown(Child, AState);
  end;
end;

function TfrmMain.CalcEntryStateFromChildren(AEntry: PEntry): TCheckState;
var
  i: Integer;
  Child: PEntry;
  HasChecked, HasUnchecked, HasMixed: Boolean;
begin
  if (AEntry = nil) or (AEntry^.Children.Count = 0) then
    Exit(AEntry^.CheckedState);

  HasChecked := False;
  HasUnchecked := False;
  HasMixed := False;

  for i := 0 to AEntry^.Children.Count - 1 do
  begin
    Child := PEntry(AEntry^.Children[i]);

    case Child^.CheckedState of
      csCheckedNormal:
        HasChecked := True;
      csUncheckedNormal:
        HasUnchecked := True;
    else
      HasMixed := True;
    end;

    if HasMixed or (HasChecked and HasUnchecked) then
      Exit(csMixedNormal);
  end;

  if HasChecked and not HasUnchecked then
    Result := csCheckedNormal
  else if HasUnchecked and not HasChecked then
    Result := csUncheckedNormal
  else
    Result := csUncheckedNormal;
end;

procedure TfrmMain.UpdateAncestorsFromEntry(AEntry: PEntry);
begin
  if AEntry = nil then
    Exit;

  AEntry := AEntry^.Parent;
  while AEntry <> nil do
  begin
    AEntry^.CheckedState := CalcEntryStateFromChildren(AEntry);
    AEntry := AEntry^.Parent;
  end;
end;




procedure TfrmMain.FreeEntryRecursive(AEntry: PEntry);
var
  i: Integer;
begin
  if AEntry = nil then Exit;

  for i := 0 to AEntry^.Children.Count - 1 do
    FreeEntryRecursive(PEntry(AEntry^.Children[i]));

  AEntry^.Children.Free;
  Dispose(AEntry);
end;

procedure TfrmMain.ClearTreeModel;
begin
  if FRootEntry <> nil then
  begin
    FreeEntryRecursive(FRootEntry);
    FRootEntry := nil;
  end;
end;



procedure TfrmMain.CloseButtonClick(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TfrmMain.SetChildrenCheckState(Node: PVirtualNode; State: TCheckState);
var
  ch: PVirtualNode;
begin
  ch := vstFolders.GetFirstChild(Node);
  while ch <> nil do
  begin
    // 자식도 동일 상태로
    vstFolders.CheckState[ch] := State;

    // 폴더면 하위까지 전파
    if vstFolders.ChildCount[ch] > 0 then
      SetChildrenCheckState(ch, State);

    ch := vstFolders.GetNextSibling(ch);
  end;
end;

function TfrmMain.CalcParentState(Parent: PVirtualNode): TCheckState;
var
  ch: PVirtualNode;
  anyChecked, anyUnchecked, anyMixed: Boolean;
  st: TCheckState;
begin
  anyChecked := False;
  anyUnchecked := False;
  anyMixed := False;

  ch := vstFolders.GetFirstChild(Parent);
  while ch <> nil do
  begin
    st := vstFolders.CheckState[ch];
    case st of
      csCheckedNormal: anyChecked := True;
      csUncheckedNormal: anyUnchecked := True;
    else
      anyMixed := True; // csMixedNormal 등
    end;

    if anyMixed or (anyChecked and anyUnchecked) then
      Exit(csMixedNormal);

    ch := vstFolders.GetNextSibling(ch);
  end;

  if anyChecked and (not anyUnchecked) then
    Result := csCheckedNormal
  else if anyUnchecked and (not anyChecked) then
    Result := csUncheckedNormal
  else
    Result := csUncheckedNormal; // 자식이 0개면 기본
end;

procedure TfrmMain.UpdateParentsCheckState(Node: PVirtualNode);
var
  p: PVirtualNode;
  st: TCheckState;
begin
  p := Node.Parent;
  while p <> nil do
  begin
    st := CalcParentState(p);
    vstFolders.CheckState[p] := st;
    p := p.Parent;
  end;
end;


procedure TfrmMain.CalculateSelectedSize(out TotalSize: UInt64; out PendingCount: Integer);
var
  N: PVirtualNode;
  D: PNodeData;
begin
  TotalSize := 0;
  PendingCount := 0;

  N := vstFolders.GetFirst;
  while N <> nil do
  begin
    if vstFolders.CheckState[N] = csCheckedNormal then
    begin
      // 상위에 이미 체크된 폴더가 있으면 중복 합산 금지
      if not HasCheckedAncestor(N) then
      begin
        D := vstFolders.GetNodeData(N);
        if (D <> nil) and (D^.Entry <> nil) then
        begin
          case D^.Entry^.SizeState of
            ssDone:
              Inc(TotalSize, D^.Entry^.SizeBytes);

            ssQueued, ssScanning, ssUnknown:
              Inc(PendingCount);
          end;
        end;
      end;
    end;

    N := vstFolders.GetNext(N);
  end;
end;




procedure TfrmMain.UpdateSelectedSizeCaption;
var
  TotalSize: UInt64;
  PendingCount: Integer;
begin
{
  CalculateSelectedSize(TotalSize, PendingCount);

  if PendingCount = 0 then
    lblSelectedSize.Caption := '선택된 데이터: ' + FormatBytes(TotalSize)
  else
    lblSelectedSize.Caption := '선택된 데이터: ' + FormatBytes(TotalSize) +
    '  (미계산 ' + IntToStr(PendingCount) + '개)';
     }
end;


procedure TfrmMain.UIUpdateQueued(const L1, L2, L3: string);
begin
  TThread.Queue(nil,
    procedure
    begin
      scLabelL1.Caption := L1;
      scLabelL2.Caption := TDirUtils.GetShortPath(L2, pbScanProcess.Width - 60 );
      scLabelL3.Caption := L3;
    end);
end;

procedure TfrmMain.UIUpdateThrottled(const L1, L2, L3: string; var LastTick: Cardinal; IntervalMS: Cardinal);
var
  nowT: Cardinal;
begin
  nowT := GetTickCount;
  if (nowT - LastTick) >= IntervalMS then
  begin
    LastTick := nowT;
    UIUpdateQueued(L1, L2, L3);
  end;
end;

function TfrmMain.GetExplorerDisplayName(const FullPath, FallbackName: string): string;
var
  pidl: PItemIDList;
  attrs: ULONG;
  sfi: SHFILEINFO;
begin
  Result := FallbackName;
  pidl := nil;

  if FAILED(SHParseDisplayName(PWideChar(FullPath), nil, pidl, 0, attrs)) then
    Exit;

  try
    ZeroMemory(@sfi, SizeOf(sfi));
    SHGetFileInfo(PChar(pidl), 0, sfi, SizeOf(sfi), SHGFI_PIDL or SHGFI_DISPLAYNAME);
    if sfi.szDisplayName <> '' then
      Result := sfi.szDisplayName;
  finally
    CoTaskMemFree(pidl);
  end;
end;

procedure TfrmMain.NavPush(const Path: string);
var i: Integer;
begin
  if Path='' then Exit;

  // 같은 항목 연속이면 스킵
  if (FNavIndex >= 0) and SameText(FNavHistory[FNavIndex], Path) then Exit;

  // 앞으로 기록 삭제
  for i := FNavHistory.Count-1 downto FNavIndex+1 do
    FNavHistory.Delete(i);

  FNavHistory.Add(Path);
  FNavIndex := FNavHistory.Count-1;

//  scEditPath.Text := Path;
end;


function BeautifyName(const S: string): string;
var
  i: Integer;
  makeUpper: Boolean;
begin
  Result := LowerCase(S);
  makeUpper := True;

  for i := 1 to Length(Result) do
  begin
    if makeUpper and CharInSet(Result[i], ['a'..'z']) then
    begin
      Result[i] := UpCase(Result[i]);
      makeUpper := False;
    end
    else
      makeUpper := CharInSet(Result[i], [' ', '-', '(', ')']);
  end;
end;

function MapSpecialFolderName(const S: string): string;
begin
  if SameText(S, 'users') then
    Exit('사용자');

  if SameText(S, 'documents') then
    Exit('문서');

  if SameText(S, 'downloads') then
    Exit('다운로드');

  if SameText(S, 'desktop') then
    Exit('바탕 화면');

  Result := BeautifyName(S);
end;



function TfrmMain.FormatBytes(B: UInt64): string;
const
  KB = 1024.0;
  MB = KB * 1024.0;
  GB = MB * 1024.0;
  TB = GB * 1024.0;
var
  x: Double;
begin
  x := B;
  if x >= TB then Exit(Format('%.2f TB', [x / TB]));
  if x >= GB then Exit(Format('%.2f GB', [x / GB]));
  if x >= MB then Exit(Format('%.2f MB', [x / MB]));
  if x >= KB then Exit(Format('%.2f KB', [x / KB]));
  Result := Format('%d 바이트', [B]);
end;

{
function TfrmMain.DirExistsWin(const Path: string): Boolean;
var
  attr: DWORD;
begin
  attr := GetFileAttributes(PChar(Path));
  Result := (attr <> INVALID_FILE_ATTRIBUTES) and ((attr and FILE_ATTRIBUTE_DIRECTORY) <> 0);
end;
}

function TfrmMain.AddSlash(const S: string): string;
begin
  Result := IncludeTrailingPathDelimiter(S);
end;

function TfrmMain.StartsWithTextCI(const S, Prefix: string): Boolean;
begin
  // case-insensitive startswith
  Result := (Length(S) >= Length(Prefix)) and SameText(Copy(S, 1, Length(Prefix)), Prefix);
end;

procedure TfrmMain.EnsureVSTColumns;
begin
  vstFolders.Header.Options := vstFolders.Header.Options + [hoVisible, hoColumnResize];

  if vstFolders.Header.Columns.Count < 2 then
  begin
    vstFolders.Header.Columns.Clear;

    with vstFolders.Header.Columns.Add do
    begin
      Text := '이름';
      Width := 420;
    end;

    with vstFolders.Header.Columns.Add do
    begin
      Text := '용량';
      Width := 140;
      Alignment := taRightJustify;
    end;
  end;
end;

function CompareTopName(Item1, Item2: Pointer): Integer;
var
  A, B: PTopFolderSize;
begin
  A := PTopFolderSize(Item1);
  B := PTopFolderSize(Item2);

  // <Root Files>를 맨 위로 고정하고 싶으면 아래 두 줄 유지
  if SameText(A^.NameDisplay, '<root files>') and not SameText(B^.NameDisplay, '<root files>') then Exit(-1);
  if not SameText(A^.NameDisplay, '<root files>') and SameText(B^.NameDisplay, '<root files>') then Exit(1);

  Result := CompareText(A^.NameDisplay, B^.NameDisplay);
end;

procedure TfrmMain.DoWarmup_ScanAllThenShow;
begin
  FWarmupDone := False;
  GoWarmup;

  EnterWarmupUI;
  // 마퀴 프로그레스바는 이미 설정하신 그대로 유지
  SetWarmupLines('드라이브 확인 중…', '스캔 준비…', '잠시만요…');

  ScanAllItemsWithProgress;
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin
  DoWarmup_ScanAllThenShow;
  SetCustomUI;
end;

procedure TfrmMain.FreeTopList(var List: TList);
var
  i: Integer;
begin
  if List = nil then Exit;

  for i := 0 to List.Count - 1 do
    Dispose(PTopFolderSize(List[i]));

  List.Free;
  List := nil;
end;

function CompactPathForScLabel(const Path: string): string;
var
  L: Integer;
  P1, P2: Integer;
begin
  Result := Path;

  // 너무 짧으면 그대로
  L := Length(Path);
  if L < 40 then
    Exit;

  // 첫 번째 "\" 찾기
  P1 := Pos('\', Path);
  if P1 = 0 then
    Exit;

  // 마지막 "\" 찾기
  P2 := LastDelimiter('\', Path);
  if (P2 <= P1) then
    Exit;

  // C:\Folder\...\LastFolder 형태
  Result :=
    Copy(Path, 1, P1 + 12) +  // 앞부분 조금
    '...\'
    + Copy(Path, P2 + 1, MaxInt);
end;

procedure TfrmMain.ScanAllItemsWithProgress;
var
  driveRoot: string;
begin
  if not FindWindowsInstallDrive(driveRoot) then
  begin
    UIUpdateQueued('드라이브 확인 완료', 'Windows 설치를 못 찾음', '수동 선택이 필요합니다');
    Exit;
  end;

  driveRoot := IncludeTrailingPathDelimiter(driveRoot);

  LoadProgramIni;

  UIUpdateQueued('드라이브 확인 완료', '전체 스캔 준비…', '대상: ' + driveRoot);

  TThread.CreateAnonymousThread(
    procedure
    var
      stack: TStringList;
      curPath, mask, fullName, topName, topPath: string;
      sr: TWin32FindDataW;
      h: THandle;
      fileSize, totalBytes: UInt64;
      root: string;
      idxRootFiles, idxTop: Integer;
      lastTick: Cardinal;
      LocalList: TList;
      ListToSend: TList;

      procedure AddBytesToTop(const ATopName: string; const ABytes: UInt64);
      begin
        topPath := IncludeTrailingPathDelimiter(root + ATopName);
        idxTop := AddOrFindTop(LocalList, ATopName, topPath, False);
        Inc(PTopFolderSize(LocalList[idxTop])^.Bytes, ABytes);
      end;


      function RootTopNameFromFull(const RootPath, FullPath: string): string;
      var
        Rel: string;
        P: Integer;
      begin
        Result := '';
        if not StartsText(RootPath, FullPath) then
          Exit;

        Rel := Copy(FullPath, Length(RootPath) + 1, MaxInt);
        P := Pos('\', Rel);
        if P = 0 then
          Result := Rel
        else
          Result := Copy(Rel, 1, P - 1);
      end;

      procedure PreloadRootTopFolders;
      var
        name, full: string;
      begin
        h := Winapi.Windows.FindFirstFileW(PWideChar(root + '*'), sr);
        if h = INVALID_HANDLE_VALUE then
          Exit;

        try
          repeat
            if IsDotDir(sr) then
              Continue;

            if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
              Continue;

            if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) = 0 then
              Continue;

            name := string(sr.cFileName);

            if IsTopExcluded(name) then
              Continue;

            // ★ 루트 1단에서도 스캔 제외 서브트리 반영
            if ShouldSkipScanSubtree(root, name) then
              Continue;

            full := IncludeTrailingPathDelimiter(root + name);
            AddOrFindTop(LocalList, name, full, False);

          until not Winapi.Windows.FindNextFileW(h, sr);
        finally
          Winapi.Windows.FindClose(h);
        end;
      end;

    begin
      LocalList := nil;
      ListToSend := nil;

      try
        root := driveRoot;
        totalBytes := 0;
        lastTick := GetTickCount;

        LocalList := TList.Create;
        idxRootFiles := EnsureRootFilesIndex(LocalList);

        PreloadRootTopFolders;

        stack := TStringList.Create;
        try
          stack.Add(root);

          UIUpdateQueued('스캔 시작', '드라이브 전체를 한 번만 훑습니다', root);

          while stack.Count > 0 do
          begin
            curPath := stack[stack.Count - 1];
            stack.Delete(stack.Count - 1);

            UIUpdateThrottled(
              '스캔 중…',
              TDirUtils.GetShortPath(curPath, 1200),
              '누적: ' + FormatBytes(totalBytes),
              lastTick, 200
            );

            mask := curPath + '*';
            h := Winapi.Windows.FindFirstFileW(PWideChar(mask), sr);
            if h = INVALID_HANDLE_VALUE then
              Continue;

            try
              repeat
                if IsDotDir(sr) then
                  Continue;

                if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
                  Continue;

                fullName := curPath + string(sr.cFileName);

                if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
                begin
                  if SameText(curPath, root) then
                  begin
                    topName := string(sr.cFileName);
                    if IsTopExcluded(topName) then
                      Continue;
                  end;

                  // ★ 여기서 실제로 하위 대형 폴더 스캔을 차단
                  if ShouldSkipScanSubtree(curPath, string(sr.cFileName)) then
                    Continue;

                  stack.Add(IncludeTrailingPathDelimiter(fullName));
                end
                else
                begin
                  fileSize := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);
                  Inc(totalBytes, fileSize);

                  if SameText(curPath, root) then
                    Inc(PTopFolderSize(LocalList[idxRootFiles])^.Bytes, fileSize)
                  else
                  begin
                    topName := RootTopNameFromFull(root, fullName);
                    if topName <> '' then
                    begin
                      if not IsTopExcluded(topName) then
                        AddBytesToTop(topName, fileSize);
                    end;
                  end;
                end;

              until not Winapi.Windows.FindNextFileW(h, sr);
            finally
              Winapi.Windows.FindClose(h);
            end;
          end;

          UIUpdateQueued('스캔 완료', '정리 중…', '누적: ' + FormatBytes(totalBytes));

        finally
          stack.Free;
        end;

        ListToSend := LocalList;
        LocalList := nil;

        TThread.Queue(nil,
          procedure
          var
            N: PVirtualNode;
          begin
            if FShuttingDown then
              Exit;

            if FTopList <> nil then
              FreeTopList(FTopList);

            FTopList := ListToSend;
            ListToSend := nil;

            BuildRootModelFromTopList(root, FTopList);

            VSTFolders.BeginUpdate;
            try
              VSTFolders.Clear;
              VSTFolders.RootNodeCount := 0;

              if FRootEntry <> nil then
                VSTFolders.RootNodeCount := 1;
            finally
              VSTFolders.EndUpdate;
            end;

            N := VSTFolders.GetFirst;
            if N <> nil then
              VSTFolders.Expanded[N] := True;

            VSTFolders.Invalidate;

            FWarmupDone := True;
            GoToPage(pgSelect);
          end);

      except
        on E: Exception do
          UIUpdateQueued('오류', E.ClassName, E.Message);
      end;

      if LocalList <> nil then
        FreeTopList(LocalList);
    end).Start;
end;
{
procedure TfrmMain.vstFoldersChecked(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
var
  ScanNode: PVirtualNode;
  ParentNode: PVirtualNode;
  Data: PNodeData;
  TotalEstimatedSize: Int64;
  IsParentChecked: Boolean;
begin
  // ★ 테스트용: 체크할 때 이 창이 안 뜬다면 이벤트가 아예 연결 안 된 것입니다!
  // 테스트 후에는 이 줄을 지워주세요.
   ShowMessage('체크 이벤트 정상 작동 중!');
   Beep;
 {
  TotalEstimatedSize := 0;

  // 1. 트리에서 체크된 첫 번째 노드를 가져옵니다.
  ScanNode := Sender.GetFirstChecked;

  while Assigned(ScanNode) do
  begin
    // 현재 노드가 확실히 체크(V)된 상태인지 확인
    if Sender.CheckState[ScanNode] in [csCheckedNormal, csCheckedPressed] then
    begin
      // =========================================================
      // ★ 핵심 방어 로직: 내 '부모 폴더' 중 하나라도 이미 체크되어 있는지 검사합니다.
      // =========================================================
      IsParentChecked := False;
      ParentNode := ScanNode.Parent;

      while Assigned(ParentNode) and (ParentNode <> Sender.RootNode) do
      begin
        if Sender.CheckState[ParentNode] in [csCheckedNormal, csCheckedPressed] then
        begin
          IsParentChecked := True; // 부모가 이미 체크되어 있음!
          Break;
        end;
        ParentNode := ParentNode.Parent;
      end;

      // 부모가 체크되지 않은 '최상위 체크 항목'일 때만 내 용량을 더합니다.
      // (부모가 체크되었다면 부모 용량에 이미 내 용량이 포함되어 있으므로 건너뜀)
      if not IsParentChecked then
      begin
        Data := Sender.GetNodeData(ScanNode);
        if Assigned(Data) and Assigned(Data.Entry) then
          TotalEstimatedSize := TotalEstimatedSize + Data.Entry.SizeBytes;
      end;
    end;

    // 트리 구조에 상관없이, 끊기지 않고 무조건 다음 체크된 노드를 찾아갑니다.
    ScanNode := Sender.GetNextChecked(ScanNode);
  end;

  // 계산된 총 용량을 화면 라벨에 업데이트합니다.
  lblNeedSize.Caption := '백업에 필요한 공간: ' + FormatBytes(TotalEstimatedSize);

  }
//end;
procedure TfrmMain.CalculateTotalBackupSize;
var
  ScanNode, ParentNode: PVirtualNode;
  Data: PNodeData;
  TotalEstimatedSize: Int64;
  IsParentChecked: Boolean;
begin
  TotalEstimatedSize := 0;
  ScanNode := vstFolders.GetFirstChecked;

  while Assigned(ScanNode) do
  begin
    if vstFolders.CheckState[ScanNode] in [csCheckedNormal, csCheckedPressed] then
    begin
      IsParentChecked := False;
      ParentNode := ScanNode.Parent;

      while Assigned(ParentNode) and (ParentNode <> vstFolders.RootNode) do
      begin
        if vstFolders.CheckState[ParentNode] in [csCheckedNormal, csCheckedPressed] then
        begin
          IsParentChecked := True;
          Break;
        end;
        ParentNode := ParentNode.Parent;
      end;

      if not IsParentChecked then
      begin
        Data := vstFolders.GetNodeData(ScanNode);
        if Assigned(Data) and Assigned(Data.Entry) then
          TotalEstimatedSize := TotalEstimatedSize + Data.Entry.SizeBytes;
      end;
    end;
    ScanNode := vstFolders.GetNextChecked(ScanNode);
  end;

  lblNeededSize.Caption := FormatBytes(TotalEstimatedSize);
end;


procedure TfrmMain.vstFoldersChecked(Sender: TBaseVirtualTree;
  Node: PVirtualNode);
begin
   ShowMessage('체크 이벤트 정상 작동 중!');
   Beep;
end;

procedure TfrmMain.vstFoldersChecking(Sender: TBaseVirtualTree;
  Node: PVirtualNode; var NewState: TCheckState; var Allowed: Boolean);
begin
  // 1. 체크 상태 변경을 무조건 허용합니다.
  Allowed := True;

  // 2. 델파이 예약 실행 비법!
  // VST가 내부적으로 체크 변경을 완전히 끝마친 '바로 다음 순간'에 계산 함수를 안전하게 실행합니다.
  TThread.Queue(nil,
    procedure
    begin
      CalculateTotalBackupSize;
    end
  );
end;

procedure TfrmMain.vstFoldersGetImageIndex(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex;
  var Ghosted: Boolean; var ImageIndex: TImageIndex);
var
  Data: PNodeData;
begin
  ImageIndex := -1;
  Ghosted := False;

  if (Sender = nil) or (Node = nil) then Exit;
  if Column <> 0 then Exit;
  if not (Kind in [ikNormal, ikSelected]) then Exit;

  Data := Sender.GetNodeData(Node);
  if (Data = nil) or (Data^.Entry = nil) then Exit;

  ImageIndex := Data^.Entry^.IconIndex;
end;

procedure TfrmMain.vstFoldersGetText(Sender: TBaseVirtualTree;
  Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType;
  var CellText: string);
var
  Data: PNodeData;
  E: PEntry;
begin
  CellText := '';

  Data := Sender.GetNodeData(Node);
  if (Data = nil) or (Data^.Entry = nil) then
    Exit;

  E := Data^.Entry;

  case Column of
    0: CellText := E^.DisplayName;
    1:
      case E^.SizeState of
        ssDone:     CellText := FormatBytes(E^.SizeBytes);
        ssQueued:   CellText := '대기';
        ssScanning: CellText := '계산중...';
        ssDenied:   CellText := '권한없음';
        ssError:    CellText := '오류';
      else
        CellText := '';
      end;
  end;
end;

procedure TfrmMain.vstFoldersInitChildren(Sender: TBaseVirtualTree;
  Node: PVirtualNode; var ChildCount: Cardinal);
var
  Data: PNodeData;
begin
  ChildCount := 0;

  // 루트(C:)의 자식 수
  if Node = nil then
  begin
    if FRootEntry <> nil then
      ChildCount := 1;   // 화면의 루트 노드 개수
    Exit;
  end;

  Data := Sender.GetNodeData(Node);
  if (Data = nil) or (Data^.Entry = nil) then
    Exit;

  EnsureChildrenLoaded(Data^.Entry);
  ChildCount := Data^.Entry^.Children.Count;
end;

procedure TfrmMain.vstFoldersInitNode(Sender: TBaseVirtualTree;
  ParentNode, Node: PVirtualNode; var InitialStates: TVirtualNodeInitStates);
var
  Data, ParentData: PNodeData;
  E: PEntry;
  V: TVirtualStringTree;
begin
  if (Sender = nil) or (Node = nil) then
    Exit;

  V := Sender as TVirtualStringTree;

  Data := V.GetNodeData(Node);
  if Data = nil then
    Exit;

  FillChar(Data^, SizeOf(TNodeData), 0);

  if ParentNode = nil then
    E := FRootEntry
  else
  begin
    ParentData := V.GetNodeData(ParentNode);
    if (ParentData = nil) or (ParentData^.Entry = nil) then
      Exit;

    if Node.Index >= Cardinal(ParentData^.Entry^.Children.Count) then
      Exit;

    E := PEntry(ParentData^.Entry^.Children[Node.Index]);
  end;

  Data^.Entry := E;
  if E = nil then
    Exit;

  if E^.IsFolder and E^.HasChildren then
    Include(InitialStates, ivsHasChildren);

  if E^.IsFolder then
    Node.CheckType := ctTriStateCheckBox
  else
    Node.CheckType := ctCheckBox;


// =========================================================
  // ★ 여기에 '부모의 체크 상태 물려주기' 코드를 삽입합니다 ★
  // 노드의 CheckType 세팅이 모두 끝난 직후에 상태를 입혀줍니다.
  // =========================================================
  if ParentNode <> nil then
  begin
    // 부모 노드가 '완전 체크' 상태라면 자식도 '완전 체크'로 초기화
    if Sender.CheckState[ParentNode] in [csCheckedNormal, csCheckedPressed] then
      Sender.CheckState[Node] := csCheckedNormal

    // 부모 노드가 '완전 해제' 상태라면 자식도 '완전 해제'로 초기화
    else if Sender.CheckState[ParentNode] in [csUncheckedNormal, csUncheckedPressed] then
      Sender.CheckState[Node] := csUncheckedNormal;

    // (부모가 부분 체크(Mixed) 상태일 때는, 원래 자식들의 상태를 보존해야 하므로 건드리지 않습니다.)
  end;
end;


procedure TfrmMain.ApplyCheckToEntryAndLoadedChildren(AEntry: PEntry; AState: TCheckState);
var
  Child: PEntry;
begin
  if AEntry = nil then
    Exit;

  AEntry^.CheckedState := AState;
  AEntry^.PendingChildState := AState;

  for var i := 0 to AEntry^.Children.Count - 1 do
  begin
    Child := PEntry(AEntry^.Children[i]);
    ApplyCheckToEntryAndLoadedChildren(Child, AState);
  end;
end;

function TfrmMain.RecalcEntryFromChildren(AEntry: PEntry): TCheckState;
var
  i: Integer;
  Child: PEntry;
  HasChecked, HasUnchecked, HasMixed: Boolean;
begin
  if (AEntry = nil) or (AEntry^.Children.Count = 0) then
    Exit(AEntry^.CheckedState);

  HasChecked := False;
  HasUnchecked := False;
  HasMixed := False;

  for i := 0 to AEntry^.Children.Count - 1 do
  begin
    Child := PEntry(AEntry^.Children[i]);

    case Child^.CheckedState of
      csCheckedNormal:
        HasChecked := True;
      csUncheckedNormal:
        HasUnchecked := True;
    else
      HasMixed := True;
    end;

    if HasMixed or (HasChecked and HasUnchecked) then
      Exit(csMixedNormal);
  end;

  if HasChecked and not HasUnchecked then
    Result := csCheckedNormal
  else if HasUnchecked and not HasChecked then
    Result := csUncheckedNormal
  else
    Result := csUncheckedNormal;
end;

procedure TfrmMain.UpdateAncestorChecks(AEntry: PEntry);
begin
  if AEntry = nil then
    Exit;

  AEntry := AEntry^.Parent;
  while AEntry <> nil do
  begin
    AEntry^.CheckedState := RecalcEntryFromChildren(AEntry);
    AEntry := AEntry^.Parent;
  end;
end;


procedure TfrmMain.vstFoldersMeasureItem(Sender: TBaseVirtualTree;
  TargetCanvas: TCanvas; Node: PVirtualNode; var NodeHeight: TDimension);
begin
// Do not assign a value directly to the internal field, use the property
vstFolders.NodeHeight[Node] := 100;

// Invalidate the node to force a re-measurement/repaint
vstFolders.InvalidateNode(Node);
end;

procedure TfrmMain.vstFoldersPaintText(Sender: TBaseVirtualTree;
  const TargetCanvas: TCanvas; Node: PVirtualNode; Column: TColumnIndex;
  TextType: TVSTTextType);
var
  Data: PNodeData;
  FileSize: Int64;
  MB, GB: Int64;
begin
  // ★ 용량이 표시되는 컬럼 인덱스를 지정하세요. (여기서는 1번 컬럼이라고 가정)
  if Column = 1 then
  begin
    Data := Sender.GetNodeData(Node);
    if Assigned(Data) and Assigned(Data.Entry) then
    begin
      // 폴더나 파일의 용량
      FileSize := Data.Entry.SizeBytes;

      MB := 1024 * 1024;
      GB := MB * 1024;

      // =========================================================
      // 4단계 컬러 그라데이션 (원하시는 색상으로 자유롭게 변경 가능합니다)
      // =========================================================
      if FileSize >= (10 * GB) then
        TargetCanvas.Font.Color := clWebDarkOrange          // 1단계 (10GB 이상) : 빨간색 (매우 큼)
      else if FileSize >= (1 * GB) then
        TargetCanvas.Font.Color := RGB(33, 162, 208)  // 2단계 (1GB ~ 10GB) : 주황색 (큼)
      else if FileSize >= (100 * MB) then
        TargetCanvas.Font.Color := clMenuHighlight //$0000A42F         // 3단계 (100MB ~ 1GB) : 파란색 (중간)
      else
        TargetCanvas.Font.Color := clGray;  // 4단계 (100MB 미만) : 기본 글자색
    end;
  end;
end;

procedure SetupVSTStyle(VST: TVirtualStringTree);
begin
  VST.TreeOptions.PaintOptions := VST.TreeOptions.PaintOptions +
    [toShowHorzGridLines, toShowVertGridLines, toThemeAware, toHotTrack];

  VST.TreeOptions.SelectionOptions := VST.TreeOptions.SelectionOptions +
    [toFullRowSelect];

  VST.DefaultNodeHeight := 22;   // 20~24 사이 취향
  VST.Header.Height := 24;

  VST.Font.Name := 'Segoe UI';
  VST.Font.Size := 10;
end;

procedure TfrmMain.ClearTopList;
var
  i: Integer;
begin
  if FTopList = nil then Exit;
  for i := 0 to FTopList.Count - 1 do
    Dispose(PTopFolderSize(FTopList[i]));
  FTopList.Clear;
end;



procedure TfrmMain.BuildDefaultAppDataWhitelistFromSwitches(const Ini: TMemIniFile; White: TStrings);
  procedure AddRel(const Rel: string);
  var s: string;
  begin
    s := LowerCase(Trim(Rel));
    if s = '' then Exit;
    if White.IndexOf(s) < 0 then White.Add(s);
  end;
begin
  // "겉은 스위치" - 켜진 것만 기본 경로를 추가
  if Ini.ReadBool('Scan', 'AppDataChrome', True) then
    AddRel('Local\Google\Chrome\User Data');

  if Ini.ReadBool('Scan', 'AppDataEdge', True) then
    AddRel('Local\Microsoft\Edge\User Data');

  if Ini.ReadBool('Scan', 'AppDataOutlook', True) then
    AddRel('Roaming\Microsoft\Outlook');

  if Ini.ReadBool('Scan', 'AppDataFirefox', False) then
    AddRel('Roaming\Mozilla\Firefox\Profiles');

  if Ini.ReadBool('Scan', 'AppDataThunderbird', False) then
    AddRel('Roaming\Thunderbird\Profiles');

  if Ini.ReadBool('Scan', 'AppDataOneDrive', False) then
    AddRel('Local\Microsoft\OneDrive');

  if Ini.ReadBool('Scan', 'AppDataTeams', False) then
    AddRel('Roaming\Microsoft\Teams');

  if Ini.ReadBool('Scan', 'AppDataSlack', False) then
    AddRel('Roaming\Slack');

  if Ini.ReadBool('Scan', 'AppDataZoom', False) then
    AddRel('Roaming\Zoom');
end;

procedure TfrmMain.AddWhitelistEntriesFromIni(const Ini: TMemIniFile; White: TStrings);
var
  s, part: string;
  parts: TArray<string>;
  i: Integer;
begin
  s := Ini.ReadString('Scan', 'AppDataWhitelist', '');
  if s = '' then Exit;

  parts := s.Split([';']);
  for i := 0 to High(parts) do
  begin
    part := LowerCase(Trim(parts[i]));
    if part <> '' then
      if White.IndexOf(part) < 0 then
        White.Add(part);
  end;
end;

procedure TfrmMain.AppPagerItems0Click(Sender: TObject);
begin
  GoToPage(pgSelect);
end;

procedure TfrmMain.AppPagerItems1Click(Sender: TObject);
begin
  GoToPage(pgLog);
end;

procedure TfrmMain.AppPagerItems4Click(Sender: TObject);
begin
  Application.Terminate;
end;

function MakeBackupFolderName: string;
var
  T: TDateTime;
const
  Days: array[1..7] of string =
    ('일','월','화','수','목','금','토');
begin
  T := Now;

  Result :=
    'HBD[' +
    FormatDateTime('yyyy-mm-dd', T) +
    '(' + Days[DayOfWeek(T)] + ')' +
    FormatDateTime('hh-nn', T) +
    ']';
end;

procedure TfrmMain.btnBackupStartClick(Sender: TObject);
var
  SourceList, TargetList: TStringList;
  Node: PVirtualNode;
  Data: PNodeData;
  BaseBackupPath, SourcePath, LogicalPath, TargetPath: string;
  TotalSize: UInt64;
begin
  if tmrProgress.Enabled then Exit; // 중복 실행 방지

  // 1. 금고 및 UI 초기화
  FVault.Reset;
  FLastLogIndex := 0;
  lvLog.Items.Clear;
  FVault.AddLog('[안내] 백업을 시작합니다. 시간: ' + DateTimeToStr(Now));

  BaseBackupPath := IncludeTrailingPathDelimiter(lblFinalTargetPath.Caption);
  FCurrentBackupDest := BaseBackupPath;

  SourceList := TStringList.Create;
  TargetList := TStringList.Create;
  TotalSize := 0;
  try
    // 2. VST에서 대상 수집
    Node := vstFolders.GetFirstChecked;
    while Assigned(Node) do
    begin
      Data := vstFolders.GetNodeData(Node);
      if Assigned(Data) and Assigned(Data.Entry) then
      begin
        if vstFolders.CheckState[Node] in [csCheckedNormal, csCheckedPressed] then
        begin
          TotalSize := TotalSize + Data.Entry.SizeBytes;
          SourcePath := Data.Entry.FullPath;
          LogicalPath := ConvertToLogicalPath(SourcePath);
          LogicalPath := StringReplace(LogicalPath, '<', '', [rfReplaceAll]);
          LogicalPath := StringReplace(LogicalPath, '>', '', [rfReplaceAll]);
          TargetPath := BaseBackupPath + LogicalPath;

          SourceList.Add(SourcePath);
          TargetList.Add(TargetPath);

          if Data.Entry.IsFolder then Node := vstFolders.GetNextSibling(Node)
          else Node := vstFolders.GetNextChecked(Node);
          Continue;
        end;
      end;
      Node := vstFolders.GetNextChecked(Node);
    end;

    if SourceList.Count = 0 then begin ShowMessage('항목을 선택하세요.'); Exit; end;

    // 3. 통계 설정 및 스레드 시작
    FVault.TotalJobBytes := TotalSize;
    FStartTick := GetTickCount64;
    GoToPage(pgExecute);

    // FVault 객체를 통째로 넘깁니다.
    FBackupThread := TBackupThread.Create(SourceList, TargetList, FVault);
    FBackupThread.Start;
    tmrProgress.Enabled := True;
  finally
    SourceList.Free;
    TargetList.Free;
  end;
end;

procedure TfrmMain.btnBackupStart_1Click(Sender: TObject);
var
  SourceList, TargetList: TStringList;
  Node: PVirtualNode;
  Data: PNodeData;
  BaseBackupPath, SourcePath, LogicalPath, TargetPath: string;
  TotalSize: UInt64;
begin
  if tmrProgress.Enabled then Exit; // 중복 실행 방지

  // 1. 금고 및 UI 초기화
  FVault.Reset;
  FLastLogIndex := 0;
  lvLog.Items.Clear;
  FVault.AddLog('[안내] 백업을 시작합니다. 시간: ' + DateTimeToStr(Now));

  BaseBackupPath := IncludeTrailingPathDelimiter(lblFinalTargetPath.Caption);
  FCurrentBackupDest := BaseBackupPath;

  SourceList := TStringList.Create;
  TargetList := TStringList.Create;
  TotalSize := 0;
  try
    // 2. VST에서 대상 수집
    Node := vstFolders.GetFirstChecked;
    while Assigned(Node) do
    begin
      Data := vstFolders.GetNodeData(Node);
      if Assigned(Data) and Assigned(Data.Entry) then
      begin
        if vstFolders.CheckState[Node] in [csCheckedNormal, csCheckedPressed] then
        begin
          TotalSize := TotalSize + Data.Entry.SizeBytes;
          SourcePath := Data.Entry.FullPath;
          LogicalPath := ConvertToLogicalPath(SourcePath);
          LogicalPath := StringReplace(LogicalPath, '<', '', [rfReplaceAll]);
          LogicalPath := StringReplace(LogicalPath, '>', '', [rfReplaceAll]);
          TargetPath := BaseBackupPath + LogicalPath;

          SourceList.Add(SourcePath);
          TargetList.Add(TargetPath);

          if Data.Entry.IsFolder then Node := vstFolders.GetNextSibling(Node)
          else Node := vstFolders.GetNextChecked(Node);
          Continue;
        end;
      end;
      Node := vstFolders.GetNextChecked(Node);
    end;

    if SourceList.Count = 0 then begin ShowMessage('항목을 선택하세요.'); Exit; end;

    // 3. 통계 설정 및 스레드 시작
    FVault.TotalJobBytes := TotalSize;
    FStartTick := GetTickCount64;
    GoToPage(pgExecute);

    // FVault 객체를 통째로 넘깁니다.
    FBackupThread := TBackupThread.Create(SourceList, TargetList, FVault);
    FBackupThread.Start;
    tmrProgress.Enabled := True;
  finally
    SourceList.Free;
    TargetList.Free;
  end;
end;


{
procedure TfrmMain.btnBackupStartClick(Sender: TObject);
var
  SourceList, TargetList: TStringList;
  Node: PVirtualNode;
  Data: PNodeData;
  BaseBackupPath, SourcePath, LogicalPath, TargetPath: string;
  TotalSize: UInt64;
begin
  FillChar(FSharedProgress, SizeOf(FSharedProgress), 0);
  FSharedProgress.IsCancelRequested := False;
  TotalSize := 0;

  BaseBackupPath := IncludeTrailingPathDelimiter(lblFinalTargetPath.Caption);
  FCurrentBackupDest := BaseBackupPath; // 로그 저장을 위해 폼 변수에 보관

  // ★ 기존 로그 관련 초기화 복구
  if Assigned(FLogList) then FreeAndNil(FLogList);
  FLogList := TStringList.Create;
  FLogList.Add('백업 시작 시간: ' + DateTimeToStr(Now));
  FLogList.Add('--------------------------------------------------');

  SourceList := TStringList.Create;
  TargetList := TStringList.Create;
  try
    Node := vstFolders.GetFirstChecked;
    while Assigned(Node) do
    begin
      Data := vstFolders.GetNodeData(Node);
      if Assigned(Data) and Assigned(Data.Entry) then
      begin
        if vstFolders.CheckState[Node] in [csCheckedNormal, csCheckedPressed] then
        begin
          TotalSize := TotalSize + Data.Entry.SizeBytes;
          SourcePath := Data.Entry.FullPath;

          LogicalPath := ConvertToLogicalPath(SourcePath);
          LogicalPath := StringReplace(LogicalPath, '<', '', [rfReplaceAll]);
          LogicalPath := StringReplace(LogicalPath, '>', '', [rfReplaceAll]);
          TargetPath := BaseBackupPath + LogicalPath;

          SourceList.Add(SourcePath);
          TargetList.Add(TargetPath);

          if Data.Entry.IsFolder then Node := vstFolders.GetNextSibling(Node)
          else Node := vstFolders.GetNextChecked(Node);
          Continue;
        end;
      end;
      Node := vstFolders.GetNextChecked(Node);
    end;

    if SourceList.Count = 0 then
    begin
      ShowMessage('백업할 항목을 선택해주세요.');
      Exit;
    end;

    FSharedProgress.TotalJobBytes := TotalSize;
    FSharedProgress.TotalCopiedBytes := 0;
    FStartTick := GetTickCount64;
    // ★ 추가: 로그 관련 초기화
    FLastLogIndex := 0;  // 인덱스 초기화
    // =======================================================
    GoToPage(pgResult);

    // ★ 스레드 생성 시 FLogList도 함께 넘겨줍니다
    FBackupThread := TBackupThread.Create(SourceList, TargetList, @FSharedProgress, FLogList, FSyncLock);
    FBackupThread.Start;

    tmrProgress.Enabled := True;
  finally
    SourceList.Free;
    TargetList.Free;
  end;
 }



{var
  Node: PVirtualNode;
  Data: PNodeData;
  BackupList: TStringList;
  i: Integer;
  SourcePath, LogicalPath, TargetPath: string;
  BaseBackupPath: string;
  TotalSize: Int64;
  EndTick: UInt64;
  ElapsedSec, TotalMin, TotalSec: Integer;
  AvgSpeed: Double;
begin
  TotalSize := 0;
  lblFinalStatus.Caption := '';
  BackupList := TStringList.Create;
  FLogList := TStringList.Create; // 로그 장바구니 생성

  // ★ 1. 대상 폴더 네이밍 적용 (예: E:\HBD[2026-03-01 23:47 [일]])
  // 사용자 선택 드라이브(예: 'E:\') + 자동 네이밍 폴더 결합
  BaseBackupPath := lblFinalTargetPath.Caption + '\';

  try
    // [트리 스캔 및 장바구니 담기 - 기존과 동일]
    Node := vstFolders.GetFirstChecked;
    while Assigned(Node) do
    begin
      Data := vstFolders.GetNodeData(Node);
      if Assigned(Data) and Assigned(Data.Entry) then
      begin
        if vstFolders.CheckState[Node] in [csCheckedNormal, csCheckedPressed] then
        begin
          TotalSize := TotalSize + Data.Entry.SizeBytes;
          BackupList.Add(Data.Entry.FullPath);
          if Data.Entry.IsFolder then Node := vstFolders.GetNextSibling(Node)
          else Node := vstFolders.GetNextChecked(Node);
          Continue;
        end;
      end;
      Node := vstFolders.GetNextChecked(Node);
    end;

    if BackupList.Count = 0 then Exit;

    // [통계 변수 초기화]
    FTotalBackupSize := TotalSize;
    FPreviousCopiedSize := 0;
    FSuccessCount := 0;
    FFailCount := 0;
    FSkipCount := 0;
    FStartTick := GetTickCount64;
    FLastUITick := FStartTick;
    FCancelBackup := False;

    FLogList.Add('백업 시작 시간: ' + DateTimeToStr(Now));
    FLogList.Add('--------------------------------------------------');
   GotoPage(pgResult);
    // [복사 실행]
    for i := 0 to BackupList.Count - 1 do
    begin
      if FCancelBackup then Break;
      SourcePath := BackupList[i];
      LogicalPath := ConvertToLogicalPath(SourcePath);
      LogicalPath := StringReplace(LogicalPath, '<', '', [rfReplaceAll]);
      LogicalPath := StringReplace(LogicalPath, '>', '', [rfReplaceAll]);
      TargetPath := BaseBackupPath + LogicalPath;

      DoBackupRecursive(SourcePath, TargetPath);
    end;

    // =========================================================
    // ★ [스크린샷 7번] 최종 요약 리포트 생성 ★
    // =========================================================
    EndTick := GetTickCount64;
    ElapsedSec := (EndTick - FStartTick) div 1000;
    if ElapsedSec = 0 then ElapsedSec := 1; // 0으로 나누기 방지

    TotalMin := ElapsedSec div 60;
    TotalSec := ElapsedSec mod 60;
    AvgSpeed := FPreviousCopiedSize / 1024 / 1024 / ElapsedSec; // MB/s 계산

    pnlBackupResult.Visible := True;

    // 1. 복사된 파일 수 (예: 6,077 개)
    lblResultFileCount.Caption := FormatFloat('복사된 파일: #,##0', FSuccessCount) + ' 개';

    // 2. 복사 실패 파일 수 (예: 0 개)
    lblResultFailCount.Caption := FormatFloat('실패한 파일: #,##0', FFailCount) + ' 개';

    // 3. 복사된 총 크기 (예: 2.70 GB)
    lblResultTotalSize.Caption := FormatBytes(FPreviousCopiedSize);

    // 4. 걸린 시간 (예: 4분 23초)
    lblResultTime.Caption := Format('컬린 시간: %d분 %d초', [TotalMin, TotalSec]);

    // 5. 평균 복사 속도 (예: 10.51 MB/초)
    lblResultAvgSpeed.Caption := Format('평균 속도: %.2f MB/초', [AvgSpeed]);

    // 최종 완료 메시지
    if FCancelBackup then
    begin
      // 취소되었을 때의 라벨 처리 (예: 빨간색 글씨)
      lblFinalStatus.Caption := '백업이 취소되었습니다.';
      lblFinalStatus.Font.Color := clRed;
    end
    else
    begin
      // 정상 완료 처리 (예: 파란색 글씨)
      lblFinalStatus.Caption := '백업이 정상적으로 완료되었습니다.';
      lblFinalStatus.Font.Color := clBlue;
    end;

    FLogList.Add('');
    FLogList.Add('백업 결과');
    FLogList.Add('');
    FLogList.Add('- 복사된 파일: ' + FormatFloat('#,##0', FSuccessCount));
    FLogList.Add('- 복사 실패: ' + FormatFloat('#,##0', FFailCount));
    FLogList.Add('- 건너 뛴 파일: ' + FormatFloat('#,##0', FSkipCount));
    FLogList.Add('- 복사된 크기: ' + FormatBytes(FPreviousCopiedSize));
    FLogList.Add(Format('- 걸린 시간: %d:%.2d', [TotalMin, TotalSec]));
    FLogList.Add(Format('- 평균 복사 속도: %.2fMB/초', [AvgSpeed]));

    if FCancelBackup then
      FLogList.Add('백업이 사용자에 의해 취소되었습니다.')
    else
    begin
      FLogList.Add('백업이 정상적으로 완료되었습니다.');
      pbTotal.Value := 100;
      lblPercent.Caption := '100% 완료';
      Application.ProcessMessages;
    end;

     // 로그 기록
     MemoLog.Lines.Assign(FLogList);
     MemoLog.Perform(EM_LINESCROLL, 0, MemoLog.Lines.Count);     // 맨 아래로 스크롤
     // 로그 파일로 저장.
     FLogList.SaveToFile(BaseBackupPath + 'BackupLog.txt', TEncoding.UTF8);

     if rbPowerOff.Checked then
      begin
        ShowMessage('백업이 완료되어 3초 후 시스템을 종료합니다.');
        Sleep(3000); // 사용자가 메시지를 볼 수 있게 3초 대기
        TDirUtils.ExecuteSystemPowerAction(0); // 시스템 종료 함수 호출
      end
      else if rbReboot.Checked then
      begin
        ShowMessage('백업이 완료되어 3초 후 시스템을 다시 시작합니다.');
        Sleep(3000);
        TDirUtils.ExecuteSystemPowerAction(1); // 시스템 재시작 함수 호출
      end;
//    여기서 로그를 보여주기 전에 지연해야 함.
//     GotoPage(pgLogs);

  finally
    lblRemainTime.Caption := '';
    FLogList.Free;
    BackupList.Free;
  end;


end;

}

procedure TfrmMain.btnCancelBackupClick(Sender: TObject);
begin
  // 금고(FVault)가 생성되어 백업이 진행 중일 때만 작동
  if Assigned(FVault) and tmrProgress.Enabled then
  begin
    FVault.IsCancelRequested := True; // 스레드와 콜백함수에 즉시 취소 신호 전달
    lblRemainTime.Caption := '취소하는 중입니다... 안전하게 멈춥니다.';
  end;
end;



procedure TfrmMain.LoadScanIni;
var
  ini: TMemIniFile;
  fn, s: string;
  parts: TArray<string>;
  i, mode: Integer;

  function TryCreateDefaultIni(const FileName: string): Boolean;
  var
    t: TMemIniFile;
  begin
    Result := False;
    try
      t := TMemIniFile.Create(FileName, TEncoding.UTF8);
      try
        t.WriteString('Scan', 'Exclude',
          'Windows;Program Files;Program Files (x86);ProgramData;$Recycle.Bin;System Volume Information;Recovery;PerfLogs');
        t.WriteString('Scan', 'Include', 'Users');

        t.WriteInteger('Scan', 'AppDataMode', 2);
        t.WriteBool('Scan', 'AppDataChrome', True);
        t.WriteBool('Scan', 'AppDataEdge', True);
        t.WriteBool('Scan', 'AppDataOutlook', True);

        t.WriteString('Scan', 'AppDataWhitelist',
          'Local\Google\Chrome\User Data;Local\Microsoft\Edge\User Data;Roaming\Microsoft\Outlook');

        t.UpdateFile;
        Result := True;
      finally
        t.Free;
      end;
    except
      Result := False;
    end;
  end;

begin
  FExcludeTop.Clear;
  FIncludeTop.Clear;
  FAppDataWhite.Clear;

  // 기본 제외(루트 1단)
  FExcludeTop.Add('windows');
  FExcludeTop.Add('program files');
  FExcludeTop.Add('program files (x86)');
  FExcludeTop.Add('programdata');
  FExcludeTop.Add('$recycle.bin');
  FExcludeTop.Add('system volume information');
  FExcludeTop.Add('recovery');
  FExcludeTop.Add('perflogs');

  // exe와 같은 이름 .ini
  fn := ChangeFileExt(ParamStr(0), '.ini');

  // 없으면 생성 시도 (실패해도 계속 진행: 기본값 유지)
  if not FileExists(fn) then
  begin
    if not TryCreateDefaultIni(fn) then
    begin
      // WinPE read-only 등: 조용히 힌트만
      TThread.Queue(nil,
        procedure
        begin
          // 3번째 줄만 살짝 덮어쓰기(원하시면 다른 방식도 가능)
          scLabelL3.Caption := 'INI 생성 실패(읽기전용?) → 기본값으로 진행';
        end);
      // 그래도 기본 AppData 정책은 추천값으로
      FAppDataMode := admWhitelistOnly;
      Exit;
    end;
  end;

  // 여기부터는 "있으면 로드"
  ini := TMemIniFile.Create(fn, TEncoding.UTF8);
  try
    // Exclude/Include
    s := ini.ReadString('Scan', 'Exclude', '');
    if s <> '' then
    begin
      parts := s.Split([';']);
      for i := 0 to High(parts) do
      begin
        s := LowerCase(Trim(parts[i]));
        if s <> '' then FExcludeTop.Add(s);
      end;
    end;

    s := ini.ReadString('Scan', 'Include', '');
    if s <> '' then
    begin
      parts := s.Split([';']);
      for i := 0 to High(parts) do
      begin
        s := LowerCase(Trim(parts[i]));
        if s <> '' then FIncludeTop.Add(s);
      end;
    end;

    // AppDataMode
    mode := ini.ReadInteger('Scan', 'AppDataMode', 2);
    case mode of
      0: FAppDataMode := admAll;
      1: FAppDataMode := admExcludeAll;
    else
      FAppDataMode := admWhitelistOnly;
    end;

    // Whitelist 구성
    if FAppDataMode = admWhitelistOnly then
    begin
      BuildDefaultAppDataWhitelistFromSwitches(ini, FAppDataWhite);
      AddWhitelistEntriesFromIni(ini, FAppDataWhite);
    end;

  finally
    ini.Free;
  end;
end;

procedure TfrmMain.EnqueueWhitelistedAppDataSubDirs(const AppDataRoot: string; Stack: TStrings; var DirsCount: UInt64);
var
  i: Integer;
  rel, full: string;
begin
  // AppDataRoot는 끝에 \ 포함 (예: C:\Users\JY\AppData\)
  for i := 0 to FAppDataWhite.Count - 1 do
  begin
    rel := FAppDataWhite[i]; // already lower-case
    // 실제 경로는 원래 케이스로 존재하지만, Windows 경로는 대소문자 무시이므로 그대로 붙여도 OK
    full := AddSlash(AppDataRoot) + rel;
    // 중간에 \가 들어있는 rel은 이미 포함
    full := StringReplace(full, '/', '\', [rfReplaceAll]);
    if DirExistsWin(full) then
    begin
      Stack.Add(AddSlash(full));
      Inc(DirsCount);
    end;
  end;
end;

procedure TfrmMain.DriveScanAllWithProgress(const DriveRoot: string);
var
  root: string;
  sr: TWin32FindData;
  h: THandle;

  stack: TStringList; // 스택(pop/push)
  topNames: TStringList;

  curPath, mask, fullName: string;
  topLower, topDisp: string;

  filesCount, dirsCount: UInt64;
  totalBytes, fileSize: UInt64;

  lastTick: Cardinal;

  function GetTopLowerFromFull(const FullPath: string): string;
  var
    rel: string;
    p: Integer;
  begin
    rel := Copy(FullPath, Length(root) + 1, MaxInt);
    p := Pos('\', rel);
    if p = 0 then
      Result := LowerCase(rel)
    else
      Result := LowerCase(Copy(rel, 1, p - 1));
  end;

  procedure AddOrFindTop(var List: TList; const AName, APath: string; out Idx: Integer);
  var
    i: Integer;
    p: PTopFolderSize;
  begin
    for i := 0 to List.Count-1 do
    begin
      p := PTopFolderSize(List[i]);
      if SameText(p^.FullPath, APath) then
      begin
        Idx := i; Exit;
      end;
    end;

  New(p);
  p^.NameDisplay := AName;
  p^.FullPath := APath;
  p^.Bytes := 0;
  p^.IsRootFiles := False;
  Idx := List.Add(p);
end;

procedure EnsureRootFiles(var List: TList; out Idx: Integer);
var p: PTopFolderSize;
begin
  // Key를 '<ROOTFILES>'로 고정
  AddOrFindTop(List, '<Root Files>', '<ROOTFILES>', Idx);
  p := PTopFolderSize(List[Idx]);
  p^.IsRootFiles := True;
end;

procedure ScanDriveTop1WithProgress(const DriveRoot: string; TopList: TList;
  UIUpdate: TProc<string,string,string>);
var
  stack: TStringList;
  curPath, mask, fullName, topName, topPath: string;
  sr: TWin32FindData;
  h: THandle;
  fileSize, totalBytes: UInt64;
  root: string;
  idxRootFiles, idxTop: Integer;
  tickLast: Cardinal;

  function IsDotDir: Boolean;
  begin
    Result :=
      (sr.cFileName[0] = '.') and
      ((sr.cFileName[1] = #0) or ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0)));
  end;
  {
  function RootTopNameFromFull(const RootPath, FullPath: string): string;
  var rel: string; p: Integer;
  begin
    // RootPath: "C:\"
    rel := Copy(FullPath, Length(RootPath)+1, MaxInt);
    p := Pos('\', rel);
    if p = 0 then Result := rel else Result := Copy(rel, 1, p-1);
  end;
 }
  procedure AddBytesToTopByName(const ATopName: string; const ABytes: UInt64);
  begin
    topName := ATopName;
    topPath := IncludeTrailingPathDelimiter(root + topName);

    AddOrFindTop(TopList, topName, topPath, idxTop);
    Inc(PTopFolderSize(TopList[idxTop])^.Bytes, ABytes);
  end;

begin
  root := IncludeTrailingPathDelimiter(DriveRoot);
  totalBytes := 0;
  tickLast := GetTickCount;

  EnsureRootFiles(TopList, idxRootFiles);

  stack := TStringList.Create;
  try
    // 루트부터 시작
    stack.Add(root);

    while stack.Count > 0 do
    begin
      curPath := stack[stack.Count-1];
      stack.Delete(stack.Count-1);

      // UI 너무 자주 갱신하면 느려져서 200ms마다만
      if GetTickCount - tickLast >= 200 then
      begin
        UIUpdate('스캔 중…', curPath, '누적: ' + FormatBytes(totalBytes));
        tickLast := GetTickCount;
      end;

      mask := curPath + '*';
      h := FindFirstFile(PChar(mask), sr);
      if h = INVALID_HANDLE_VALUE then
        Continue;

      try
        repeat
          if IsDotDir then Continue;

          // 정션/심볼릭은 스킵(무한루프 방지)
          if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
            Continue;

          fullName := curPath + string(sr.cFileName);

          if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
          begin
            // 루트 1단에서 SYSTEM 폴더는 기본 제외(탐색기 “보호 OS 숨김” 느낌)
            if SameText(curPath, root) then
            begin
              if (sr.dwFileAttributes and FILE_ATTRIBUTE_SYSTEM) <> 0 then
                Continue; // Config.Msi 같은 것 여기서 빠짐
            end;

            stack.Add(IncludeTrailingPathDelimiter(fullName));
          end
          else
          begin
            fileSize := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);
            Inc(totalBytes, fileSize);

            if SameText(curPath, root) then
            begin
              // C:\ 바로 아래 파일은 Root Files로 합산
              Inc(PTopFolderSize(TopList[idxRootFiles])^.Bytes, fileSize);
            end
            else
            begin
              // 어느 루트 1단 폴더 밑인지로 합산
              AddBytesToTopByName(RootTopNameFromFull(root, fullName), fileSize);
            end;
          end;

        until not FindNextFile(h, sr);
      finally
        WinApi.Windows.CloseHandle(h);
      end;
    end;

    // 마지막 갱신
    UIUpdate('스캔 완료', '정리 중…', '누적: ' + FormatBytes(totalBytes));
  finally
    stack.Free;
  end;
end;

function FindOrAddTop(const NameLower, NameDisplay: string): PTopFolderSize;
  var
    idx: Integer;
    ps: PTopFolderSize;
  begin
    idx := topNames.IndexOf(NameLower);
    if idx >= 0 then
      Exit(PTopFolderSize(FTopList[idx]));

    New(ps);
    ps^.NameDisplay := NameLower;
    ps^.NameDisplay := NameDisplay;
    ps^.Bytes := 0;

    topNames.Add(NameLower);
    FTopList.Add(ps);
    Result := ps;
  end;

  procedure AddSize(const NameLower, NameDisplay: string; Bytes: UInt64);
  var
    ps: PTopFolderSize;
  begin
    ps := FindOrAddTop(NameLower, NameDisplay);
    ps^.Bytes := ps^.Bytes + Bytes;
  end;

  procedure UIUpdateThrottled(const NowPath: string);
  var
    nowTick: Cardinal;
  begin
    nowTick := GetTickCount;
    if nowTick - lastTick >= 150 then
    begin
      lastTick := nowTick;
      TThread.Queue(nil,
        procedure
        begin
          SetWarmupLines(
            '드라이브 스캔 중…',
            NowPath,
            Format('폴더 %d / 파일 %d / 누적 %s', [dirsCount, filesCount, FormatBytes(totalBytes)])
          );
        end);
    end;
  end;

  function IsDot(const W: array of WideChar): Boolean;
  begin
    Result := False;
  end;

begin
  ClearTopList;

  root := AddSlash(DriveRoot);
  stack := TStringList.Create;
  topNames := TStringList.Create;
  try
    topNames.Sorted := False;

    filesCount := 0;
    dirsCount := 0;
    totalBytes := 0;
    lastTick := 0;

    // 루트 1단 열거 → 스택 push
    h := FindFirstFile(PChar(root + '*'), sr);
    if h = INVALID_HANDLE_VALUE then Exit;
    try
      repeat
        // . / ..
        if (sr.cFileName[0] = '.') and
           ((sr.cFileName[1] = #0) or ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
          Continue;

        // Volume label(0x8) 스킵 (탐색기엔 안 보이던 엔트리)
      if ((sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) and
         ((sr.dwFileAttributes and FILE_ATTRIBUTE_HIDDEN) <> 0) and
         ((sr.dwFileAttributes and FILE_ATTRIBUTE_SYSTEM) <> 0) then
           Continue;

        fullName := root + string(sr.cFileName);

        if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
        begin
          topDisp := string(sr.cFileName);
          topLower := LowerCase(topDisp);

          if IsTopExcluded(topLower) then
            Continue;

          // 정션/심볼릭 등 reparse 스킵(무한루프 방지)
          if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
            Continue;

          // 루트에 AppData가 있다면(드뭄) 정책 적용
          if SameText(topDisp, 'AppData') then
          begin
            case FAppDataMode of
              admAll:
                begin
                  stack.Add(AddSlash(fullName));
                  Inc(dirsCount);
                end;
              admExcludeAll:
                begin
                  // skip
                end;
              admWhitelistOnly:
                begin
                  EnqueueWhitelistedAppDataSubDirs(AddSlash(fullName), stack, dirsCount);
                end;
            end;
            Continue;
          end;

          stack.Add(AddSlash(fullName));
          Inc(dirsCount);
        end
        else
        begin
          fileSize := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);
          AddSize('<root files>', '<Root Files>', fileSize);
          Inc(filesCount);
          totalBytes := totalBytes + fileSize;
        end;

      until not FindNextFile(h, sr);
    finally
      WinApi.Windows.FindClose(h);
    end;

    // DFS 스캔
    while stack.Count > 0 do
    begin
      curPath := stack[stack.Count - 1];
      stack.Delete(stack.Count - 1);

      UIUpdateThrottled(curPath);

      mask := curPath + '*';
      h := FindFirstFile(PChar(mask), sr);
      if h = INVALID_HANDLE_VALUE then
        Continue;

      try
        repeat
          if (sr.cFileName[0] = '.') and
             ((sr.cFileName[1] = #0) or ((sr.cFileName[1] = '.') and (sr.cFileName[2] = #0))) then
            Continue;

          if (sr.dwFileAttributes and $00000008) <> 0 then
            Continue;

          if (sr.dwFileAttributes and FILE_ATTRIBUTE_REPARSE_POINT) <> 0 then
            Continue;

          fullName := curPath + string(sr.cFileName);

          if (sr.dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
          begin
            // ★ AppData 정책(핵심)
            if SameText(string(sr.cFileName), 'AppData') then
            begin
              case FAppDataMode of
                admAll:
                  begin
                    stack.Add(AddSlash(fullName));
                    Inc(dirsCount);
                  end;
                admExcludeAll:
                  begin
                    // skip
                  end;
                admWhitelistOnly:
                  begin
                    // AppData 아래에서 화이트리스트 경로만 enqueue
                    EnqueueWhitelistedAppDataSubDirs(AddSlash(fullName), stack, dirsCount);
                  end;
              end;
              Continue;
            end;

            stack.Add(AddSlash(fullName));
            Inc(dirsCount);
          end
          else
          begin
            topLower := GetTopLowerFromFull(fullName);
            fileSize := (UInt64(sr.nFileSizeHigh) shl 32) + UInt64(sr.nFileSizeLow);

            // 표시명은 topLower로도 충분하지만, 루트 1단 표시를 깔끔히 하려면 원본 맵이 필요합니다.
            // 여기서는 최소 구현: 표시도 topLower로 둡니다.
            topDisp := topLower;
            AddSize(topLower, topDisp, fileSize);

            Inc(filesCount);
            totalBytes := totalBytes + fileSize;
          end;

        until not FindNextFile(h, sr);
      finally
        WinApi.Windows.FindClose(h);
      end;
    end;

    TThread.Queue(nil,
      procedure
      begin
        SetWarmupLines('스캔 완료', root,
          Format('폴더 %d / 파일 %d / 누적 %s', [dirsCount, filesCount, FormatBytes(totalBytes)]));
      end);
  finally
    topNames.Free;
    stack.Free;
  end;
end;

{$REGION '대상 드라이브 관련 함수'}
procedure TfrmMain.edtBackupNameUserDefinedChange(Sender: TObject);
begin
  UpdateBackupPreview;
end;

procedure TfrmMain.edtTargetPathChange(Sender: TObject);
begin
  UpdateBackupPreview;
end;

procedure TfrmMain.UpdateBackupPreview;
var
  BackupName: string;
  FinalPath: string;
  DateText: string;
begin
  BackupName := MakeBackupFolderName;

  if BackupName = '' then
    BackupName := MakeBackupFolderName;


    if edtBackupNameUserDefined.Text <> '' then
      BackupName := 'HBD-' + edtBackupNameUserDefined.Text + Copy(BackupName, 4, MaxInt)
    else
    BackupName := BackupName;

  FinalPath :=
    IncludeTrailingPathDelimiter(Trim(FTargetDrive)) + BackupName;
  lblFinalTargetPath.Caption := FinalPath;
end;


function GetSystemSmallImageListHandle: HIMAGELIST;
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


procedure TfrmMain.lvLogDrawItem(Sender: TCustomListView; Item: TListItem;
  Rect: TRect; State: TOwnerDrawState);
begin
  // 첫 번째 컬럼(Caption)의 글자를 보고 붓(Font) 색상을 결정합니다.
  if Item.Caption = '실패' then
  begin
    Sender.Canvas.Font.Color := clRed;
    Sender.Canvas.Font.Style := [fsBold];
  end
  else if Item.Caption = '폴더' then
  begin
    Sender.Canvas.Font.Color := clGreen;
    Sender.Canvas.Font.Style := [];
  end
  else if Item.Caption = '성공' then
  begin
    Sender.Canvas.Font.Color := clBlack;
    Sender.Canvas.Font.Style := [];
  end
  else
  begin
    Sender.Canvas.Font.Color := clGray; // 일반 텍스트나 구분선
    Sender.Canvas.Font.Style := [];
  end;
end;

procedure TfrmMain.lvTargetDrives2SelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
var
  D: TDriveItem;
begin
  if not Selected then
    Exit;

  if (Item.Index < 0) or (Item.Index >= Length(FVisibleDrives)) then
    Exit;

  D := FVisibleDrives[Item.Index];

  // 기본 저장 폴더
 FTargetDrive := IncludeTrailingPathDelimiter(D.Drive);

  UpdateBackupPreview;
end;

procedure TfrmMain.lvTargetDrivesSelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
var
  D: TDriveItem;
begin
  if not Selected then
    Exit;

  if (Item.Index < 0) or (Item.Index >= Length(FVisibleDrives)) then
    Exit;

  D := FVisibleDrives[Item.Index];

  // 기본 저장 폴더
 FTargetDrive := IncludeTrailingPathDelimiter(D.Drive);

  UpdateBackupPreview;

end;

procedure TfrmMain.InitDriveIcons;
begin
  ListView_SetImageList(
    lvTargetDrives.Handle,
    GetSystemSmallImageListHandle,
    LVSIL_SMALL
  );
end;

procedure TfrmMain.EnterBackupSelectPage;
begin
  GoToPage(pgSelect);

  InitTargetDriveList;
  InitDriveIcons;
  LoadTargetDrives;

  edtBackupNameUserDefined.Text := 'HBD';
  lblNeededSize.Caption := '0';
  lblNeededSize.Font.Color := clWebDarkOrange;

  UpdateBackupPreview;
end;


{$REGION END}



{
procedure TfrmMain.WMMoving(var Msg: TMessage);
var
  prc: PRect;
  WorkRect: TRect;
  StickyMargin: Integer;
  fWidth, fHeight: Integer;
begin
  inherited;
  StickyMargin := 80; // 너무 크면 탈출하기 힘드니 20 정도가 적당합니다.
  WorkRect := Self.Monitor.WorkareaRect;
  prc := PRect(Msg.LParam);

  fWidth := prc^.Right - prc^.Left;
  fHeight := prc^.Bottom - prc^.Top;

  // --- [핵심] 폼 크기가 화면 크기와 똑같다면 자석 기능을 아예 끕니다 ---
  if (fWidth >= WorkRect.Width) and (fHeight >= WorkRect.Height) then
    Exit;

  // 1. 왼쪽 자석 (오른쪽 자석과 충돌 방지를 위해 조건부 작동)
  if Abs(prc^.Left - WorkRect.Left) < StickyMargin then
  begin
    prc^.Left := WorkRect.Left;
    prc^.Right := prc^.Left + fWidth;
  end
  // 2. 오른쪽 자석 (왼쪽 자석에 안 붙었을 때만 체크)
  else if Abs(prc^.Right - WorkRect.Right) < StickyMargin then
  begin
    prc^.Right := WorkRect.Right;
    prc^.Left := prc^.Right - fWidth;
  end;

  // 3. 위쪽 자석
  if Abs(prc^.Top - WorkRect.Top) < StickyMargin then
  begin
    prc^.Top := WorkRect.Top;
    prc^.Left := 0; //WorkRect.Left;
    prc^.Bottom := prc^.Top + fHeight;
  end
  // 4. 아래쪽 자석
  else if Abs(prc^.Bottom - WorkRect.Bottom) < StickyMargin then
  begin
    prc^.Bottom := WorkRect.Bottom;
    prc^.Top := prc^.Bottom - fHeight;
  end;
end;

}
procedure TfrmMain.WMStartWarmup(var Msg: TMessage);
begin
  FWarmupDone := False;
  GoWarmup;

  pbScanProcess.Style := pbstMarquee;
  pbScanProcess.MarqueeInterval := 30;

  SetWarmupLines('준비 중…', '운영체제 드라이브 스캔을 시작합니다', '잠시만요…');

  tmGuard.Enabled := True; // WarmUp 강제 유지(직행 방지)

  // 실제 스캔은 스레드에서
  TThread.CreateAnonymousThread(
    procedure
    var
      ok: Boolean;
      drive: string;
    begin
      try
        ok := FindWindowsInstallDrive(drive);
        if not ok then
        begin
          TThread.Queue(nil,
            procedure
            begin
              SetWarmupLines('드라이브 확인 실패', 'Windows 설치를 못 찾음', '수동 선택이 필요합니다');
            end);
          Exit;
        end;

        // INI 로드
        LoadScanIni;

        // 스캔
        DriveScanAllWithProgress(drive);

        // 완료 후 "짠!"
        TThread.Queue(nil,
          procedure
          begin
            FDrive := drive;
            vstFolders.BeginUpdate;
            try
              vstFolders.Clear;
              vstFolders.RootNodeCount := 1;
            finally
              vstFolders.EndUpdate;
             end;
            FWarmupDone := True;
            GoToPage(pgSelect);
          end);

      except
        on E: Exception do
        begin
          TThread.Queue(nil,
            procedure
            begin
              ShowMessage('예외: ' + E.ClassName + sLineBreak + E.Message);
            end);
        end;
      end;
    end).Start;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  ApplyTheme;
  FVault := TBackupVault.Create;
  FSyncLock := TCriticalSection.Create; // 자물쇠 생성

  vstFolders.NodeDataSize := SizeOf(TNodeData);  // ★ 반드시 제일 먼저

  InitShellImageList;
  LoadProgramIni;

  vstFolders.TreeOptions.SelectionOptions :=
    vstFolders.TreeOptions.SelectionOptions + [toFullRowSelect];

  vstFolders.TreeOptions.PaintOptions :=
    vstFolders.TreeOptions.PaintOptions + [toThemeAware];

  vstFolders.TreeOptions.PaintOptions :=
    vstFolders.TreeOptions.PaintOptions - [toHotTrack, toShowTreeLines];

  vstFolders.Header.Options :=
    vstFolders.Header.Options + [hoVisible, hoColumnResize];

  vstFolders.Header.Options :=
    vstFolders.Header.Options - [hoShowSortGlyphs];

  vstFolders.Clear;
  FTopList := TList.Create;


  // ★ 강제 이벤트 정리: Populate는 OnExpanding 한 군데만
  vstFolders.OnInitChildren := nil;
  vstFolders.OnExpanded := nil;

//  vstFolders.OnChecked := vstFoldersChecked;
  vstFolders.TreeOptions.MiscOptions :=
    vstFolders.TreeOptions.MiscOptions + [toCheckSupport];
  vstFolders.TreeOptions.AutoOptions :=
    vstFolders.TreeOptions.AutoOptions + [toAutoTristateTracking];

  vstFolders.Images := ilShell;
  FExcludeTop := TStringList.Create;
  FIncludeTop := TStringList.Create;
  FAppDataWhite := TStringList.Create;
  GoToPage(pgScan);
  FWarmupDone := False;
//  tmGuard.Enabled := False;
  FNavHistory := TStringList.Create;
  FNavIndex := -1;
  FSizeQueue := TList.Create;
  InitializeCriticalSection(FSizeLock);


  vstFolders.OnInitNode := vstFoldersInitNode;
  vstFolders.OnInitChildren := vstFoldersInitChildren;
  vstFolders.OnGetText := vstFoldersGetText;
  vstFolders.OnGetImageIndex := vstFoldersGetImageIndex;

  vstFolders.OnExpanding := nil;
  vstFolders.OnFocusChanged := nil;
  vstFolders.OnChecked := nil;

  LoadTargetDrives;
  var TargetOSDrive := TDirUtils.DetectOfflineOSDrive;
  InitBackupPolicy;
  LoadBackupPolicyFromIni;
  Caption := '타겟 OS 디스크 (' + TargetOSDrive + ')';
  pnlBackupResult.Visible := False;   // 백업 결과를 보여주는 라벨들을 숨긴다
  InitTargetDriveList;
end;

procedure TfrmMain.FormDestroy(Sender: TObject);
begin
    // ★ 가장 먼저 이벤트를 끊어준다.
  vstFolders.OnChecked := nil;
  vstFolders.OnExpanding := nil;
  vstFolders.OnGetText := nil;
  vstFolders.OnGetImageIndex := nil;

  ClearTopList;
  FTopList.Free;
  FNavHistory.Free;
  FAppDataWhite.Free;
  FIncludeTop.Free;
  FExcludeTop.Free;
  DeleteCriticalSection(FSizeLock);
  FSizeQueue.Free;
  FShuttingDown := True;
  ClearTreeModel;
  DoneBackupPolicy;
  FSyncLock.Free; // 폼이 닫힐 때 자물쇠 파괴
  FVault.Free;
end;


procedure TfrmMain.tmGuardTimer(Sender: TObject);
begin
  if not FWarmupDone then
  begin
    if AppPager.ActivePage <> pgScan then
      GoToPage(pgScan);
  end
  else
    tmGuard.Enabled := False;
end;

procedure TfrmMain.LoadTargetDrives;
var
  Drives: TArray<TDriveItem>;
  D: TDriveItem;
  Item: TListItem;
  DriveText: string;
  Count: Integer;
  ListItem: TListItem;
  SFI: TSHFileInfo;
  TempIcon: TIcon;
  NewImageIndex: Integer;
begin
  lvTargetDrives.Items.BeginUpdate;
  try
    lvTargetDrives.Items.Clear;

    Drives := TBackupDriveScanner.GetDrives(0);

    SetLength(FVisibleDrives, 0);
    Count := 0;

    for D in Drives do
    begin
      if not D.IsReady then
        Continue;

      if not (D.DriveType in [DRIVE_FIXED, DRIVE_REMOVABLE, DRIVE_RAMDISK]) then
        Continue;

      SetLength(FVisibleDrives, Count + 1);
      FVisibleDrives[Count] := D;
      Inc(Count);

      if D.VolumeLabel <> '' then
        DriveText := Format('%s (%s)', [D.VolumeLabel, D.Drive])
      else
        DriveText := D.Drive;

      Item := lvTargetDrives.Items.Add;
      Item.Caption := DriveText;
      Item.SubItems.Add(TBackupDriveScanner.DriveTypeToText(D.DriveType));
      Item.SubItems.Add(TBackupDriveScanner.FormatByteSize(D.TotalBytes));
      Item.SubItems.Add(TBackupDriveScanner.FormatByteSize(D.FreeBytes));
      Item.SubItems.Add(D.ReasonText);

      Item.ImageIndex := TBackupDriveScanner.GetDriveIconIndex(PChar(D.Drive));
      lvTargetDrives.SmallImages := ilShell;
    end;
  if lvTargetDrives.Items.Count > 1 then
  begin
    lvTargetDrives.ItemIndex := 1;
    lvTargetDrives.Selected := lvTargetDrives.Items[1];
    lvTargetDrives.Items[1].Focused := True;
    lvTargetDrivesSelectItem(lvTargetDrives, lvTargetDrives.Items[1], True);
  end;
  finally
    lvTargetDrives.Items.EndUpdate;
  end;
end;




function TfrmMain.HasCheckedAncestor(Node: PVirtualNode): Boolean;
var
  P: PVirtualNode;
begin
  Result := False;
  if Node = nil then
    Exit;

  P := Node.Parent;
  while P <> nil do
  begin
    if vstFolders.CheckState[P] = csCheckedNormal then
      Exit(True);

    P := P.Parent;
  end;
end;


function TfrmMain.ShouldSkipBackupNode(E: PEntry): Boolean;
var
  N: string;
begin
  Result := False;
  if E = nil then
    Exit(True);

  N := UpperCase(E^.DisplayName);

  // Desktop.ini 제외
  if SameText(N, 'DESKTOP.INI') then
    Exit(True);

  // NTUSER.DAT 및 관련 파일 제외
  if Pos('NTUSER.DAT', N) = 1 then
    Exit(True);
end;

function TfrmMain.CollectCheckedBackupItems(AList: TList): Integer;
var
  N: PVirtualNode;
  D: PNodeData;
  Item: PBackupItem;
  B: TBackupItem;
begin
  Result := 0;
  if AList = nil then
    Exit;

  N := vstFolders.GetFirst;
  while N <> nil do
  begin
    if vstFolders.CheckState[N] = csCheckedNormal then
    begin
      // 상위 체크 폴더가 있으면 중복 수집 금지
      if not HasCheckedAncestor(N) then
      begin
        D := vstFolders.GetNodeData(N);
        if (D <> nil) and (D^.Entry <> nil) then
        begin
          if not ShouldSkipBackupNode(D^.Entry) then
          begin
            if TDirUtils.ClassifyBackupPath('C:\', D^.Entry^.FullPath, B) then
            begin
              New(Item);
              Item^ := B;
              AList.Add(Item);
              Inc(Result);
            end;
          end;
        end;
      end;
    end;

    N := vstFolders.GetNext(N);
  end;
end;

procedure TfrmMain.FreeBackupItemList(AList: TList);
var
  i: Integer;
begin
  if AList = nil then
    Exit;

  for i := 0 to AList.Count - 1 do
    Dispose(PBackupItem(AList[i]));

  AList.Clear;
end;


function TfrmMain.IsHiddenJunkFile(const FileName: string): Boolean;
var
  N: string;
begin
  N := UpperCase(FileName);

  Result :=
    SameText(N, 'DESKTOP.INI') or
    (Pos('NTUSER.DAT', N) = 1);
end;

function TfrmMain.GetFileIdentity(const FileName: string; out ID: TFileIdentity): Boolean;
var
  H: THandle;
  Info: BY_HANDLE_FILE_INFORMATION;
begin
  Result := False;
  FillChar(ID, SizeOf(ID), 0);

  H := CreateFile(
    PChar(FileName),
    0,
    FILE_SHARE_READ or FILE_SHARE_WRITE or FILE_SHARE_DELETE,
    nil,
    OPEN_EXISTING,
    FILE_ATTRIBUTE_NORMAL,
    0
  );
  if H = INVALID_HANDLE_VALUE then
    Exit;

  try
    if not GetFileInformationByHandle(H, Info) then
      Exit;

    ID.VolumeSerial := Info.dwVolumeSerialNumber;
    ID.FileIndexHigh := Info.nFileIndexHigh;
    ID.FileIndexLow := Info.nFileIndexLow;
    ID.LinkCount := Info.nNumberOfLinks;

    Result := True;
  finally
    CloseHandle(H);
  end;
end;

function TfrmMain.MakeFileIdentityKey(const ID: TFileIdentity): string;
begin
  Result := Format('%8.8x:%8.8x:%8.8x',
    [ID.VolumeSerial, ID.FileIndexHigh, ID.FileIndexLow]);
end;



function TfrmMain.EnumerateFilesForBackup(BackupItems, FileJobs: TList): Integer;
var
  i: Integer;
  B: PBackupItem;
  SeenFiles: TDictionary<string, Byte>;
begin
  Result := 0;

  if (BackupItems = nil) or (FileJobs = nil) then
    Exit;

  SeenFiles := TDictionary<string, Byte>.Create;
  try
    for i := 0 to BackupItems.Count - 1 do
    begin
      B := PBackupItem(BackupItems[i]);
      if B = nil then
        Continue;

//      Inc(Result, EnumerateOneBackupItem(B^, FileJobs, SeenFiles));
    end;
  finally
    SeenFiles.Free;
  end;
end;




end.









procedure TfrmMain.tmrProgressTimer(Sender: TObject);
var
  TotalCurrentCopied: UInt64;
  ElapsedSec, SpeedBytes, RemainSec: UInt64;
  TempLog: TStringList;
//  I: Integer;
//  LogLine: string;
begin
  FSyncLock.Acquire;
//  try
  lblSourcePath.Caption := FSharedProgress.CurrentSource;
  lblTargetPath.Caption := FSharedProgress.CurrentTarget;
  lblCurrentFile.Caption := ExtractFileName(FSharedProgress.CurrentSource);

  // ==========================================================
  // ★ TListView 실시간 로그 업데이트
  // ==========================================================
  TempLog := TStringList.Create;
  try
    FSyncLock.Acquire;
    try
      while FLastLogIndex < FLogList.Count do
      begin
        TempLog.Add(FLogList[FLastLogIndex]);
        Inc(FLastLogIndex);
      end;
    finally
      FSyncLock.Release;
    end;

    if TempLog.Count > 0 then
    begin
      lvLog.Items.BeginUpdate; // 화면 깜빡임 방지 (ListView에서는 완벽히 작동합니다)
      try
        for var i := 0 to TempLog.Count - 1 do
        begin
          var LogLine := TempLog[i];
          var Item := lvLog.Items.Add;

          // 꼬리표를 잘라서 '상태' 컬럼과 '상세 내용' 컬럼에 나눠 담습니다.
          if Pos('[실패]', LogLine) > 0 then
          begin
            Item.Caption := '실패';
            Item.SubItems.Add(StringReplace(LogLine, '[실패] ', '', []));
          end
          else if Pos('[폴더]', LogLine) > 0 then
          begin
            Item.Caption := '폴더';
            Item.SubItems.Add(StringReplace(LogLine, '[폴더] ', '', []));
          end
          else if Pos('[성공]', LogLine) > 0 then
          begin
            Item.Caption := '성공';
            Item.SubItems.Add(StringReplace(LogLine, '[성공] ', '', []));
          end
          else
          begin
            Item.Caption := '안내';
            Item.SubItems.Add(LogLine);
          end;
        end;
      finally
        lvLog.Items.EndUpdate;
      end;

      // 새 항목이 추가되었으면 맨 아래로 부드럽게 스크롤
      if lvLog.Items.Count > 0 then
        lvLog.Items[lvLog.Items.Count - 1].MakeVisible(False);
    end;
  finally
    TempLog.Free;
  end;
  // ==========================================================

  // ==========================================================
  // 1. 단일 파일 진행률 (작은 파일 보정 포함)
  if FSharedProgress.FileTotalBytes > 0 then
    pbFile.Value := Round((FSharedProgress.FileCopiedBytes / FSharedProgress.FileTotalBytes) * 100)
  else if FSharedProgress.CurrentSource <> '' then
    pbFile.Value := 100; // ★ 눈깜짝할 새 넘어간 작은 파일은 무조건 100%로 꽉 채워줌

  // 2. 전체 진행률
  TotalCurrentCopied := FSharedProgress.TotalCopiedBytes + FSharedProgress.FileCopiedBytes;
  if FSharedProgress.TotalJobBytes > 0 then
  begin
    pbTotal.Value := Round((TotalCurrentCopied / FSharedProgress.TotalJobBytes) * 100);
    lblPercent.Caption := IntToStr(pbTotal.Value) + '% 완료';
  end;

  // 3. 속도 및 ETA
  ElapsedSec := (GetTickCount64 - FStartTick) div 1000;
  if (ElapsedSec > 0) and (TotalCurrentCopied > 0) then
  begin
    SpeedBytes := TotalCurrentCopied div ElapsedSec;
    lblCopySpeed.Caption := FormatBytes(SpeedBytes) + '/초';

    if FSharedProgress.TotalJobBytes > TotalCurrentCopied then
    begin
      RemainSec := (FSharedProgress.TotalJobBytes - TotalCurrentCopied) div SpeedBytes;
      lblRemainTime.Caption := Format('남은 시간: %d분 %d초', [RemainSec div 60, RemainSec mod 60]);
    end
    else
      lblRemainTime.Caption := '마무리 중...';
  end;
 {

 }


  // 4. 작업 종료 처리 (취소/완료 분기 처리)
  if FSharedProgress.IsFinished then
  begin
    tmrProgress.Enabled := False;

// 1) 0으로 나누기 방지를 위한 안전한 시간/속도 계산
    var TotalSec: UInt64 := ElapsedSec;
    if TotalSec = 0 then TotalSec := 1;
    var AvgSpeed: Double := (FSharedProgress.TotalCopiedBytes / 1024 / 1024) / TotalSec;

    // 2) 요약 라벨 업데이트 (올려주신 이미지의 컴포넌트 이름 매칭)
    lblResultFileCount.Caption := Format('복사된 파일: %d 개', [FSharedProgress.CopiedFileCount]);
    lblResultFailCount.Caption := Format('실패/건너뜀: %d 개 / %d 개', [FSharedProgress.FailCount, FSharedProgress.SkipCount]);
    lblResultTotalSize.Caption := Format('총 복사 크기: %s', [FormatBytes(FSharedProgress.TotalCopiedBytes)]);
    lblResultTime.Caption := Format('소요 시간: %d분 %d초', [TotalSec div 60, TotalSec mod 60]);
    lblResultAvgSpeed.Caption := Format('평균 속도: %.2f MB/초', [AvgSpeed]);

    // ★ 취소 시와 완료 시 화면을 다르게 표시!
    if FSharedProgress.IsCancelRequested then
    begin
      lblPercent.Caption := '취소됨';
      lblRemainTime.Caption := '작업이 취소되었습니다.';
      FLogList.Add('========================================');
      FLogList.Add('사용자에 의해 백업이 취소되었습니다.');
    end
    else
    begin
      pbFile.Value := 100;
      pbTotal.Value := 100;
      lblPercent.Caption := '100% 완료';
      lblRemainTime.Caption := '완료되었습니다.';
      FLogList.Add('========================================');
      FLogList.Add('백업이 정상적으로 완료되었습니다.');
    end;

    // 통계 로그 추가
    FLogList.Add(Format('성공: %d개 / 실패: %d개 / 건너뜀: %d개',
      [FSharedProgress.CopiedFileCount, FSharedProgress.FailCount, FSharedProgress.SkipCount]));

// 만약 pnlBackupResult 패널이 평소에 숨겨져 있었다면 여기서 보이게 켭니다.
    // pnlBackupResult.Visible := True;

    // ==========================================================
    // TODO: TRichEdit로 교체 후 텍스트 색상 넣기 (아래 팁 참고)
    // ==========================================================


    Application.ProcessMessages; // 부드러운 화면 갱신
  end;
end;
