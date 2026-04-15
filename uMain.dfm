object frmMain: TfrmMain
  Left = 0
  Top = -245
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = #49324#50857#51088' '#53580#51060#53552' '#48177#50629
  ClientHeight = 786
  ClientWidth = 1369
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesigned
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  TextHeight = 20
  object AppPager: TscAppPager
    Left = 0
    Top = 0
    Width = 1369
    Height = 786
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clCadetblue
    Font.Height = -13
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    FluentUIOpaque = False
    TabOrder = 0
    Touch.InteractiveGestures = [igPan, igPressAndTap]
    Touch.InteractiveGestureOptions = [igoPanSingleFingerVertical, igoPanInertia, igoParentPassthrough]
    StyleElements = [seClient, seBorder]
    Caption = ' '#45208#46160' '#48177#50629'   '
    CaptionCursor = crDefault
    CaptionCursorEnabled = False
    CaptionHeight = 150
    CaptionFont.Charset = DEFAULT_CHARSET
    CaptionFont.Color = clWindowText
    CaptionFont.Height = -19
    CaptionFont.Name = 'Segoe UI'
    CaptionFont.Style = []
    CaptionGlowEffect.Enabled = False
    CaptionGlowEffect.Color = clHighlight
    CaptionGlowEffect.AlphaValue = 255
    CaptionGlowEffect.GlowSize = 7
    CaptionGlowEffect.Offset = 0
    CaptionGlowEffect.Intensive = True
    CaptionGlowEffect.StyleColors = True
    ChangePageWithItemSelection = True
    DividerColor = clNone
    ItemsTopOffset = 10
    ShowCaption = True
    CaptionImageIndex = -1
    CaptionLayout = blGlyphTop
    ItemGlowEffect.Enabled = False
    ItemGlowEffect.Color = clHighlight
    ItemGlowEffect.AlphaValue = 255
    ItemGlowEffect.GlowSize = 7
    ItemGlowEffect.Offset = 0
    ItemGlowEffect.Intensive = True
    ItemGlowEffect.StyleColors = True
    ItemGlowEffect.HotColor = clNone
    ItemGlowEffect.PressedColor = clNone
    ItemGlowEffect.FocusedColor = clNone
    ItemGlowEffect.PressedGlowSize = 7
    ItemGlowEffect.PressedAlphaValue = 255
    ItemGlowEffect.States = [scsHot, scsPressed, scsFocused]
    SelectionStyle = scapsColor
    WallpaperIndex = -1
    CustomBackgroundImageIndex = -1
    MouseWheelSupport = False
    ItemSpacing = 10
    ItemMargin = 10
    ItemBackgroundColor = clWindow
    ItemFontHotColor = clBtnText
    ItemFontSelectedColor = clHighlightText
    ItemFontSelectedFocusedColor = clHighlightText
    ItemHotColor = clBtnFace
    ItemSelectedColor = clHighlight
    ItemSelectedFocusedColor = clHighlight
    ItemHotImageIndex = -1
    ItemSelectedImageIndex = -1
    ItemSelectedFocusedImageIndex = -1
    CustomOverContentImageIndex = -1
    ItemWidth = 180
    ItemHeight = 50
    Items = <
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = #45936#51060#53552' '#48177#50629
        Divider = False
        OnClick = AppPagerItems0Click
      end
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = #45936#51060#53552' '#48373#50896
        Divider = False
      end
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = 'TscAppPagerItem'
        Divider = True
      end
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = #47196#44536' '#54869#51064
        Divider = False
        OnClick = AppPagerItems1Click
      end
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = 'TscAppPagerItem2'
        Divider = True
      end
      item
        Visible = True
        Enabled = False
        ImageIndex = -1
        Caption = #45824#54616#50668'...'
        Divider = False
      end
      item
        Page = pgSettings
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = #54532#47196#44536#47016' '#49444#51221
        Divider = False
      end
      item
        Visible = True
        Enabled = True
        ImageIndex = -1
        Caption = #51333#47308
        Divider = False
        OnClick = AppPagerItems4Click
      end>
    ActivePage = pgResult
    object pgSettings: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 5
      Visible = False
      OnEnter = pgSettingsEnter
      OnExit = pgSettingsExit
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
      object Label1: TLabel
        Left = 56
        Top = 94
        Width = 53
        Height = 17
        Caption = 'Windows'
      end
      object Label2: TLabel
        Left = 56
        Top = 136
        Width = 79
        Height = 12
        Caption = 'Program Files'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'object Label1: TLabel'
        Font.Style = []
        ParentFont = False
      end
      object Label3: TLabel
        Left = 56
        Top = 174
        Width = 108
        Height = 12
        Caption = 'Program Files(x86)'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'object Label1: TLabel'
        Font.Style = []
        ParentFont = False
      end
      object Label4: TLabel
        Left = 56
        Top = 216
        Width = 47
        Height = 12
        Caption = 'AppData'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'object Label1: TLabel'
        Font.Style = []
        ParentFont = False
      end
      object Label5: TLabel
        Left = 56
        Top = 547
        Width = 163
        Height = 17
        Caption = #51060' '#54168#51060#51648#47484' '#45796#49884' '#54364#49884' '#50504' '#54632
      end
      object scGPLabel2: TscGPLabel
        Left = 48
        Top = 40
        Width = 112
        Height = 30
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clBtnText
        Font.Height = -15
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 0
        DragForm = False
        DragTopForm = True
        DrawTextMode = scdtmGDI
        ContentMarginLeft = 5
        ContentMarginRight = 5
        ContentMarginTop = 5
        ContentMarginBottom = 5
        DisabledFontColor = clNone
        FrameWidth = 1
        FillColor = clBtnText
        FillColorAlpha = 20
        FillColor2 = clNone
        FillColor2Alpha = 255
        FillGradientAngle = 0
        FrameColor = clBtnText
        FrameColorAlpha = 40
        FrameRadius = 5
        GlowEffect.Enabled = False
        GlowEffect.Color = clBtnShadow
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        AutoSize = True
        Caption = ' '#49828#52884' '#51228#50808' '#54260#45908
      end
      object scSwitch1: TscSwitch
        Left = 240
        Top = 91
        Width = 40
        Height = 20
        FluentUIOpaque = False
        TabOrder = 1
        Animation = True
        FrameColor = clBtnText
        FrameOnColor = clHighlight
        FramePressedColor = clBtnShadow
        FrameImageIndex = -1
        FrameOnImageIndex = -1
        FramePressedImageIndex = -1
        ParentColor = True
        State = scswOn
        StyleKind = scswsStyled
        ThumbColor = clBtnText
        ThumbOnColor = clHighlightText
        ThumbPressedColor = clBtnText
        ThumbImageIndex = -1
        ThumbOnImageIndex = -1
        ThumbPressedImageIndex = -1
        ThumbWidth = 0
      end
      object scSwitch2: TscSwitch
        Left = 240
        Top = 128
        Width = 40
        Height = 20
        FluentUIOpaque = False
        TabOrder = 2
        Animation = True
        FrameColor = clBtnText
        FrameOnColor = clHighlight
        FramePressedColor = clBtnShadow
        FrameImageIndex = -1
        FrameOnImageIndex = -1
        FramePressedImageIndex = -1
        ParentColor = True
        State = scswOff
        StyleKind = scswsStyled
        ThumbColor = clBtnText
        ThumbOnColor = clHighlightText
        ThumbPressedColor = clBtnText
        ThumbImageIndex = -1
        ThumbOnImageIndex = -1
        ThumbPressedImageIndex = -1
        ThumbWidth = 0
      end
      object scSwitch3: TscSwitch
        Left = 240
        Top = 166
        Width = 40
        Height = 20
        FluentUIOpaque = False
        TabOrder = 3
        Animation = True
        FrameColor = clBtnText
        FrameOnColor = clHighlight
        FramePressedColor = clBtnShadow
        FrameImageIndex = -1
        FrameOnImageIndex = -1
        FramePressedImageIndex = -1
        ParentColor = True
        State = scswOff
        StyleKind = scswsStyled
        ThumbColor = clBtnText
        ThumbOnColor = clHighlightText
        ThumbPressedColor = clBtnText
        ThumbImageIndex = -1
        ThumbOnImageIndex = -1
        ThumbPressedImageIndex = -1
        ThumbWidth = 0
      end
      object scSwitch4: TscSwitch
        Left = 240
        Top = 208
        Width = 40
        Height = 20
        FluentUIOpaque = False
        TabOrder = 4
        Animation = True
        FrameColor = clBtnText
        FrameOnColor = clHighlight
        FramePressedColor = clBtnShadow
        FrameImageIndex = -1
        FrameOnImageIndex = -1
        FramePressedImageIndex = -1
        ParentColor = True
        State = scswOn
        StyleKind = scswsStyled
        ThumbColor = clBtnText
        ThumbOnColor = clHighlightText
        ThumbPressedColor = clBtnText
        ThumbImageIndex = -1
        ThumbOnImageIndex = -1
        ThumbPressedImageIndex = -1
        ThumbWidth = 0
      end
      object scSwitch5: TscSwitch
        Left = 240
        Top = 317
        Width = 40
        Height = 20
        FluentUIOpaque = False
        TabOrder = 5
        Animation = True
        FrameColor = clBtnText
        FrameOnColor = clHighlight
        FramePressedColor = clBtnShadow
        FrameImageIndex = -1
        FrameOnImageIndex = -1
        FramePressedImageIndex = -1
        ParentColor = True
        State = scswOn
        StyleKind = scswsStyled
        ThumbColor = clBtnText
        ThumbOnColor = clHighlightText
        ThumbPressedColor = clBtnText
        ThumbImageIndex = -1
        ThumbOnImageIndex = -1
        ThumbPressedImageIndex = -1
        ThumbWidth = 0
      end
      object Edit1: TEdit
        Left = 648
        Top = 312
        Width = 121
        Height = 25
        TabOrder = 6
        Text = 'Edit1'
      end
      object Edit2: TEdit
        Left = 648
        Top = 376
        Width = 121
        Height = 25
        TabOrder = 7
        Text = 'Edit2'
      end
      object Edit3: TEdit
        Left = 648
        Top = 440
        Width = 121
        Height = 25
        TabOrder = 8
        Text = 'Edit3'
      end
      object Button3: TButton
        Left = 775
        Top = 312
        Width = 75
        Height = 25
        Caption = 'Button3'
        TabOrder = 9
        OnClick = Button3Click
      end
      object btnCancelSettings: TButton
        Left = 775
        Top = 544
        Width = 75
        Height = 25
        Caption = #52712#49548
        TabOrder = 10
      end
      object btnSettingsSave: TButton
        Left = 872
        Top = 544
        Width = 75
        Height = 25
        Caption = #51200#51109
        TabOrder = 11
      end
    end
    object pgBackup: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 2
      Visible = False
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
    end
    object pgWarmUp: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 0
      Visible = False
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
      object pbScanProcess: TProgressBar
        Left = 49
        Top = 376
        Width = 1032
        Height = 11
        TabOrder = 0
      end
      object scLabelTitle: TscLabel
        Left = 49
        Top = 72
        Width = 428
        Height = 25
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -19
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 1
        DragForm = False
        DragTopForm = True
        GlowEffect.Enabled = False
        GlowEffect.Color = clBtnShadow
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        AutoSize = True
        UseFontColorToStyleColor = False
        Caption = #48177#50629#54616#44592' '#50948#54644' '#51456#48708' '#51473#51077#45768#45796' '#51104#49884#47564' '#44592#45796#47140#51452#49464#50836'.'
      end
      object scLabelL2: TscLabel
        Left = 49
        Top = 237
        Width = 56
        Height = 17
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 2
        DragForm = False
        DragTopForm = True
        GlowEffect.Enabled = False
        GlowEffect.Color = clBtnShadow
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        AutoSize = True
        UseFontColorToStyleColor = False
        Caption = 'scLabelL2'
      end
      object scLabelL3: TscLabel
        Left = 49
        Top = 280
        Width = 56
        Height = 17
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 3
        DragForm = False
        DragTopForm = True
        GlowEffect.Enabled = False
        GlowEffect.Color = clBtnShadow
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        AutoSize = True
        UseFontColorToStyleColor = False
        Caption = 'scLabelL3'
      end
      object scLabelL1: TscLabel
        Left = 49
        Top = 204
        Width = 56
        Height = 17
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 4
        DragForm = False
        DragTopForm = True
        GlowEffect.Enabled = False
        GlowEffect.Color = clBtnShadow
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        AutoSize = True
        UseFontColorToStyleColor = False
        Caption = 'scLabelL1'
      end
      object Panel1: TPanel
        Left = 0
        Top = 720
        Width = 1189
        Height = 66
        Align = alBottom
        TabOrder = 5
      end
    end
    object pgLogs: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 4
      Visible = False
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
      object MemoLog: TscGPMemo
        AlignWithMargins = True
        Left = 3
        Top = 44
        Width = 1183
        Height = 698
        FluentUIOpaque = False
        Options.NormalColor = clWindow
        Options.HotColor = clWindow
        Options.FocusedColor = clWindow
        Options.DisabledColor = clWindow
        Options.NormalColorAlpha = 200
        Options.HotColorAlpha = 255
        Options.FocusedColorAlpha = 255
        Options.DisabledColorAlpha = 150
        Options.FrameNormalColor = clBtnText
        Options.FrameHotColor = clHighlight
        Options.FrameFocusedColor = clHighlight
        Options.FrameDisabledColor = clBtnText
        Options.FrameWidth = 1
        Options.FrameNormalColorAlpha = 100
        Options.FrameHotColorAlpha = 255
        Options.FrameFocusedColorAlpha = 255
        Options.FrameDisabledColorAlpha = 50
        Options.FontNormalColor = clWindowText
        Options.FontHotColor = clWindowText
        Options.FontFocusedColor = clWindowText
        Options.FontDisabledColor = clGrayText
        Options.ShapeFillGradientAngle = -90
        Options.ShapeFillGradientBeginColorOffset = 25
        Options.ShapeFillGradientEndColorOffset = 25
        Options.ShapeCornerRadius = 0
        Options.ScaleFrameWidth = False
        Options.StyleColors = True
        ScrollBarOptions.BorderWidth = 0
        ScrollBarOptions.FillColor = clBtnFace
        ScrollBarOptions.FillColorAlpha = 100
        ScrollBarOptions.ThumbColor = clWindowText
        ScrollBarOptions.ThumbColorAlpha = 50
        ScrollBarOptions.ThumbColorHotAlpha = 100
        ScrollBarOptions.ThumbColorPressedAlpha = 150
        ScrollBarOptions.ThumbRounded = False
        ScrollBarOptions.Position = scgpsbDefault
        ScrollBarOptions.ThumbChangeSizeEffect = False
        ScrollBarOptions.Size = 11
        Align = alClient
        Color = clBtnFace
        ContentMarginLeft = 5
        ContentMarginRight = 5
        ContentMarginTop = 5
        ContentMarginBottom = 5
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        HidePromptTextIfFocused = False
        PromptTextColor = clNone
        Lines.Strings = (
          'memLogs')
        ParentFont = False
        ScrollBars = ssBoth
        TabOrder = 0
        Transparent = False
      end
      object scPanel3: TscPanel
        Left = 0
        Top = 0
        Width = 1189
        Height = 41
        Align = alTop
        FluentUIOpaque = False
        TabOrder = 1
        CustomImageIndex = -1
        DragForm = False
        DragTopForm = True
        StyleKind = scpsPanel
        ShowCaption = False
        BorderStyle = scpbsNone
        WallpaperIndex = -1
        LightBorderColor = clBtnHighlight
        ShadowBorderColor = clBtnShadow
        CaptionGlowEffect.Enabled = False
        CaptionGlowEffect.Color = clBtnShadow
        CaptionGlowEffect.AlphaValue = 255
        CaptionGlowEffect.GlowSize = 7
        CaptionGlowEffect.Offset = 0
        CaptionGlowEffect.Intensive = True
        CaptionGlowEffect.StyleColors = True
        Color = clBtnFace
        Caption = 'scPanel3'
        StorePaintBuffer = False
        WordWrap = False
      end
      object scPanel4: TscPanel
        Left = 0
        Top = 745
        Width = 1189
        Height = 41
        Align = alBottom
        FluentUIOpaque = False
        TabOrder = 2
        CustomImageIndex = -1
        DragForm = False
        DragTopForm = True
        StyleKind = scpsPanel
        ShowCaption = False
        BorderStyle = scpbsNone
        WallpaperIndex = -1
        LightBorderColor = clBtnHighlight
        ShadowBorderColor = clBtnShadow
        CaptionGlowEffect.Enabled = False
        CaptionGlowEffect.Color = clBtnShadow
        CaptionGlowEffect.AlphaValue = 255
        CaptionGlowEffect.GlowSize = 7
        CaptionGlowEffect.Offset = 0
        CaptionGlowEffect.Intensive = True
        CaptionGlowEffect.StyleColors = True
        Color = clBtnFace
        Caption = 'scPanel3'
        StorePaintBuffer = False
        WordWrap = False
      end
    end
    object pgSelect: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentFont = False
      TabOrder = 1
      Visible = False
      OnEnter = pgSelectEnter
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
      object pnlTopHalf: TPanel
        Left = 0
        Top = 41
        Width = 1189
        Height = 405
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        object Splitter1: TSplitter
          Left = 0
          Top = 0
          Height = 405
          ExplicitLeft = 570
          ExplicitTop = 3
          ExplicitHeight = 407
        end
        object RzSplitter1: TRzSplitter
          Left = 3
          Top = 0
          Width = 1186
          Height = 405
          MarginMax = 355
          MarginMin = 474
          Position = 592
          PercentMax = 70
          PercentMin = 40
          UsePercent = True
          UpperLeft.Color = 15987699
          LowerRight.Color = 15987699
          HotSpotSizePercent = 50
          SplitterWidth = 3
          Align = alClient
          Color = 15987699
          TabOrder = 0
          BarSize = (
            592
            0
            595
            405)
          UpperLeftControls = (
            vstFolders)
          LowerRightControls = (
            scShellListView1
            scShellComboBox1)
          object vstFolders: TVirtualStringTree
            Left = 0
            Top = 0
            Width = 592
            Height = 405
            Align = alClient
            DefaultNodeHeight = 21
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            Header.AutoSizeIndex = 0
            Header.DefaultHeight = 22
            Header.Height = 21
            Header.Images = ilShell
            Header.Options = [hoAutoResize, hoColumnResize, hoDrag, hoShowSortGlyphs, hoVisible]
            Header.SortColumn = 0
            ParentFont = False
            PopupMenu = pmVST
            TabOrder = 0
            TreeOptions.MiscOptions = [toAcceptOLEDrop, toCheckSupport, toFullRepaintOnResize, toInitOnSave, toToggleOnDblClick, toWheelPanning, toEditOnClick]
            TreeOptions.PaintOptions = [toHideFocusRect, toHotTrack, toShowButtons, toShowDropmark, toShowRoot, toShowTreeLines, toThemeAware, toUseBlendedImages, toFullVertGridLines, toUseBlendedSelection, toUseExplorerTheme]
            TreeOptions.SelectionOptions = [toFullRowSelect, toSelectNextNodeOnRemoval]
            OnChecking = vstFoldersChecking
            OnGetText = vstFoldersGetText
            OnPaintText = vstFoldersPaintText
            OnGetImageIndex = vstFoldersGetImageIndex
            OnInitChildren = vstFoldersInitChildren
            OnInitNode = vstFoldersInitNode
            Touch.InteractiveGestures = [igPan, igPressAndTap]
            Touch.InteractiveGestureOptions = [igoPanSingleFingerHorizontal, igoPanSingleFingerVertical, igoPanInertia, igoPanGutter, igoParentPassthrough]
            Columns = <
              item
                MinWidth = 100
                Options = [coAllowClick, coDraggable, coEnabled, coParentBidiMode, coParentColor, coResizable, coShowDropMark, coVisible, coSmartResize, coAllowFocus, coEditable, coStyleColor]
                Position = 0
                Text = #51060#47492
                Width = 488
              end
              item
                Alignment = taRightJustify
                Options = [coAllowClick, coDraggable, coEnabled, coParentBidiMode, coParentColor, coResizable, coShowDropMark, coVisible, coSmartResize, coAllowFocus, coEditable, coStyleColor]
                Position = 1
                Text = #50857#47049
                Width = 100
              end>
          end
          object scShellListView1: TscShellListView
            Left = 0
            Top = 24
            Width = 591
            Height = 381
            FluentUIOpaque = False
            Mask = '*.*|*.*'
            SelectionStyle = scstStyled
            SelectionColor = clNone
            SelectionTextColor = clHighlightText
            ShowFocusRect = False
            AlternateRow = False
            GridLines = False
            DefaultDraw = False
            ObjectTypes = [otFolders, otNonFolders]
            Root = 'C:\'
            ShellComboBox = scShellComboBox1
            Sorted = True
            Align = alClient
            DoubleBuffered = True
            ReadOnly = False
            HideSelection = False
            TabOrder = 0
            ViewStyle = vsReport
          end
          object scShellComboBox1: TscShellComboBox
            Left = 0
            Top = 0
            Width = 591
            Height = 24
            StyleKind = scscbDefault
            SelectionStyle = scstStyled
            SelectionColor = clNone
            SelectionTextColor = clHighlightText
            DrawSelectionWithStyles = False
            ShowFocusRect = True
            Align = alTop
            Root = 'C:\'
            ShellListView = scShellListView1
            UseShellImages = True
            DropDownCount = 20
            TabOrder = 1
          end
        end
      end
      object stpnlBottom: TStackPanel
        Left = 0
        Top = 721
        Width = 1189
        Height = 65
        Align = alBottom
        BevelOuter = bvNone
        ControlCollection = <
          item
            Control = Button1
          end
          item
            Control = Button2
          end>
        HorizontalPositioning = sphpCenter
        Orientation = spoHorizontal
        Padding.Left = 850
        TabOrder = 1
        object Button1: TButton
          AlignWithMargins = True
          Left = 850
          Top = 20
          Width = 109
          Height = 25
          Margins.Left = 0
          Margins.Right = 0
          Caption = 'ClassfyBackupPath'
          TabOrder = 0
          OnClick = Button1Click
        end
        object Button2: TButton
          AlignWithMargins = True
          Left = 981
          Top = 20
          Width = 150
          Height = 25
          Margins.Left = 20
          Margins.Right = 20
          Caption = 'btnTestBackupList'
          TabOrder = 1
        end
      end
      object pnlBottomHalf: TscGPPanel
        AlignWithMargins = True
        Left = 3
        Top = 449
        Width = 1183
        Height = 269
        Align = alBottom
        FluentUIOpaque = False
        TabOrder = 2
        BlurBackground = False
        BlurBackgroundAmount = 5
        BackgroundStyle = gppbsColor
        ContentMarginLeft = 0
        ContentMarginRight = 0
        ContentMarginTop = 0
        ContentMarginBottom = 0
        CustomImageIndex = -1
        DragForm = False
        DragTopForm = True
        DrawTextMode = scdtmGDI
        FillGradientAngle = 90
        FillGradientBeginAlpha = 255
        FillGradientEndAlpha = 255
        FillGradientBeginColorOffset = 25
        FillGradientEndColorOffset = 25
        FrameWidth = 0
        FillColor = clBtnFace
        FillColorAlpha = 150
        FillColor2 = clNone
        FrameColor = clBtnShadow
        FrameColorAlpha = 255
        FrameRadius = 0
        ShowCaption = False
        CaptionGlowEffect.Enabled = False
        CaptionGlowEffect.Color = clBtnShadow
        CaptionGlowEffect.AlphaValue = 255
        CaptionGlowEffect.GlowSize = 7
        CaptionGlowEffect.Offset = 0
        CaptionGlowEffect.Intensive = True
        CaptionGlowEffect.StyleColors = True
        Color = clBtnFace
        Caption = 'pnlBottomHalf'
        TransparentBackground = True
        StorePaintBuffer = True
        Sizeable = False
        WallpaperIndex = -1
        WordWrap = False
        object Splitter2: TSplitter
          Left = 558
          Top = 0
          Height = 269
          MinSize = 200
          ExplicitLeft = 561
        end
        object pnlLeftBottom: TscGPPanel
          Left = 0
          Top = 0
          Width = 558
          Height = 269
          Align = alLeft
          FluentUIOpaque = False
          TabOrder = 0
          BlurBackground = False
          BlurBackgroundAmount = 5
          BackgroundStyle = gppbsColor
          ContentMarginLeft = 0
          ContentMarginRight = 0
          ContentMarginTop = 0
          ContentMarginBottom = 0
          CustomImageIndex = -1
          DragForm = False
          DragTopForm = True
          DrawTextMode = scdtmGDI
          FillGradientAngle = 90
          FillGradientBeginAlpha = 255
          FillGradientEndAlpha = 255
          FillGradientBeginColorOffset = 25
          FillGradientEndColorOffset = 25
          FrameWidth = 0
          FillColor = clBtnFace
          FillColorAlpha = 150
          FillColor2 = clNone
          FrameColor = clBtnShadow
          FrameColorAlpha = 255
          FrameRadius = 0
          ShowCaption = False
          CaptionGlowEffect.Enabled = False
          CaptionGlowEffect.Color = clBtnShadow
          CaptionGlowEffect.AlphaValue = 255
          CaptionGlowEffect.GlowSize = 7
          CaptionGlowEffect.Offset = 0
          CaptionGlowEffect.Intensive = True
          CaptionGlowEffect.StyleColors = True
          Color = clBtnFace
          Caption = 'scGPPanel1'
          TransparentBackground = True
          StorePaintBuffer = True
          Sizeable = False
          WallpaperIndex = -1
          WordWrap = False
          object lvTargetDrives: TListView
            Left = 0
            Top = 38
            Width = 558
            Height = 231
            Align = alClient
            Columns = <>
            DoubleBuffered = True
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWindowText
            Font.Height = -13
            Font.Name = 'Segoe UI'
            Font.Style = []
            HideSelection = False
            ReadOnly = True
            RowSelect = True
            ParentDoubleBuffered = False
            ParentFont = False
            TabOrder = 0
            ViewStyle = vsReport
            OnSelectItem = lvTargetDrivesSelectItem
          end
          object pnlBackupDriveHeader: TscPanel
            Left = 0
            Top = 0
            Width = 558
            Height = 38
            Align = alTop
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clHighlight
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            FluentUIOpaque = False
            TabOrder = 1
            CustomImageIndex = -1
            DragForm = False
            DragTopForm = True
            StyleKind = scpsPanel
            ShowCaption = True
            BorderStyle = scpbsFlat
            WallpaperIndex = -1
            LightBorderColor = clBtnHighlight
            ShadowBorderColor = clBtnShadow
            CaptionGlowEffect.Enabled = False
            CaptionGlowEffect.Color = clBtnShadow
            CaptionGlowEffect.AlphaValue = 255
            CaptionGlowEffect.GlowSize = 7
            CaptionGlowEffect.Offset = 0
            CaptionGlowEffect.Intensive = True
            CaptionGlowEffect.StyleColors = True
            Alignment = taLeftJustify
            Color = clBtnFace
            Caption = '  2. '#48177#50629#51012' '#51200#51109#54624' '#46300#46972#51060#48652' '#49440#53469
            StorePaintBuffer = False
            WordWrap = False
            object lblNeededSize: TscLabel
              AlignWithMargins = True
              Left = 465
              Top = 8
              Width = 80
              Height = 26
              Margins.Left = 12
              Margins.Top = 7
              Margins.Right = 12
              Align = alRight
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clTomato
              Font.Height = -16
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentFont = False
              FluentUIOpaque = False
              TabOrder = 0
              StyleElements = [seClient, seBorder]
              DragForm = False
              DragTopForm = True
              GlowEffect.Enabled = False
              GlowEffect.Color = clBtnShadow
              GlowEffect.AlphaValue = 255
              GlowEffect.GlowSize = 7
              GlowEffect.Offset = 0
              GlowEffect.Intensive = True
              GlowEffect.StyleColors = True
              AutoSize = False
              Alignment = taRightJustify
              UseFontColorToStyleColor = False
              Caption = '0'
            end
            object scLabel4: TscLabel
              AlignWithMargins = True
              Left = 335
              Top = 11
              Width = 115
              Height = 23
              Margins.Top = 10
              Align = alRight
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clWindowText
              Font.Height = -13
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentFont = False
              FluentUIOpaque = False
              TabOrder = 1
              DragForm = False
              DragTopForm = True
              GlowEffect.Enabled = False
              GlowEffect.Color = clBtnShadow
              GlowEffect.AlphaValue = 255
              GlowEffect.GlowSize = 7
              GlowEffect.Offset = 0
              GlowEffect.Intensive = True
              GlowEffect.StyleColors = True
              AutoSize = True
              UseFontColorToStyleColor = False
              Caption = #48177#50629#50640' '#54596#50836#54620' '#44277#44036':'
            end
          end
        end
        object pnlRightBottom: TscGPPanel
          Left = 561
          Top = 0
          Width = 622
          Height = 269
          Align = alClient
          FluentUIOpaque = False
          TabOrder = 1
          BlurBackground = False
          BlurBackgroundAmount = 5
          BackgroundStyle = gppbsColor
          ContentMarginLeft = 0
          ContentMarginRight = 0
          ContentMarginTop = 0
          ContentMarginBottom = 0
          CustomImageIndex = -1
          DragForm = False
          DragTopForm = True
          DrawTextMode = scdtmGDI
          FillGradientAngle = 90
          FillGradientBeginAlpha = 255
          FillGradientEndAlpha = 255
          FillGradientBeginColorOffset = 25
          FillGradientEndColorOffset = 25
          FrameWidth = 0
          FillColor = clBtnFace
          FillColorAlpha = 150
          FillColor2 = clNone
          FrameColor = clBtnShadow
          FrameColorAlpha = 255
          FrameRadius = 0
          ShowCaption = False
          CaptionGlowEffect.Enabled = False
          CaptionGlowEffect.Color = clBtnShadow
          CaptionGlowEffect.AlphaValue = 255
          CaptionGlowEffect.GlowSize = 7
          CaptionGlowEffect.Offset = 0
          CaptionGlowEffect.Intensive = True
          CaptionGlowEffect.StyleColors = True
          Color = clBtnFace
          Caption = 'scGPPanel1'
          TransparentBackground = True
          StorePaintBuffer = True
          Sizeable = False
          WallpaperIndex = -1
          WordWrap = False
          object StackPanel3: TStackPanel
            Left = 0
            Top = 38
            Width = 622
            Height = 231
            Align = alClient
            BevelOuter = bvNone
            ControlCollection = <
              item
                Control = pnlPreview
                HorizontalPositioning = sphpFill
                VerticalPositioning = spvpBottom
              end
              item
                Control = pnlConfirmSettings
                HorizontalPositioning = sphpFill
                VerticalPositioning = spvpTop
              end
              item
                Control = pnlBackupName
                HorizontalPositioning = sphpFill
                VerticalPositioning = spvpFill
              end
              item
                Control = btnBackupStart
              end>
            TabOrder = 0
            DesignSize = (
              622
              231)
            object pnlPreview: TscGPPanel
              Left = 0
              Top = 0
              Width = 622
              Height = 4
              Align = alBottom
              Font.Charset = DEFAULT_CHARSET
              Font.Color = clTomato
              Font.Height = -12
              Font.Name = 'Segoe UI'
              Font.Style = []
              ParentFont = False
              FluentUIOpaque = False
              TabOrder = 0
              BlurBackground = False
              BlurBackgroundAmount = 5
              BackgroundStyle = gppbsColor
              ContentMarginLeft = 0
              ContentMarginRight = 0
              ContentMarginTop = 0
              ContentMarginBottom = 0
              CustomImageIndex = -1
              DragForm = False
              DragTopForm = True
              DrawTextMode = scdtmGDI
              FillGradientAngle = 90
              FillGradientBeginAlpha = 255
              FillGradientEndAlpha = 255
              FillGradientBeginColorOffset = 25
              FillGradientEndColorOffset = 25
              FrameWidth = 0
              FillColor = clBtnFace
              FillColorAlpha = 150
              FillColor2 = clNone
              FrameColor = clBtnShadow
              FrameColorAlpha = 255
              FrameRadius = 0
              ShowCaption = False
              CaptionGlowEffect.Enabled = False
              CaptionGlowEffect.Color = clBtnShadow
              CaptionGlowEffect.AlphaValue = 255
              CaptionGlowEffect.GlowSize = 7
              CaptionGlowEffect.Offset = 0
              CaptionGlowEffect.Intensive = True
              CaptionGlowEffect.StyleColors = True
              Color = clBtnFace
              Caption = 'scGPPanel1'
              TransparentBackground = True
              StorePaintBuffer = True
              Sizeable = False
              WallpaperIndex = -1
              WordWrap = False
            end
            object pnlConfirmSettings: TscGPPanel
              Left = 0
              Top = 6
              Width = 622
              Height = 131
              FluentUIOpaque = False
              TabOrder = 2
              BlurBackground = False
              BlurBackgroundAmount = 5
              BackgroundStyle = gppbsColor
              ContentMarginLeft = 0
              ContentMarginRight = 0
              ContentMarginTop = 0
              ContentMarginBottom = 0
              CustomImageIndex = -1
              DragForm = False
              DragTopForm = True
              DrawTextMode = scdtmGDI
              FillGradientAngle = 90
              FillGradientBeginAlpha = 255
              FillGradientEndAlpha = 255
              FillGradientBeginColorOffset = 25
              FillGradientEndColorOffset = 25
              FrameWidth = 0
              FillColor = clBtnFace
              FillColorAlpha = 150
              FillColor2 = clNone
              FrameColor = clBtnShadow
              FrameColorAlpha = 255
              FrameRadius = 0
              ShowCaption = False
              CaptionGlowEffect.Enabled = False
              CaptionGlowEffect.Color = clBtnShadow
              CaptionGlowEffect.AlphaValue = 255
              CaptionGlowEffect.GlowSize = 7
              CaptionGlowEffect.Offset = 0
              CaptionGlowEffect.Intensive = True
              CaptionGlowEffect.StyleColors = True
              Color = clBtnFace
              Caption = 'scGPPanel1'
              TransparentBackground = True
              StorePaintBuffer = True
              Sizeable = False
              WallpaperIndex = -1
              WordWrap = False
              object StackPanel2: TStackPanel
                Left = 84
                Top = 0
                Width = 538
                Height = 131
                Align = alClient
                ControlCollection = <
                  item
                    Control = edtBackupNameUserDefined
                    HorizontalPositioning = sphpFill
                    VerticalPositioning = spvpTop
                  end
                  item
                    Control = edtTargetPath
                    HorizontalPositioning = sphpFill
                    VerticalPositioning = spvpTop
                  end
                  item
                    Control = lblFinalTargetPath
                    HorizontalPositioning = sphpFill
                    VerticalPositioning = spvpTop
                  end>
                TabOrder = 0
                object edtBackupNameUserDefined: TscGPEdit
                  Left = 1
                  Top = 1
                  Width = 536
                  Height = 27
                  Margins.Left = 6
                  Margins.Top = 10
                  FluentUIOpaque = False
                  Options.NormalColor = clWindow
                  Options.HotColor = clWindow
                  Options.FocusedColor = clWindow
                  Options.DisabledColor = clWindow
                  Options.NormalColorAlpha = 200
                  Options.HotColorAlpha = 255
                  Options.FocusedColorAlpha = 255
                  Options.DisabledColorAlpha = 150
                  Options.FrameNormalColor = clBtnText
                  Options.FrameHotColor = clHighlight
                  Options.FrameFocusedColor = clHighlight
                  Options.FrameDisabledColor = clBtnText
                  Options.FrameWidth = 1
                  Options.FrameNormalColorAlpha = 100
                  Options.FrameHotColorAlpha = 255
                  Options.FrameFocusedColorAlpha = 255
                  Options.FrameDisabledColorAlpha = 50
                  Options.FontNormalColor = clWindowText
                  Options.FontHotColor = clWindowText
                  Options.FontFocusedColor = clWindowText
                  Options.FontDisabledColor = clGrayText
                  Options.FocusedLineColor = clHighlight
                  Options.FocusedLineWidth = 0
                  Options.ShapeFillGradientAngle = 90
                  Options.ShapeCornerRadius = 10
                  Options.ShapeStyle = scgpessRect
                  Options.ScaleFrameWidth = False
                  Options.StyleColors = True
                  ContentMarginLeft = 5
                  ContentMarginRight = 5
                  ContentMarginTop = 5
                  ContentMarginBottom = 5
                  HideMaskWithEmptyText = False
                  HidePromptTextIfFocused = False
                  PromptTextColor = clNone
                  Transparent = True
                  LeftButton.Kind = scgpebCustom
                  LeftButton.Enabled = True
                  LeftButton.Visible = False
                  LeftButton.ImageIndex = -1
                  LeftButton.ImageHotIndex = -1
                  LeftButton.ImagePressedIndex = -1
                  LeftButton.RepeatClick = False
                  LeftButton.RepeatClickInterval = 200
                  LeftButton.ShowHint = False
                  LeftButton.GlyphColor = clWindowText
                  LeftButton.GlyphColorAlpha = 180
                  LeftButton.GlyphColorHotAlpha = 240
                  LeftButton.GlyphColorPressedAlpha = 150
                  LeftButton.GlyphThickness = 2
                  LeftButton.GlyphSize = 0
                  LeftButton.Width = 0
                  RightButton.Kind = scgpebCustom
                  RightButton.Enabled = True
                  RightButton.Visible = False
                  RightButton.ImageIndex = -1
                  RightButton.ImageHotIndex = -1
                  RightButton.ImagePressedIndex = -1
                  RightButton.RepeatClick = False
                  RightButton.RepeatClickInterval = 200
                  RightButton.ShowHint = False
                  RightButton.GlyphColor = clWindowText
                  RightButton.GlyphColorAlpha = 180
                  RightButton.GlyphColorHotAlpha = 240
                  RightButton.GlyphColorPressedAlpha = 150
                  RightButton.GlyphThickness = 2
                  RightButton.GlyphSize = 0
                  RightButton.Width = 0
                  CustomDraw = False
                  Text = ''
                  Align = alTop
                  Color = clBtnFace
                  Font.Charset = DEFAULT_CHARSET
                  Font.Color = clWindowText
                  Font.Height = -13
                  Font.Name = 'Segoe UI'
                  Font.Style = []
                  ParentFont = False
                  TabOrder = 1
                  OnChange = edtBackupNameUserDefinedChange
                end
                object edtTargetPath: TscGPEdit
                  Left = 1
                  Top = 30
                  Width = 536
                  Height = 27
                  FluentUIOpaque = False
                  Options.NormalColor = clWindow
                  Options.HotColor = clWindow
                  Options.FocusedColor = clWindow
                  Options.DisabledColor = clWindow
                  Options.NormalColorAlpha = 200
                  Options.HotColorAlpha = 255
                  Options.FocusedColorAlpha = 255
                  Options.DisabledColorAlpha = 150
                  Options.FrameNormalColor = clBtnText
                  Options.FrameHotColor = clHighlight
                  Options.FrameFocusedColor = clHighlight
                  Options.FrameDisabledColor = clBtnText
                  Options.FrameWidth = 1
                  Options.FrameNormalColorAlpha = 100
                  Options.FrameHotColorAlpha = 255
                  Options.FrameFocusedColorAlpha = 255
                  Options.FrameDisabledColorAlpha = 50
                  Options.FontNormalColor = clWindowText
                  Options.FontHotColor = clWindowText
                  Options.FontFocusedColor = clWindowText
                  Options.FontDisabledColor = clGrayText
                  Options.FocusedLineColor = clHighlight
                  Options.FocusedLineWidth = 0
                  Options.ShapeFillGradientAngle = 90
                  Options.ShapeCornerRadius = 10
                  Options.ShapeStyle = scgpessRect
                  Options.ScaleFrameWidth = False
                  Options.StyleColors = True
                  ContentMarginLeft = 5
                  ContentMarginRight = 5
                  ContentMarginTop = 5
                  ContentMarginBottom = 5
                  HideMaskWithEmptyText = False
                  HidePromptTextIfFocused = False
                  PromptTextColor = clNone
                  Transparent = True
                  LeftButton.Kind = scgpebCustom
                  LeftButton.Enabled = True
                  LeftButton.Visible = False
                  LeftButton.ImageIndex = -1
                  LeftButton.ImageHotIndex = -1
                  LeftButton.ImagePressedIndex = -1
                  LeftButton.RepeatClick = False
                  LeftButton.RepeatClickInterval = 200
                  LeftButton.ShowHint = False
                  LeftButton.GlyphColor = clWindowText
                  LeftButton.GlyphColorAlpha = 180
                  LeftButton.GlyphColorHotAlpha = 240
                  LeftButton.GlyphColorPressedAlpha = 150
                  LeftButton.GlyphThickness = 2
                  LeftButton.GlyphSize = 0
                  LeftButton.Width = 0
                  RightButton.Kind = scgpebCustom
                  RightButton.Enabled = True
                  RightButton.Visible = False
                  RightButton.ImageIndex = -1
                  RightButton.ImageHotIndex = -1
                  RightButton.ImagePressedIndex = -1
                  RightButton.RepeatClick = False
                  RightButton.RepeatClickInterval = 200
                  RightButton.ShowHint = False
                  RightButton.GlyphColor = clWindowText
                  RightButton.GlyphColorAlpha = 180
                  RightButton.GlyphColorHotAlpha = 240
                  RightButton.GlyphColorPressedAlpha = 150
                  RightButton.GlyphThickness = 2
                  RightButton.GlyphSize = 0
                  RightButton.Width = 0
                  CustomDraw = False
                  Text = 'edtTargetPath'
                  Align = alTop
                  Color = clBtnFace
                  Enabled = False
                  Font.Charset = DEFAULT_CHARSET
                  Font.Color = clHighlightText
                  Font.Height = -13
                  Font.Name = 'Segoe UI'
                  Font.Style = []
                  ParentFont = False
                  ReadOnly = True
                  TabOrder = 0
                  TextHint = 'fdg'
                  OnChange = edtTargetPathChange
                end
                object lblFinalTargetPath: TscLabel
                  Left = 1
                  Top = 59
                  Width = 536
                  Height = 15
                  Align = alTop
                  FluentUIOpaque = False
                  TabOrder = 2
                  DragForm = False
                  DragTopForm = True
                  GlowEffect.Enabled = False
                  GlowEffect.Color = clBtnShadow
                  GlowEffect.AlphaValue = 255
                  GlowEffect.GlowSize = 7
                  GlowEffect.Offset = 0
                  GlowEffect.Intensive = True
                  GlowEffect.StyleColors = True
                  AutoSize = True
                  Layout = tlCenter
                  VertAlignment = scvtaCenter
                  ShowEllipsis = True
                  UseFontColorToStyleColor = False
                end
              end
              object pnlLeftLabel: TscPanel
                Left = 0
                Top = 0
                Width = 84
                Height = 131
                Align = alLeft
                FluentUIOpaque = False
                TabOrder = 1
                CustomImageIndex = -1
                DragForm = False
                DragTopForm = True
                StyleKind = scpsPanel
                ShowCaption = False
                BorderStyle = scpbsNone
                WallpaperIndex = -1
                LightBorderColor = clBtnHighlight
                ShadowBorderColor = clBtnShadow
                CaptionGlowEffect.Enabled = False
                CaptionGlowEffect.Color = clBtnShadow
                CaptionGlowEffect.AlphaValue = 255
                CaptionGlowEffect.GlowSize = 7
                CaptionGlowEffect.Offset = 0
                CaptionGlowEffect.Intensive = True
                CaptionGlowEffect.StyleColors = True
                Color = clBtnFace
                Caption = 'scPanel2'
                StorePaintBuffer = False
                WordWrap = False
                object scLabel2: TscLabel
                  AlignWithMargins = True
                  Left = 6
                  Top = 2
                  Width = 69
                  Height = 17
                  Margins.Left = 6
                  Margins.Top = 10
                  Margins.Right = 12
                  Margins.Bottom = 8
                  Font.Charset = DEFAULT_CHARSET
                  Font.Color = clWindowText
                  Font.Height = -13
                  Font.Name = 'Segoe UI'
                  Font.Style = []
                  ParentFont = False
                  FluentUIOpaque = False
                  TabOrder = 0
                  DragForm = False
                  DragTopForm = True
                  GlowEffect.Enabled = False
                  GlowEffect.Color = clBtnShadow
                  GlowEffect.AlphaValue = 255
                  GlowEffect.GlowSize = 7
                  GlowEffect.Offset = 0
                  GlowEffect.Intensive = True
                  GlowEffect.StyleColors = True
                  AutoSize = True
                  UseFontColorToStyleColor = False
                  Caption = #49324#50857#51088' '#51221#51032
                end
                object scLabel3: TscLabel
                  Left = 6
                  Top = 39
                  Width = 59
                  Height = 17
                  Font.Charset = DEFAULT_CHARSET
                  Font.Color = clWindowText
                  Font.Height = -13
                  Font.Name = 'Segoe UI'
                  Font.Style = []
                  ParentFont = False
                  FluentUIOpaque = False
                  TabOrder = 1
                  DragForm = False
                  DragTopForm = True
                  GlowEffect.Enabled = False
                  GlowEffect.Color = clBtnShadow
                  GlowEffect.AlphaValue = 255
                  GlowEffect.GlowSize = 7
                  GlowEffect.Offset = 0
                  GlowEffect.Intensive = True
                  GlowEffect.StyleColors = True
                  AutoSize = True
                  UseFontColorToStyleColor = False
                  Caption = #44221#47196' '#54869#51064':'
                end
              end
            end
            object pnlBackupName: TscGPPanel
              Left = 0
              Top = 139
              Width = 622
              Height = 42
              Align = alClient
              FluentUIOpaque = False
              TabOrder = 1
              BlurBackground = False
              BlurBackgroundAmount = 5
              BackgroundStyle = gppbsColor
              ContentMarginLeft = 0
              ContentMarginRight = 0
              ContentMarginTop = 0
              ContentMarginBottom = 0
              CustomImageIndex = -1
              DragForm = False
              DragTopForm = True
              DrawTextMode = scdtmGDI
              FillGradientAngle = 90
              FillGradientBeginAlpha = 255
              FillGradientEndAlpha = 255
              FillGradientBeginColorOffset = 25
              FillGradientEndColorOffset = 25
              FrameWidth = 0
              FillColor = clBtnFace
              FillColorAlpha = 150
              FillColor2 = clNone
              FrameColor = clBtnShadow
              FrameColorAlpha = 255
              FrameRadius = 0
              ShowCaption = False
              CaptionGlowEffect.Enabled = False
              CaptionGlowEffect.Color = clBtnShadow
              CaptionGlowEffect.AlphaValue = 255
              CaptionGlowEffect.GlowSize = 7
              CaptionGlowEffect.Offset = 0
              CaptionGlowEffect.Intensive = True
              CaptionGlowEffect.StyleColors = True
              Color = clBtnFace
              Caption = 'scGPPanel1'
              TransparentBackground = True
              StorePaintBuffer = True
              Sizeable = False
              WallpaperIndex = -1
              WordWrap = False
            end
            object btnBackupStart: TButton
              AlignWithMargins = True
              Left = 3
              Top = 186
              Width = 75
              Height = 25
              Margins.Right = 200
              Anchors = [akRight, akBottom]
              Caption = #48177#50629' '#49884#51089
              TabOrder = 3
              OnClick = btnBackupStartClick
            end
          end
          object scPanel1: TscPanel
            Left = 0
            Top = 0
            Width = 622
            Height = 38
            Align = alTop
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clHighlight
            Font.Height = -15
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentFont = False
            FluentUIOpaque = False
            TabOrder = 1
            CustomImageIndex = -1
            DragForm = False
            DragTopForm = True
            StyleKind = scpsPanel
            ShowCaption = True
            BorderStyle = scpbsFlat
            WallpaperIndex = -1
            LightBorderColor = clBtnHighlight
            ShadowBorderColor = clBtnShadow
            CaptionGlowEffect.Enabled = False
            CaptionGlowEffect.Color = clBtnShadow
            CaptionGlowEffect.AlphaValue = 255
            CaptionGlowEffect.GlowSize = 7
            CaptionGlowEffect.Offset = 0
            CaptionGlowEffect.Intensive = True
            CaptionGlowEffect.StyleColors = True
            Alignment = taLeftJustify
            Color = clBtnFace
            Caption = '  3. '#49444#51221' '#54869#51064
            StorePaintBuffer = False
            WordWrap = False
          end
        end
      end
      object pnlTopHeader: TscPanel
        Left = 0
        Top = 0
        Width = 1189
        Height = 41
        Align = alTop
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -15
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 3
        CustomImageIndex = -1
        DragForm = False
        DragTopForm = True
        StyleKind = scpsPanel
        ShowCaption = True
        BorderStyle = scpbsFlat
        WallpaperIndex = -1
        LightBorderColor = clBtnHighlight
        ShadowBorderColor = clBtnShadow
        CaptionGlowEffect.Enabled = False
        CaptionGlowEffect.Color = clBtnShadow
        CaptionGlowEffect.AlphaValue = 255
        CaptionGlowEffect.GlowSize = 7
        CaptionGlowEffect.Offset = 0
        CaptionGlowEffect.Intensive = True
        CaptionGlowEffect.StyleColors = True
        Alignment = taLeftJustify
        Color = clBtnFace
        Caption = '  1. '#48177#50629#54624' '#54637#47785' '#49440#53469
        StorePaintBuffer = False
        WordWrap = False
        object lblSelectedSize: TscLabel
          Left = 472
          Top = 16
          Width = 60
          Height = 20
          FluentUIOpaque = False
          TabOrder = 0
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'scLabel1'
        end
      end
    end
    object pgResult: TscAppPagerPage
      Left = 180
      Top = 0
      Width = 1189
      Height = 786
      HorzScrollBar.Tracking = True
      VertScrollBar.Tracking = True
      BorderStyle = bsNone
      DoubleBuffered = True
      Color = clWindow
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -15
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentColor = False
      ParentDoubleBuffered = False
      ParentFont = False
      TabOrder = 3
      WallpaperIndex = -1
      CustomBackgroundImageIndex = -1
      FullUpdate = True
      FluentUIOpaque = False
      StorePaintBuffer = False
      MouseWheelSupport = False
      BackgroundStyle = scsbsFormBackground
      DesignSize = (
        1189
        786)
      object btnCancel: TButton
        Left = 2729
        Top = 1522
        Width = 75
        Height = 25
        Anchors = [akRight, akBottom]
        Caption = #48177#50629' '#51473#51648
        TabOrder = 0
        OnClick = btnBackupStartClick
      end
      object pnlBackupResult: TPanel
        Left = 0
        Top = 489
        Width = 1189
        Height = 297
        Align = alClient
        BevelOuter = bvNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        TabOrder = 1
        ExplicitTop = 496
        ExplicitHeight = 290
        object lblResultFileCount: TLabel
          Left = 24
          Top = 23
          Width = 102
          Height = 17
          Caption = 'lblResultFileCount'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblResultFailCount: TLabel
          Left = 24
          Top = 46
          Width = 102
          Height = 17
          Caption = 'lblResultFailCount'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblResultTotalSize: TLabel
          Left = 24
          Top = 69
          Width = 100
          Height = 17
          Caption = 'lblResultTotalSize'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblResultTime: TLabel
          Left = 24
          Top = 115
          Width = 77
          Height = 17
          Caption = 'lblResultTime'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblResultAvgSpeed: TLabel
          Left = 24
          Top = 92
          Width = 108
          Height = 17
          Caption = 'lblResultAvgSpeed'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblFinalStatus: TLabel
          Left = 388
          Top = 286
          Width = 92
          Height = 21
          Caption = 'lblFinalStatus'
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -16
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
        end
        object lblSummary: TscLabel
          Left = 24
          Top = 160
          Width = 68
          Height = 17
          FluentUIOpaque = False
          TabOrder = 0
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblSummary'
        end
        object lblETA: TscLabel
          Left = 24
          Top = 192
          Width = 35
          Height = 17
          FluentUIOpaque = False
          TabOrder = 1
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblETA'
        end
      end
      object scGPPanel1: TscGPPanel
        Left = 0
        Top = 0
        Width = 1189
        Height = 65
        Align = alTop
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -19
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 2
        BlurBackground = False
        BlurBackgroundAmount = 5
        BackgroundStyle = gppbsColor
        ContentMarginLeft = 0
        ContentMarginRight = 0
        ContentMarginTop = 0
        ContentMarginBottom = 0
        CustomImageIndex = -1
        DragForm = False
        DragTopForm = True
        DrawTextMode = scdtmGDI
        FillGradientAngle = 90
        FillGradientBeginAlpha = 255
        FillGradientEndAlpha = 255
        FillGradientBeginColorOffset = 25
        FillGradientEndColorOffset = 25
        FrameWidth = 0
        FillColor = clBtnFace
        FillColorAlpha = 150
        FillColor2 = clNone
        FrameColor = clBtnShadow
        FrameColorAlpha = 255
        FrameRadius = 0
        ShowCaption = True
        CaptionGlowEffect.Enabled = False
        CaptionGlowEffect.Color = clBtnShadow
        CaptionGlowEffect.AlphaValue = 255
        CaptionGlowEffect.GlowSize = 7
        CaptionGlowEffect.Offset = 0
        CaptionGlowEffect.Intensive = True
        CaptionGlowEffect.StyleColors = True
        Color = clBtnFace
        Caption = #48177#50629' '#51473#51077#45768#45796'...'
        TransparentBackground = True
        StorePaintBuffer = True
        Sizeable = False
        WallpaperIndex = -1
        WordWrap = False
      end
      object pnkProgressBoard: TPanel
        Left = 0
        Top = 65
        Width = 1189
        Height = 176
        Align = alTop
        BevelOuter = bvNone
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -15
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        TabOrder = 3
        ExplicitTop = 59
        object lblSourcePath: TscLabel
          Left = 27
          Top = 72
          Width = 77
          Height = 15
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 0
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblSourcePath'
        end
        object lblTargetPath: TscLabel
          Left = 27
          Top = 93
          Width = 74
          Height = 15
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 1
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblTargetPath'
        end
      end
      object rbExit: TscCheckBox
        Left = 719
        Top = 653
        Width = 132
        Height = 35
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 4
        TabStop = True
        CustomCheckedImageIndex = -1
        CustomCheckedImageHotIndex = -1
        CustomCheckedImagePressedIndex = -1
        CustomCheckedImageDisabledIndex = -1
        CustomUnCheckedImageIndex = -1
        CustomUnCheckedImageHotIndex = -1
        CustomUnCheckedImagePressedIndex = -1
        CustomUnCheckedImageDisabledIndex = -1
        CustomGrayedImageIndex = -1
        CustomGrayedImageHotIndex = -1
        CustomGrayedImagePressedIndex = -1
        CustomGrayedImageDisabledIndex = -1
        UseFontColorToStyleColor = False
        Animation = False
        Caption = #54532#47196#44536#47016' '#51333#47308
        CanFocused = True
        Spacing = 1
        Layout = blGlyphLeft
        ImageIndex = -1
        GlowEffect.Enabled = False
        GlowEffect.Color = clHighlight
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        GlowEffect.HotColor = clNone
        GlowEffect.PressedColor = clNone
        GlowEffect.FocusedColor = clNone
        GlowEffect.PressedGlowSize = 7
        GlowEffect.PressedAlphaValue = 255
        GlowEffect.States = [scsHot, scsPressed, scsFocused]
        ImageGlow = True
        Checked = False
        ShowFocusRect = True
      end
      object rbPowerOff: TscCheckBox
        Left = 719
        Top = 595
        Width = 100
        Height = 35
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 5
        TabStop = True
        CustomCheckedImageIndex = -1
        CustomCheckedImageHotIndex = -1
        CustomCheckedImagePressedIndex = -1
        CustomCheckedImageDisabledIndex = -1
        CustomUnCheckedImageIndex = -1
        CustomUnCheckedImageHotIndex = -1
        CustomUnCheckedImagePressedIndex = -1
        CustomUnCheckedImageDisabledIndex = -1
        CustomGrayedImageIndex = -1
        CustomGrayedImageHotIndex = -1
        CustomGrayedImagePressedIndex = -1
        CustomGrayedImageDisabledIndex = -1
        UseFontColorToStyleColor = False
        Animation = False
        Caption = #49884#49828#53596' '#51333#47308
        CanFocused = True
        Spacing = 1
        Layout = blGlyphLeft
        ImageIndex = -1
        GlowEffect.Enabled = False
        GlowEffect.Color = clHighlight
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        GlowEffect.HotColor = clNone
        GlowEffect.PressedColor = clNone
        GlowEffect.FocusedColor = clNone
        GlowEffect.PressedGlowSize = 7
        GlowEffect.PressedAlphaValue = 255
        GlowEffect.States = [scsHot, scsPressed, scsFocused]
        ImageGlow = True
        Checked = False
        ShowFocusRect = True
      end
      object rbReBoot: TscCheckBox
        Left = 719
        Top = 625
        Width = 157
        Height = 35
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        FluentUIOpaque = False
        TabOrder = 6
        TabStop = True
        CustomCheckedImageIndex = -1
        CustomCheckedImageHotIndex = -1
        CustomCheckedImagePressedIndex = -1
        CustomCheckedImageDisabledIndex = -1
        CustomUnCheckedImageIndex = -1
        CustomUnCheckedImageHotIndex = -1
        CustomUnCheckedImagePressedIndex = -1
        CustomUnCheckedImageDisabledIndex = -1
        CustomGrayedImageIndex = -1
        CustomGrayedImageHotIndex = -1
        CustomGrayedImagePressedIndex = -1
        CustomGrayedImageDisabledIndex = -1
        UseFontColorToStyleColor = False
        Animation = False
        Caption = #49884#49828#53596' '#51116#49884#51089
        CanFocused = True
        Spacing = 1
        Layout = blGlyphLeft
        ImageIndex = -1
        GlowEffect.Enabled = False
        GlowEffect.Color = clHighlight
        GlowEffect.AlphaValue = 255
        GlowEffect.GlowSize = 7
        GlowEffect.Offset = 0
        GlowEffect.Intensive = True
        GlowEffect.StyleColors = True
        GlowEffect.HotColor = clNone
        GlowEffect.PressedColor = clNone
        GlowEffect.FocusedColor = clNone
        GlowEffect.PressedGlowSize = 7
        GlowEffect.PressedAlphaValue = 255
        GlowEffect.States = [scsHot, scsPressed, scsFocused]
        ImageGlow = True
        Checked = False
        ShowFocusRect = True
      end
      object Panel4: TPanel
        Left = 0
        Top = 241
        Width = 1189
        Height = 248
        Align = alTop
        TabOrder = 7
        object pbTotal: TscGPProgressBar
          Left = 27
          Top = 125
          Width = 792
          Height = 6
          FluentUIOpaque = False
          TabOrder = 0
          Vertical = False
          AnimationMode = False
          Active = False
          TransparentBackground = True
          FrameAlpha = 125
          ProgressAlpha = 255
          FrameColor = clBtnShadow
          ProgressColor = clHighlight
          MinValue = 0
          MaxValue = 100
          Value = 5
        end
        object lblPercent: TscLabel
          Left = 27
          Top = 92
          Width = 86
          Height = 28
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clChocolate
          Font.Height = -20
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 1
          StyleElements = [seClient, seBorder]
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblPercent'
        end
        object lblCopySpeed: TscLabel
          Left = 27
          Top = 135
          Width = 93
          Height = 20
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 2
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblCopySpeed'
        end
        object lblRemainTime: TscLabel
          Left = 156
          Top = 135
          Width = 100
          Height = 20
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -15
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 3
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblRemainTime'
        end
        object btnCancelBackup: TButton
          Left = 728
          Top = 94
          Width = 75
          Height = 25
          Caption = #48177#50629' '#52712#49548
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          TabOrder = 4
          OnClick = btnCancelBackupClick
        end
        object pbFile: TscGPProgressBar
          Left = 28
          Top = 65
          Width = 792
          Height = 6
          FluentUIOpaque = False
          TabOrder = 5
          Vertical = False
          AnimationMode = False
          Active = False
          TransparentBackground = True
          FrameAlpha = 125
          ProgressAlpha = 255
          FrameColor = clBtnShadow
          ProgressColor = clHighlight
          MinValue = 0
          MaxValue = 100
          Value = 5
        end
        object lblCurrentFile: TscLabel
          Left = 27
          Top = 33
          Width = 76
          Height = 17
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          FluentUIOpaque = False
          TabOrder = 6
          DragForm = False
          DragTopForm = True
          GlowEffect.Enabled = False
          GlowEffect.Color = clBtnShadow
          GlowEffect.AlphaValue = 255
          GlowEffect.GlowSize = 7
          GlowEffect.Offset = 0
          GlowEffect.Intensive = True
          GlowEffect.StyleColors = True
          AutoSize = True
          UseFontColorToStyleColor = False
          Caption = 'lblCurrentFile'
        end
      end
    end
  end
  object tmGuard: TTimer
    OnTimer = tmGuardTimer
    Left = 208
    Top = 1200
  end
  object pmVST: TPopupMenu
    Left = 136
    Top = 1184
    object miOpen: TMenuItem
      Caption = #50676#44592
    end
    object miCopyPath: TMenuItem
      Caption = #53456#49353#44592#50640#49436' '#50676#44592
    end
    object miOpenExplorer: TMenuItem
      Caption = '-'
    end
    object miProperties: TMenuItem
      Caption = #44221#47196' '#48373#49324
    end
    object N2: TMenuItem
      Caption = #49325#51228
    end
    object N3: TMenuItem
      Caption = '-'
    end
    object N1: TMenuItem
      Caption = #49549#49457
    end
  end
  object ilShell: TImageList
    ColorDepth = cd32Bit
    DrawingStyle = dsTransparent
    Left = 120
    Top = 424
  end
  object SelectFolderDialog1: TRzSelectFolderDialog
    Title = #49828#52884' '#51228#50808' '#54260#45908#47484' '#49440#53469#54616#49464#50836
    BaseFolder.Pidl = {
      002F00000014001F50E04FD020EA3A6910A2D808002B30309D19002F443A5C00
      0000000000000000000000000000000000000000}
    Left = 92
    Top = 504
  end
  object tmrProgress: TTimer
    Interval = 200
    OnTimer = tmrProgressTimer
    Left = 112
    Top = 360
  end
end
