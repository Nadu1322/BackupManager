unit uBackup.Types;

interface

uses
  System.SysUtils, Winapi.Windows;



type
  TDriveItem = record
    Drive: string;         // C:\
    VolumeLabel: string;   // 시스템, Data 등
    DriveType: Cardinal;   // GetDriveType 결과
    IsReady: Boolean;

    TotalBytes: Int64;     // 총 크기
    FreeBytes: Int64;      // 사용 가능
    IsSystemDrive: Boolean;
    IsRecommended: Boolean;
    ReasonText: string;     // 추천/비추천 이유
    IconIndex: Integer;
    BusType: Byte;
    BusText: string;
  end;

  TBackupRootItemKind = (rikDrive, rikFolder, rikInfoOnly);

  TBackupRootItem = record
    Kind: TBackupRootItemKind;
    DisplayName: string;
    FullPath: string;
    ParentPath: string;
    Checked: Boolean;
    SizeBytes: Int64;
    SizeText: string;
    HasChildren: Boolean;
    Loaded: Boolean;
  end;

  TStoragePropertyQuery = record
    PropertyId: LongWord;
    QueryType: LongWord;
    AdditionalParameters: array[0..0] of Byte;
  end;

  TStorageDeviceDescriptorHeader = record
    Version: LongWord;
    Size: LongWord;
    DeviceType: Byte;
    DeviceTypeModifier: Byte;
    RemovableMedia: Byte;
    CommandQueueing: Byte;
    VendorIdOffset: LongWord;
    ProductIdOffset: LongWord;
    ProductRevisionOffset: LongWord;
    SerialNumberOffset: LongWord;
    BusType: Byte;
    RawPropertiesLength: LongWord;
  end;

type
  PCopyContext = ^TCopyContext;
  TCopyContext = record
    SourceFile: string;
    DestFile: string;
    CancelFlag: BOOL;
    LastPercent: Integer;
    Owner: Pointer;
  end;

type
  THeaderInfo = record
    Title: string;
    Subtitle: string;
    IconName: string;
  end;

const
    IOCTL_STORAGE_QUERY_PROPERTY = $002D1400;
    StorageDeviceProperty = 0;
    PropertyStandardQuery = 0;

    BusTypeUnknown = 0;
    BusTypeScsi    = 1;
    BusTypeAtapi   = 2;
    BusTypeAta     = 3;
    BusType1394    = 4;
    BusTypeSsa     = 5;
    BusTypeFibre   = 6;
    BusTypeUsb     = 7;
    BusTypeRAID    = 8;
    BusTypeiScsi   = 9;
    BusTypeSas     = 10;
    BusTypeSata    = 11;
    BusTypeSd      = 12;
    BusTypeMmc     = 13;
    BusTypeVirtual = 14;
    BusTypeFileBackedVirtual = 15;
    BusTypeSpaces  = 16;
    BusTypeNvme    = 17;
    BusTypeSCM     = 18;
    BusTypeUfs     = 19;

type
  PNodeRec = ^TNodeRec;
  TNodeRec = record
    ItemIndex: Integer;
  end;

{$IFNDEF faReparsePoint}
const
  faReparsePoint = $0400;
{$ENDIF}

type
  TBackupPathKind = (
    bkDriveRelative,
    bkUserProfile,
    bkAppDataRoaming,
    bkAppDataLocal
  );

  PBackupItem = ^TBackupItem;
  TBackupItem = record
    Kind: TBackupPathKind;
    RelativePath: string;
    OriginalPath: string;
  end;

type
  PTopFolderSize = ^TTopFolderSize;
  TTopFolderSize = record
    NameDisplay: string;  // sr.cFileName 원본 그대로(탐색기)
    FullPath: string;     // C:\Windows\
    Bytes: UInt64;
    IsRootFiles: Boolean;
  end;

  TAppDataMode = (admAll, admExcludeAll, admWhitelistOnly);

type
  TFileIdentity = record
    VolumeSerial: DWORD;
    FileIndexHigh: DWORD;
    FileIndexLow: DWORD;
    LinkCount: DWORD;
  end;



implementation

end.
