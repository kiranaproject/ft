unit Ft.Dialogs;

{$mode objfpc}{$H+}

interface

uses
  ctypes, SysUtils, Classes, Math, Types,
  Floria.Image.Core, Floria.Canvas.Agg, Floria.Font,
  Floria.SVG.DOM, Floria.SVG.Parser, Floria.SVG.Rasterizer,
  Ft.Widget, Ft.Widget.Buttons, Ft.Widget.TextInputs, Ft.Widget.Texts,
  Ft.Widget.Containers, Ft.Widget.Splitters, Ft.Widget.TreeViews,
  Ft.Widget.Tables, Ft.Widget.IconViews, Ft.Widget.Selectors, Ft.Widget.PathBars,
  Ft.Widget.Layouts, Ft.Widget.Images, Ft.Widget.TextAreas,
  Ft.Window, Ft.Theme, Ft.Icons;

type
  TFtMessageDialogSeverity = (
    ftmdCustom = 0,
    ftmdInfo = 1,
    ftmdWarning = 2,
    ftmdError = 3,
    ftmdQuestion = 4,
    ftmdSuccess = 5
  );

  TFtMessageDialogButtons = (
    ftmbOk = 0,
    ftmbOkCancel = 1,
    ftmbYesNo = 2,
    ftmbYesNoCancel = 3,
    ftmbRetryCancel = 4,
    ftmbCustom = 5
  );

  TFtCustomDialogButton = record
    Text: string;
    ModalResult: Integer;
    IsDefault: Boolean;
    IsDestructive: Boolean;
  end;

  { TFtMessageDialog — customizable alert, confirmation, and prompt dialog }
  TFtMessageDialog = class
  private
    FWindow:               TFtWindow;
    FDialogType:           TFtMessageDialogSeverity;
    FButtonsType:          TFtMessageDialogButtons;
    FTitle:                string;
    FInstruction:          string;
    FMessage:              string;
    FDetails:              string;
    FVerificationText:     string;
    FVerificationChecked:  Boolean;
    FCustomIconSvg:        string;
    FButtons:              array of TFtCustomDialogButton;
    FDefaultResult:        Integer;
    FCancelResult:         Integer;

    { UI Components }
    FRootVBox:             TFtVBox;
    FContentHBox:          TFtHBox;
    FIconWidget:           TFtImage;
    FTextVBox:             TFtVBox;
    FInstructionLabel:     TFtLabel;
    FMessageLabel:         TFtLabel;
    FBtnToggleDetails:     TFtButton;
    FDetailsTextArea:      TFtTextArea;
    FDetailsExpanded:      Boolean;
    FFooterHBox:           TFtHBox;
    FVerificationCheckBox: TFtCheckBox;

    procedure BuildUI();
    procedure SetupDefaultButtons();
    function GetEffectiveTitle(): string;
    function GetDialogIconSvg(): string;

    class procedure CbButtonClick(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbToggleDetails(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbVerificationToggle(Sender: Pointer; Checked: cint32; UserData: Pointer); cdecl; static;
    class procedure CbWindowKey(AWindow: Pointer; AKeySym: Cardinal; AIsDown: Integer; AUserData: Pointer); cdecl; static;
  public
    constructor Create(const ATitle, AInstruction, AMessage: string;
      ADialogType: TFtMessageDialogSeverity = ftmdInfo;
      AButtons: TFtMessageDialogButtons = ftmbOk);
    destructor Destroy(); override;

    procedure AddButton(const ACaption: string; AModalResult: Integer;
      AIsDefault: Boolean = False; AIsDestructive: Boolean = False);
    procedure ClearButtons();

    function ShowModal(): Integer;

    property Title: string read FTitle write FTitle;
    property Instruction: string read FInstruction write FInstruction;
    property Message: string read FMessage write FMessage;
    property Details: string read FDetails write FDetails;
    property VerificationText: string read FVerificationText write FVerificationText;
    property VerificationChecked: Boolean read FVerificationChecked write FVerificationChecked;
    property CustomIconSvg: string read FCustomIconSvg write FCustomIconSvg;
    property DialogType: TFtMessageDialogSeverity read FDialogType write FDialogType;
    property ButtonsType: TFtMessageDialogButtons read FButtonsType write FButtonsType;
    property DefaultResult: Integer read FDefaultResult write FDefaultResult;
    property CancelResult: Integer read FCancelResult write FCancelResult;
    property Window: TFtWindow read FWindow;
  end;

  TFtDialogType = (
    fdtOpenFile = 0,
    fdtSaveFile = 1,
    fdtSelectFolder = 2
  );

  TFtDialogViewMode = (
    ftdvmList = 0,
    ftdvmGrid = 1
  );

  { TFtFileDialog — main file picker window }
  TFtFileDialog = class
  private
    FWindow:          TFtWindow;
    FDialogType:      TFtDialogType;
    FCurrentDir:      string;
    FSelectedPath:    string;
    FFilter:          string;
    FDefaultName:     string;
    FShowHiddenFiles: Boolean;
    FViewMode:        TFtDialogViewMode;

    { Layout containers }
    FRightVBox:    TFtVBox;
    FNavHBox:      TFtHBox;
    FNameHBox:     TFtHBox;
    FBottomHBox:   TFtHBox;

    { Navigation header }
    FBtnBack:      TFtButton;
    FBtnForward:   TFtButton;
    FBtnUp:        TFtButton;
    FBtnHome:      TFtButton;
    FPathBar:      TFtPathBar;
    FBtnNewFolder: TFtButton;
    FBtnHidden:    TFtButton;
    FBtnViewMode:  TFtButton;
    FSearchEntry:  TFtTextInput;
    FSearchFilter: string;

    { Content area }
    FSplitter:    TFtSplitter;
    FPlacesTree:  TFtTreeView;
    FFileTable:   TFtTable;
    FIconView:    TFtIconView;
    FSortCol:     Integer;
    FSortDesc:    Boolean;

    { Bottom bar }
    FLabelName:      TFtLabel;
    FEntryName:      TFtTextInput;
    FLabelType:      TFtLabel;
    FCmbFilter:      TFtComboBox;
    FFilterPatterns: TStringList;
    FActiveFilterIdx: Integer;
    FStatusLabel:    TFtLabel;
    FBtnAction:      TFtButton;
    FBtnCancel:      TFtButton;

    { History }
    FHistory:   TStringList;
    FHistoryPos: Integer;

    { Deferred navigation — set inside table callbacks, processed in Execute loop }
    FPendingNavigate: string;

    { Cached icon bitmaps }
    FIconCache:       TStringList;
    FIconHome:        TFloriaImage;
    FIconDesktop:     TFloriaImage;
    FIconDocuments:   TFloriaImage;
    FIconDownloads:   TFloriaImage;
    FIconPictures:    TFloriaImage;
    FIconMusic:       TFloriaImage;
    FIconDrive:       TFloriaImage;
    FIconVideos:      TFloriaImage;
    FIconTrash:       TFloriaImage;
    FIconBookmark:    TFloriaImage;

    procedure InitIcons();
    procedure FreeIcons();
    function GetCachedIcon(const AIconName: string; ASize: Integer): TFloriaImage;
    procedure ParseFilters();
    function MatchesActiveFilter(const AFileName: string): Boolean;
    procedure UpdateSortIndicators();

    procedure PopulatePlaces();
    procedure RefreshList();
    procedure GoForward();
    procedure GoUp();
    procedure CreateNewFolder();
    procedure CommitSelection();
    procedure SetViewMode(AMode: TFtDialogViewMode);
    procedure UpdateViewModeButton();
    procedure ToggleSearch();
    procedure UpdateNavButtons();
    procedure UpdateToolbarIcons();
    procedure UpdateLayout();
    procedure OnWindowResize(Sender: TObject; NewWidth, NewHeight: Integer);
    procedure HandleSplitterChange(Sender: TObject; Position: Double);

    { Callbacks - static cdecl wrappers }
    class procedure CbBtnBack(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbBtnForward(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbBtnUp(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbBtnHome(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbSearchChange(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl; static;
    class procedure CbBtnNewFolder(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbBtnHidden(Sender: Pointer; Toggled: cint32; UserData: Pointer); cdecl; static;
    class procedure CbBtnViewMode(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbFilterChange(Sender: Pointer; SelectedIndex: cint32; Text: PChar; UserData: Pointer); cdecl; static;
    class procedure CbPathBarNavigate(Sender: Pointer; const APath: PChar; UserData: Pointer); cdecl; static;
    class procedure CbPlaceSelect(Sender: Pointer; Node: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbFileSelect(Sender: Pointer; RowIndex: Integer; UserData: Pointer); cdecl; static;
    class procedure CbIconSelect(Sender: Pointer; ItemIndex: Integer; UserData: Pointer); cdecl; static;
    class procedure CbIconActivate(Sender: Pointer; ItemIndex: Integer; UserData: Pointer); cdecl; static;
    class procedure CbBtnAction(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbBtnCancel(Sender: Pointer; UserData: Pointer); cdecl; static;
    class procedure CbEntrySubmit(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl; static;
    class procedure CbWindowKey(Sender: Pointer; KeySym: Cardinal; IsDown: cint32; UserData: Pointer); cdecl; static;
    procedure HandleColumnClick(Sender: TObject; ColumnIndex: Integer);
    procedure HandleFileDoubleClick(Sender: TObject; RowIndex: Integer);
  public
    constructor Create(ADialogType: TFtDialogType);
    destructor Destroy(); override;

    procedure BuildUI();
    procedure NavigateTo(const APath: string);
    procedure GoBack();
    procedure GoHome();
    function Execute(): Boolean;

    property DialogType:      TFtDialogType read FDialogType write FDialogType;
    property Directory:       string read FCurrentDir write FCurrentDir;
    property DefaultName:     string read FDefaultName write FDefaultName;
    property Filter:          string read FFilter write FFilter;
    property ShowHiddenFiles: Boolean read FShowHiddenFiles write FShowHiddenFiles;
    property ViewMode:        TFtDialogViewMode read FViewMode write SetViewMode;
    property SelectedPath:    string read FSelectedPath;
    property Window:          TFtWindow read FWindow;
    property PlacesTree:      TFtTreeView read FPlacesTree;
    property FileTable:       TFtTable read FFileTable;
    property IconView:        TFtIconView read FIconView;
    property PathBar:         TFtPathBar read FPathBar;
    property EntryName:       TFtTextInput read FEntryName;
    property SearchEntry:     TFtTextInput read FSearchEntry;
    property FilterCombo:     TFtComboBox read FCmbFilter;
  end;

  { Convenience subclasses }
  TFtOpenFileDialog = class(TFtFileDialog)
  public
    constructor Create();
  end;

  TFtSaveFileDialog = class(TFtFileDialog)
  public
    constructor Create();
  end;

  TFtSelectFolderDialog = class(TFtFileDialog)
  public
    constructor Create();
  end;

{ Convenience one-shot functions }
function FtDialogOpenFile(const ATitle: string; const ADir: string = '';
  const AFilter: string = ''): string;
function FtDialogSaveFile(const ATitle: string; const ADir: string = '';
  const ADefaultName: string = ''; const AFilter: string = ''): string;
function FtDialogSelectFolder(const ATitle: string; const ADir: string = ''): string;

{ Message Dialog one-shot functions }
function FtShowMessage(const AMessage: string; const ATitle: string = ''): Integer;
function FtShowInfo(const ATitle, AInstruction, AMessage: string): Integer;
function FtShowWarning(const ATitle, AInstruction, AMessage: string): Integer;
function FtShowError(const ATitle, AInstruction, AMessage: string; const ADetails: string = ''): Integer;
function FtConfirm(const ATitle, AInstruction, AMessage: string): Boolean;
function FtConfirmWithVerification(const ATitle, AInstruction, AMessage, AVerificationText: string;
  var AVerificationChecked: Boolean): Boolean;

implementation

{ ───────────────────────────── Helpers ───────────────────────────────────── }

const
  DIALOG_W = 920;
  DIALOG_H = 580;
  MARGIN_X = 12;

type
  TFileEntry = record
    Name:     string;
    IsDir:    Boolean;
    Size:     Int64;
    ModTime:  TDateTime;
    TypeDesc: string;
    IconName: string;
  end;

function FormatFileSize(ABytes: Int64): string;
const
  KB = 1024;
  MB = 1024 * KB;
  GB = 1024 * MB;
begin
  if ABytes < 0 then
    Result := '--'
  else if ABytes < KB then
    Result := Format('%d B', [ABytes])
  else if ABytes < MB then
    Result := Format('%.1f KB', [ABytes / KB])
  else if ABytes < GB then
    Result := Format('%.1f MB', [ABytes / MB])
  else
    Result := Format('%.2f GB', [ABytes / GB]);
end;

function FormatFileTime(ADate: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd hh:nn', ADate);
end;

procedure ResolveFileTypeMeta(const AFileName: string; AIsDir: Boolean;
  out AIconName, ATypeDesc: string);
var
  ext: string;
begin
  if AIsDir then
  begin
    AIconName := 'folder';
    ATypeDesc := 'Folder';
    Exit;
  end;

  ext := LowerCase(ExtractFileExt(AFileName));
  if (ext <> '') and (ext[1] = '.') then
    Delete(ext, 1, 1);

  if (ext = 'png') or (ext = 'jpg') or (ext = 'jpeg') or (ext = 'bmp') or
     (ext = 'svg') or (ext = 'gif') or (ext = 'webp') or (ext = 'ico') or
     (ext = 'tiff') or (ext = 'tif') or (ext = 'avif') or (ext = 'heic') then
  begin
    AIconName := 'file-image';
    if ext = 'png' then ATypeDesc := 'PNG Image'
    else if (ext = 'jpg') or (ext = 'jpeg') then ATypeDesc := 'JPEG Image'
    else if ext = 'svg' then ATypeDesc := 'SVG Vector Image'
    else if ext = 'webp' then ATypeDesc := 'WebP Image'
    else if ext = 'gif' then ATypeDesc := 'GIF Image'
    else ATypeDesc := 'Image File';
  end
  else if ext = 'pdf' then
  begin
    AIconName := 'file-pdf';
    ATypeDesc := 'PDF Document';
  end
  else if (ext = 'txt') or (ext = 'md') or (ext = 'markdown') or (ext = 'rst') or
          (ext = 'log') or (ext = 'nfo') or (ext = 'tex') then
  begin
    AIconName := 'file-text';
    if (ext = 'md') or (ext = 'markdown') then ATypeDesc := 'Markdown Document'
    else ATypeDesc := 'Plain Text';
  end
  else if (ext = 'doc') or (ext = 'docx') or (ext = 'odt') or (ext = 'rtf') or (ext = 'pages') then
  begin
    AIconName := 'file-document';
    ATypeDesc := 'Word Document';
  end
  else if (ext = 'xls') or (ext = 'xlsx') or (ext = 'ods') or (ext = 'csv') or (ext = 'tsv') then
  begin
    AIconName := 'file-spreadsheet';
    ATypeDesc := 'Spreadsheet';
  end
  else if (ext = 'ppt') or (ext = 'pptx') or (ext = 'odp') or (ext = 'key') then
  begin
    AIconName := 'file-presentation';
    ATypeDesc := 'Presentation';
  end
  else if (ext = 'pas') or (ext = 'pp') or (ext = 'inc') or (ext = 'lpr') or
          (ext = 'c') or (ext = 'h') or (ext = 'cpp') or (ext = 'hpp') or
          (ext = 'rs') or (ext = 'go') or (ext = 'py') or (ext = 'java') or
          (ext = 'js') or (ext = 'ts') or (ext = 'tsx') or (ext = 'jsx') or
          (ext = 'html') or (ext = 'htm') or (ext = 'css') or (ext = 'xml') or
          (ext = 'json') or (ext = 'yaml') or (ext = 'yml') or (ext = 'toml') or
          (ext = 'sql') or (ext = 'ftml') or (ext = 'lua') or (ext = 'rb') then
  begin
    AIconName := 'file-code';
    if (ext = 'pas') or (ext = 'pp') or (ext = 'inc') then ATypeDesc := 'Pascal Source'
    else if (ext = 'c') or (ext = 'h') then ATypeDesc := 'C Source'
    else if (ext = 'cpp') or (ext = 'hpp') then ATypeDesc := 'C++ Source'
    else if ext = 'py' then ATypeDesc := 'Python Script'
    else if ext = 'ftml' then ATypeDesc := 'Floria Markup'
    else if ext = 'json' then ATypeDesc := 'JSON Document'
    else if (ext = 'html') or (ext = 'htm') then ATypeDesc := 'HTML Document'
    else if ext = 'css' then ATypeDesc := 'CSS Stylesheet'
    else if ext = 'xml' then ATypeDesc := 'XML Document'
    else ATypeDesc := 'Source Code';
  end
  else if (ext = 'mp3') or (ext = 'wav') or (ext = 'flac') or (ext = 'ogg') or
          (ext = 'm4a') or (ext = 'aac') or (ext = 'opus') then
  begin
    AIconName := 'file-audio';
    ATypeDesc := 'Audio Track';
  end
  else if (ext = 'mp4') or (ext = 'mkv') or (ext = 'avi') or (ext = 'mov') or
          (ext = 'wmv') or (ext = 'flv') or (ext = 'webm') or (ext = 'm4v') then
  begin
    AIconName := 'file-video';
    ATypeDesc := 'Video Clip';
  end
  else if (ext = 'zip') or (ext = 'tar') or (ext = 'gz') or (ext = 'bz2') or
          (ext = 'xz') or (ext = '7z') or (ext = 'rar') or (ext = 'zst') or (ext = 'tgz') then
  begin
    AIconName := 'file-archive';
    ATypeDesc := 'Archive';
  end
  else if (ext = 'deb') or (ext = 'rpm') or (ext = 'apk') or (ext = 'flatpak') or
          (ext = 'snap') or (ext = 'pkg') or (ext = 'msi') then
  begin
    AIconName := 'file-package';
    ATypeDesc := 'Software Package';
  end
  else if (ext = 'sh') or (ext = 'bash') or (ext = 'zsh') then
  begin
    AIconName := 'file-executable';
    ATypeDesc := 'Shell Script';
  end
  else if (ext = 'exe') or (ext = 'bin') or (ext = 'elf') or (ext = 'appimage') then
  begin
    AIconName := 'file-executable';
    ATypeDesc := 'Executable Program';
  end
  else if (ext = 'ttf') or (ext = 'otf') or (ext = 'woff') or (ext = 'woff2') then
  begin
    AIconName := 'file-font';
    ATypeDesc := 'Font File';
  end
  else if (ext = 'iso') or (ext = 'img') or (ext = 'dmg') or (ext = 'qcow2') or (ext = 'vdi') then
  begin
    AIconName := 'file-disk-image';
    ATypeDesc := 'Disk Image';
  end
  else
  begin
    AIconName := 'file';
    if ext = 'so' then
      ATypeDesc := 'Shared Library'
    else
      ATypeDesc := 'File';
  end;
end;

{ ───────────────────────────── SVG Icons ────────────────────────────────── }

function GetNavBackSvg(ADark: Boolean): string;
begin
  Result := FtGetIconSvg('nav-back', ADark);
end;

function GetNavForwardSvg(ADark: Boolean): string;
begin
  Result := FtGetIconSvg('nav-forward', ADark);
end;

function GetNavUpSvg(ADark: Boolean): string;
begin
  Result := FtGetIconSvg('nav-up', ADark);
end;

function GetNewFolderSvg(ADark: Boolean): string;
begin
  Result := FtGetIconSvg('new-folder', ADark);
end;

function GetHiddenSvg(ADark: Boolean): string;
begin
  Result := FtGetIconSvg('hidden', ADark);
end;

function SvgToImage(const ASvg: string; AW, AH: Integer): TFloriaImage;
var
  doc: TSVGDocument;
begin
  Result := nil;
  if ASvg = '' then Exit;
  try
    doc := TSVGParser.ParseString(ASvg);
    if Assigned(doc) then
    begin
      try
        Result := TFloriaSVGRenderer.RenderToImage(doc, AW, AH, True);
      finally
        doc.Free();
      end;
    end;
  except
    Result := nil;
  end;
end;

{ ─────────────────────── TFtFileDialog ─────────────────────────────────── }

procedure TFtFileDialog.InitIcons();
var
  isDark: Boolean;
begin
  isDark := FtGetDarkMode();
  if FIconCache = nil then
  begin
    FIconCache := TStringList.Create();
    FIconCache.Sorted := True;
    FIconCache.Duplicates := dupIgnore;
  end;
  FIconHome        := FtGetIconBitmap('outline-home', 16, 16, isDark);
  FIconDesktop     := FtGetIconBitmap('outline-desktop', 16, 16, isDark);
  FIconDocuments   := FtGetIconBitmap('outline-documents', 16, 16, isDark);
  FIconDownloads   := FtGetIconBitmap('outline-downloads', 16, 16, isDark);
  FIconPictures    := FtGetIconBitmap('outline-pictures', 16, 16, isDark);
  FIconMusic       := FtGetIconBitmap('outline-music', 16, 16, isDark);
  FIconDrive       := FtGetIconBitmap('outline-drive', 16, 16, isDark);
  FIconVideos      := FtGetIconBitmap('outline-videos', 16, 16, isDark);
  FIconTrash       := FtGetIconBitmap('outline-trash', 16, 16, isDark);
  FIconBookmark    := FtGetIconBitmap('outline-bookmark', 16, 16, isDark);
end;

procedure TFtFileDialog.FreeIcons();
var
  i: Integer;
begin
  if Assigned(FIconCache) then
  begin
    for i := 0 to FIconCache.Count - 1 do
      if Assigned(FIconCache.Objects[i]) then
        TFloriaImage(FIconCache.Objects[i]).Free();
    FreeAndNil(FIconCache);
  end;
  if Assigned(FIconHome) then FreeAndNil(FIconHome);
  if Assigned(FIconDesktop) then FreeAndNil(FIconDesktop);
  if Assigned(FIconDocuments) then FreeAndNil(FIconDocuments);
  if Assigned(FIconDownloads) then FreeAndNil(FIconDownloads);
  if Assigned(FIconPictures) then FreeAndNil(FIconPictures);
  if Assigned(FIconMusic) then FreeAndNil(FIconMusic);
  if Assigned(FIconDrive) then FreeAndNil(FIconDrive);
  if Assigned(FIconVideos) then FreeAndNil(FIconVideos);
  if Assigned(FIconTrash) then FreeAndNil(FIconTrash);
  if Assigned(FIconBookmark) then FreeAndNil(FIconBookmark);
end;

function TFtFileDialog.GetCachedIcon(const AIconName: string; ASize: Integer): TFloriaImage;
var
  key: string;
  idx: Integer;
  bmp: TFloriaImage;
begin
  if FIconCache = nil then
  begin
    FIconCache := TStringList.Create();
    FIconCache.Sorted := True;
    FIconCache.Duplicates := dupIgnore;
  end;

  key := Format('%s@%d', [AIconName, ASize]);
  idx := FIconCache.IndexOf(key);
  if idx >= 0 then
    Exit(TFloriaImage(FIconCache.Objects[idx]));

  bmp := FtGetIconBitmap(AIconName, ASize, ASize, FtGetDarkMode());
  if bmp = nil then
    bmp := FtGetIconBitmap('file', ASize, ASize, FtGetDarkMode());

  FIconCache.AddObject(key, bmp);
  Result := bmp;
end;

procedure TFtFileDialog.ParseFilters();
var
  raw, seg, pat, labelPart: string;
  parts: TStringList;
  i, openP, closeP: Integer;
  hasAllFiles: Boolean;
begin
  if not Assigned(FFilterPatterns) then
    FFilterPatterns := TStringList.Create()
  else
    FFilterPatterns.Clear();

  if Assigned(FCmbFilter) then
    FCmbFilter.Clear();

  raw := Trim(FFilter);
  if raw = '' then
  begin
    FActiveFilterIdx := 0;
    if Assigned(FCmbFilter) then
    begin
      FCmbFilter.AddItem('All Files (*.*)');
      FFilterPatterns.Add('*.*');
    end;
    Exit;
  end;

  hasAllFiles := False;
  parts := TStringList.Create();
  try
    parts.Delimiter := '|';
    parts.StrictDelimiter := True;
    parts.DelimitedText := raw;

    for i := 0 to parts.Count - 1 do
    begin
      seg := Trim(parts[i]);
      if seg = '' then Continue;
      openP := LastDelimiter('(', seg);
      closeP := LastDelimiter(')', seg);
      if (openP > 0) and (closeP > openP) then
        pat := Trim(Copy(seg, openP + 1, closeP - openP - 1))
      else if Pos('*', seg) > 0 then
        pat := seg
      else
        pat := '*.*';

      labelPart := seg;
      if (pat = '*.*') or (pat = '*') then
        hasAllFiles := True;
      if Assigned(FCmbFilter) then
        FCmbFilter.AddItem(labelPart);
      FFilterPatterns.Add(pat);
    end;
  finally
    parts.Free();
  end;

  if FFilterPatterns.Count = 0 then
  begin
    if Assigned(FCmbFilter) then
      FCmbFilter.AddItem('All Files (*.*)');
    FFilterPatterns.Add('*.*');
  end
  else if not hasAllFiles then
  begin
    if Assigned(FCmbFilter) then
      FCmbFilter.AddItem('All Files (*.*)');
    FFilterPatterns.Add('*.*');
  end;

  FActiveFilterIdx := 0;
  if Assigned(FCmbFilter) and (FCmbFilter.GetItemCount() > 0) then
    FCmbFilter.SelectedIndex := 0;
end;

function TFtFileDialog.MatchesActiveFilter(const AFileName: string): Boolean;
var
  patStr, tok, lowerName, extPattern: string;
  i, sepPos: Integer;
begin
  Result := True;
  if not Assigned(FFilterPatterns) or (FActiveFilterIdx < 0) or
     (FActiveFilterIdx >= FFilterPatterns.Count) then
    Exit;

  patStr := Trim(FFilterPatterns[FActiveFilterIdx]);
  if (patStr = '') or (patStr = '*.*') or (patStr = '*') then
    Exit;

  lowerName := LowerCase(AFileName);
  Result := False;

  { Patterns can be separated by ';' or spaces, e.g. '*.png;*.jpg' or '*.png *.jpg' }
  patStr := StringReplace(patStr, ';', ' ', [rfReplaceAll]);
  patStr := StringReplace(patStr, ',', ' ', [rfReplaceAll]);
  while patStr <> '' do
  begin
    sepPos := Pos(' ', patStr);
    if sepPos > 0 then
    begin
      tok := Trim(Copy(patStr, 1, sepPos - 1));
      patStr := Trim(Copy(patStr, sepPos + 1, MaxInt));
    end
    else
    begin
      tok := Trim(patStr);
      patStr := '';
    end;

    if (tok = '') then Continue;
    if (tok = '*.*') or (tok = '*') then
      Exit(True);

    tok := LowerCase(tok);
    if Pos('*.', tok) = 1 then
    begin
      extPattern := Copy(tok, 2, MaxInt); { '.ext' }
      if (Length(lowerName) >= Length(extPattern)) and
         (Copy(lowerName, Length(lowerName) - Length(extPattern) + 1, Length(extPattern)) = extPattern) then
        Exit(True);
    end
    else if Copy(tok, 1, 1) = '*' then
    begin
      extPattern := Copy(tok, 2, MaxInt);
      if Pos(extPattern, lowerName) > 0 then
        Exit(True);
    end
    else if lowerName = tok then
      Exit(True);
  end;

  { Suppress unused warning if needed }
  i := 0;
  if i <> 0 then Result := False;
end;

procedure TFtFileDialog.UpdateSortIndicators();
var
  i: Integer;
begin
  if not Assigned(FFileTable) then Exit;
  for i := 0 to FFileTable.ColumnCount - 1 do
  begin
    if i = FSortCol then
    begin
      if FSortDesc then
        FFileTable.Columns[i].SortOrder := ftsoDescending
      else
        FFileTable.Columns[i].SortOrder := ftsoAscending;
    end
    else
      FFileTable.Columns[i].SortOrder := ftsoNone;
  end;
end;

constructor TFtFileDialog.Create(ADialogType: TFtDialogType);
begin
  inherited Create();
  FDialogType := ADialogType;
  FCurrentDir := GetEnvironmentVariable('HOME');
  if FCurrentDir = '' then
    FCurrentDir := '/';
  FSelectedPath := '';
  FFilter := '';
  FDefaultName := '';
  FShowHiddenFiles := False;
  FViewMode := ftdvmList;
  FSortCol := 0;
  FSortDesc := False;
  FHistory := TStringList.Create();
  FHistoryPos := -1;
  FPendingNavigate := '';
  FFilterPatterns := nil;
  FActiveFilterIdx := 0;
  FIconCache := nil;
  InitIcons();
end;

destructor TFtFileDialog.Destroy();
begin
  FreeIcons();
  if Assigned(FFilterPatterns) then
    FreeAndNil(FFilterPatterns);
  FHistory.Free();
  if Assigned(FWindow) then
    FreeAndNil(FWindow);
  inherited Destroy();
end;

procedure TFtFileDialog.BuildUI();
var
  title: string;
  actionCaption: string;
  splitterX: Integer;
  isDark: Boolean;
begin
  if Assigned(FWindow) then Exit;
  case FDialogType of
    fdtOpenFile:     begin title := 'Open File';     actionCaption := 'Open';   end;
    fdtSaveFile:     begin title := 'Save File';     actionCaption := 'Save';   end;
    fdtSelectFolder: begin title := 'Select Folder'; actionCaption := 'Select'; end;
  end;

  isDark := FtGetDarkMode();
  FWindow := FtCreateWindow(DIALOG_W, DIALOG_H, title, ftwtDialog);
  FWindow.SetWindowType(ftwtDialog);
  FWindow.OnResize := @OnWindowResize;
  FWindow.OnWindowKey := @CbWindowKey;
  FWindow.WindowUserData := Self;

  { ── Splitter between Sidebar and Right Content (matching filesama proportions) ── }
  splitterX := 190;
  FSplitter := TFtSplitter.Create(FWindow);
  FSplitter.Orientation := ftoHorizontal;
  FSplitter.SplitterPos := splitterX;
  FSplitter.SplitterSize := 4.0;
  FSplitter.MinPane1Size := 140;
  FSplitter.MinPane2Size := 420;
  FSplitter.OnPositionChange := @HandleSplitterChange;
  FSplitter.UserData := Self;

  { ── Places Sidebar (borderless full height with Computer / Devices headers) ── }
  FPlacesTree := TFtTreeView.Create(FWindow);
  FPlacesTree.DrawFrame := False;
  FPlacesTree.PaddingX := 12;
  FPlacesTree.PaddingY := 14;
  FPlacesTree.ItemHeight := 28;
  FPlacesTree.IndentWidth := 16;
  FPlacesTree.OnSelectCb := @CbPlaceSelect;
  FPlacesTree.UserData := Self;

  { ── Right Content VBox ── }
  FRightVBox := TFtVBox.Create(FWindow);
  FRightVBox.Gap := 8.0;

  { ── Row 1: Navigation & Actions toolbar (matching filesama toolbar) ── }
  FNavHBox := TFtHBox.Create(FRightVBox);
  FNavHBox.Height := 34;
  FNavHBox.FlexGrow := 0.0;
  FNavHBox.Gap := 4.0;
  FNavHBox.AlignItems := ftaiCenter;

  FBtnBack := TFtButton.Create(FNavHBox);
  FBtnBack.SetBounds(0, 0, 30, 30);
  FBtnBack.PreferredWidth := 30;
  FBtnBack.PreferredHeight := 30;
  FBtnBack.Text := '';
  FBtnBack.Hint := 'Back (Alt+Left, Backspace)';
  FBtnBack.IconPosition := ftbipOnly;
  FBtnBack.IconWidth := 16;
  FBtnBack.IconHeight := 16;
  FBtnBack.LoadIconFromSVG(GetNavBackSvg(isDark));
  FBtnBack.OnClick := @CbBtnBack;
  FBtnBack.UserData := Self;

  FBtnForward := TFtButton.Create(FNavHBox);
  FBtnForward.SetBounds(0, 0, 30, 30);
  FBtnForward.PreferredWidth := 30;
  FBtnForward.PreferredHeight := 30;
  FBtnForward.Text := '';
  FBtnForward.Hint := 'Forward (Alt+Right)';
  FBtnForward.IconPosition := ftbipOnly;
  FBtnForward.IconWidth := 16;
  FBtnForward.IconHeight := 16;
  FBtnForward.LoadIconFromSVG(GetNavForwardSvg(isDark));
  FBtnForward.OnClick := @CbBtnForward;
  FBtnForward.UserData := Self;

  FBtnUp := TFtButton.Create(FNavHBox);
  FBtnUp.SetBounds(0, 0, 30, 30);
  FBtnUp.PreferredWidth := 30;
  FBtnUp.PreferredHeight := 30;
  FBtnUp.Text := '';
  FBtnUp.Hint := 'Parent Directory (Alt+Up)';
  FBtnUp.IconPosition := ftbipOnly;
  FBtnUp.IconWidth := 16;
  FBtnUp.IconHeight := 16;
  FBtnUp.LoadIconFromSVG(GetNavUpSvg(isDark));
  FBtnUp.OnClick := @CbBtnUp;
  FBtnUp.UserData := Self;

  FBtnHome := TFtButton.Create(FNavHBox);
  FBtnHome.SetBounds(0, 0, 30, 30);
  FBtnHome.PreferredWidth := 30;
  FBtnHome.PreferredHeight := 30;
  FBtnHome.Text := '';
  FBtnHome.Hint := 'Home (Alt+Home)';
  FBtnHome.IconPosition := ftbipOnly;
  FBtnHome.IconWidth := 16;
  FBtnHome.IconHeight := 16;
  FBtnHome.LoadIconFromSVG(FtGetIconSvg('outline-home', isDark));
  FBtnHome.OnClick := @CbBtnHome;
  FBtnHome.UserData := Self;

  FPathBar := TFtPathBar.Create(FNavHBox, FCurrentDir);
  FPathBar.Height := 30;
  FPathBar.PreferredHeight := 30;
  FPathBar.FlexGrow := 1.0;
  FPathBar.RootDisplayName := 'Filesystem';
  FPathBar.OnNavigate := @CbPathBarNavigate;
  FPathBar.UserData := Self;

  FBtnNewFolder := TFtButton.Create(FNavHBox);
  FBtnNewFolder.SetBounds(0, 0, 30, 30);
  FBtnNewFolder.PreferredWidth := 30;
  FBtnNewFolder.PreferredHeight := 30;
  FBtnNewFolder.Text := '';
  FBtnNewFolder.Hint := 'New Folder (Ctrl+Shift+N)';
  FBtnNewFolder.IconPosition := ftbipOnly;
  FBtnNewFolder.IconWidth := 16;
  FBtnNewFolder.IconHeight := 16;
  FBtnNewFolder.LoadIconFromSVG(GetNewFolderSvg(isDark));
  FBtnNewFolder.OnClick := @CbBtnNewFolder;
  FBtnNewFolder.UserData := Self;

  FBtnHidden := TFtButton.Create(FNavHBox);
  FBtnHidden.SetBounds(0, 0, 30, 30);
  FBtnHidden.PreferredWidth := 30;
  FBtnHidden.PreferredHeight := 30;
  FBtnHidden.Text := '';
  FBtnHidden.Hint := 'Show Hidden Files (Ctrl+H)';
  FBtnHidden.CanToggle := True;
  FBtnHidden.Toggled := FShowHiddenFiles;
  FBtnHidden.IconPosition := ftbipOnly;
  FBtnHidden.IconWidth := 16;
  FBtnHidden.IconHeight := 16;
  FBtnHidden.LoadIconFromSVG(GetHiddenSvg(isDark));
  FBtnHidden.OnToggle := @CbBtnHidden;
  FBtnHidden.UserData := Self;

  { Single view mode toggle button matching filesama }
  FBtnViewMode := TFtButton.Create(FNavHBox);
  FBtnViewMode.SetBounds(0, 0, 30, 30);
  FBtnViewMode.PreferredWidth := 30;
  FBtnViewMode.PreferredHeight := 30;
  FBtnViewMode.Text := '';
  FBtnViewMode.IconPosition := ftbipOnly;
  FBtnViewMode.IconWidth := 16;
  FBtnViewMode.IconHeight := 16;
  FBtnViewMode.OnClick := @CbBtnViewMode;
  FBtnViewMode.UserData := Self;
  UpdateViewModeButton();

  FSearchEntry := TFtTextInput.Create(FNavHBox);
  FSearchEntry.SetBounds(0, 0, 150, 30);
  FSearchEntry.Height := 30;
  FSearchEntry.PreferredWidth := 150;
  FSearchEntry.PreferredHeight := 30;
  FSearchEntry.FlexGrow := 0.0;
  FSearchEntry.Placeholder := 'Filter...';
  FSearchEntry.Hint := 'Filter files (Ctrl+F)';
  FSearchEntry.OnChange := @CbSearchChange;
  FSearchEntry.UserData := Self;

  { ── Row 2: Borderless File Table (List View) ── }
  FFileTable := TFtTable.Create(FRightVBox);
  FFileTable.FlexGrow := 1.0;
  FFileTable.Visible := (FViewMode = ftdvmList);
  FFileTable.DrawFrame := False;
  FFileTable.HeaderHeight := 28;
  FFileTable.RowHeight := 26;
  FFileTable.AllowColumnResize := True;
  FFileTable.ZebraStriping := True;
  FFileTable.ShowGridLines := False;
  FFileTable.OnSelectCb := @CbFileSelect;
  FFileTable.UserData := Self;
  FFileTable.OnColumnClick := @HandleColumnClick;
  FFileTable.OnActivate := @HandleFileDoubleClick;

  { Columns matching filesama: Name, Size, Modified, Type }
  FFileTable.AddColumn('Name', 310, fttaLeft);
  FFileTable.AddColumn('Size', 85, fttaRight);
  FFileTable.AddColumn('Modified', 152, fttaLeft);
  FFileTable.AddColumn('Type', 135, fttaLeft);
  FFileTable.Columns[0].MinWidth := 140;
  FFileTable.Columns[1].MinWidth := 70;
  FFileTable.Columns[2].MinWidth := 120;
  FFileTable.Columns[3].MinWidth := 80;
  UpdateSortIndicators();

  { ── Row 2b: Borderless Icon / Grid View ── }
  FIconView := TFtIconView.Create(FRightVBox);
  FIconView.FlexGrow := 1.0;
  FIconView.Visible := (FViewMode = ftdvmGrid);
  FIconView.DrawFrame := False;
  FIconView.ZoomLevel := ftizNormal;
  FIconView.OnSelectCb := @CbIconSelect;
  FIconView.OnActivateCb := @CbIconActivate;
  FIconView.UserData := Self;
  FIconView.OnActivateUserData := Self;

  { ── Row 3: File Name / Save As input bar beneath file view ── }
  FNameHBox := TFtHBox.Create(FRightVBox);
  FNameHBox.Height := 30;
  FNameHBox.FlexGrow := 0.0;
  FNameHBox.Gap := 8.0;
  FNameHBox.AlignItems := ftaiCenter;

  FLabelName := TFtLabel.Create(FNameHBox);
  case FDialogType of
    fdtSaveFile:     FLabelName.Text := 'Save as:';
    fdtSelectFolder: FLabelName.Text := 'Folder:';
    else             FLabelName.Text := 'File name:';
  end;
  FLabelName.SetBounds(0, 0, 74, 24);
  FLabelName.FlexGrow := 0.0;

  FEntryName := TFtTextInput.Create(FNameHBox, FDefaultName);
  if (FDialogType = fdtSelectFolder) and (FDefaultName = '') then
    FEntryName.Text := FCurrentDir;
  FEntryName.Height := 30;
  FEntryName.FlexGrow := 1.0;
  FEntryName.OnSubmit := @CbEntrySubmit;
  FEntryName.UserData := Self;

  { ── Row 4: Bottom bar (Filter / Item Summary + Cancel / Primary Action) ── }
  FBottomHBox := TFtHBox.Create(FRightVBox);
  FBottomHBox.Height := 32;
  FBottomHBox.FlexGrow := 0.0;
  FBottomHBox.Gap := 8.0;
  FBottomHBox.AlignItems := ftaiCenter;

  FLabelType := TFtLabel.Create(FBottomHBox);
  FLabelType.Text := 'Filter:';
  FLabelType.SetBounds(0, 0, 44, 24);
  FLabelType.Visible := (Trim(FFilter) <> '');

  FCmbFilter := TFtComboBox.Create(FBottomHBox);
  FCmbFilter.SetBounds(0, 0, 210, 30);
  FCmbFilter.PreferredWidth := 210;
  FCmbFilter.PreferredHeight := 30;
  FCmbFilter.Visible := (Trim(FFilter) <> '');
  FCmbFilter.OnChange := @CbFilterChange;
  FCmbFilter.UserData := Self;
  ParseFilters();

  FStatusLabel := TFtLabel.Create(FBottomHBox);
  FStatusLabel.Text := '';
  FStatusLabel.SetBounds(0, 0, 240, 20);
  FStatusLabel.Visible := (Trim(FFilter) = '');
  if isDark then
    FStatusLabel.InlineStyle := 'color: #94a3b8; font-size: 11px;'
  else
    FStatusLabel.InlineStyle := 'color: #64748b; font-size: 11px;';

  TFtSpacer.Create(FBottomHBox).FlexGrow := 1.0;

  FBtnCancel := TFtButton.Create(FBottomHBox);
  FBtnCancel.Text := 'Cancel';
  FBtnCancel.SetBounds(0, 0, 84, 30);
  FBtnCancel.PreferredWidth := 84;
  FBtnCancel.PreferredHeight := 30;
  FBtnCancel.OnClick := @CbBtnCancel;
  FBtnCancel.UserData := Self;

  FBtnAction := TFtButton.Create(FBottomHBox);
  FBtnAction.Text := actionCaption;
  FBtnAction.SetBounds(0, 0, 90, 30);
  FBtnAction.PreferredWidth := 90;
  FBtnAction.PreferredHeight := 30;
  FBtnAction.InlineStyle := 'background-color: #2563eb; color: #ffffff; border-color: #1d4ed8; font-weight: bold;';
  FBtnAction.OnClick := @CbBtnAction;
  FBtnAction.UserData := Self;

  { Apply initial positions and layout }
  UpdateLayout();

  { Initialize navigation history with the initial directory }
  FHistory.Clear();
  FHistory.Add(FCurrentDir);
  FHistoryPos := 0;

  { Populate places sidebar and initial directory }
  PopulatePlaces();
  RefreshList();
  UpdateNavButtons();

  FWindow.InvalidateStyle();
  FWindow.Invalidate();
end;

procedure TFtFileDialog.PopulatePlaces();
var
  homeDir, bkmkFile, line, uri, bLabel, bPath, sub, dev, mnt, hexStr: string;
  compNode, devNode, node: TFtTreeNode;
  i, spacePos, codeVal, devCount: Integer;
  tf: TextFile;
  seenMounts: TStringList;

  procedure FreeAllNodeData(ANode: TFtTreeNode);
  var
    j: Integer;
  begin
    if ANode = nil then Exit;
    if Assigned(ANode.Data) then
    begin
      FreeMem(ANode.Data);
      ANode.Data := nil;
    end;
    for j := 0 to ANode.ChildCount - 1 do
      FreeAllNodeData(ANode.Children[j]);
  end;

  procedure AddPlace(AParent: TFtTreeNode; const ALabel, APath: string; AIcon: TFloriaImage);
  var
    pathBuf: PChar;
  begin
    if (APath <> homeDir) and (APath <> '/') and not DirectoryExists(APath) then
      Exit;
    node := FPlacesTree.AddNode(ALabel, AParent);
    node.Expanded := True;
    node.Icon := AIcon;
    GetMem(pathBuf, Length(APath) + 1);
    Move(Pointer(APath)^, pathBuf^, Length(APath));
    pathBuf[Length(APath)] := #0;
    node.Data := pathBuf;
  end;

  function DecodeUri(const AUri: string): string;
  var
    s: string;
    p: Integer;
  begin
    s := Trim(AUri);
    if Pos('file://localhost/', s) = 1 then
      s := Copy(s, 17, MaxInt)
    else if Pos('file://localhost', s) = 1 then
      s := Copy(s, 17, MaxInt)
    else if Pos('file:///', s) = 1 then
      s := Copy(s, 8, MaxInt)
    else if Pos('file://', s) = 1 then
      s := Copy(s, 8, MaxInt);

    Result := '';
    p := 1;
    while p <= Length(s) do
    begin
      if (s[p] = '%') and (p + 2 <= Length(s)) then
      begin
        hexStr := '$' + Copy(s, p + 1, 2);
        codeVal := StrToIntDef(hexStr, -1);
        if codeVal >= 0 then
        begin
          Result := Result + Chr(codeVal);
          Inc(p, 3);
          Continue;
        end;
      end;
      Result := Result + s[p];
      Inc(p);
    end;
  end;

  function DecodeMountEscape(const S: string): string;
  begin
    Result := StringReplace(S, '\040', ' ', [rfReplaceAll]);
    Result := StringReplace(Result, '\011', #9, [rfReplaceAll]);
    Result := StringReplace(Result, '\012', #10, [rfReplaceAll]);
    Result := StringReplace(Result, '\134', '\', [rfReplaceAll]);
  end;

begin
  if Assigned(FPlacesTree.Root) then
  begin
    for i := 0 to FPlacesTree.Root.ChildCount - 1 do
      FreeAllNodeData(FPlacesTree.Root.Children[i]);
  end;
  FPlacesTree.Clear();
  homeDir := GetEnvironmentVariable('HOME');
  if homeDir = '' then
    homeDir := '/';

  { Section 1: Computer (matching filesama sidebar) }
  compNode := FPlacesTree.AddNode('Computer');
  compNode.IsHeader := True;
  compNode.Expanded := True;

  AddPlace(compNode, 'Home',      homeDir, FIconHome);
  AddPlace(compNode, 'Desktop',   homeDir + '/Desktop', FIconDesktop);
  AddPlace(compNode, 'Documents', homeDir + '/Documents', FIconDocuments);
  AddPlace(compNode, 'Downloads', homeDir + '/Downloads', FIconDownloads);
  AddPlace(compNode, 'Pictures',  homeDir + '/Pictures', FIconPictures);
  AddPlace(compNode, 'Music',     homeDir + '/Music', FIconMusic);
  AddPlace(compNode, 'Videos',    homeDir + '/Videos', FIconVideos);
  AddPlace(compNode, 'Root',      '/', FIconDrive);
  AddPlace(compNode, 'Trash',     homeDir + '/.local/share/Trash/files', FIconTrash);

  { Bookmarks from ~/.config/gtk-3.0/bookmarks }
  bkmkFile := homeDir + '/.config/gtk-3.0/bookmarks';
  if FileExists(bkmkFile) then
  begin
    AssignFile(tf, bkmkFile);
    {$I-}
    Reset(tf);
    {$I+}
    if IOResult = 0 then
    begin
      while not Eof(tf) do
      begin
        ReadLn(tf, line);
        line := Trim(line);
        if (line = '') or (line[1] = '#') then Continue;
        if Pos('file://', line) = 1 then
        begin
          spacePos := Pos(' ', line);
          if spacePos > 0 then
          begin
            uri := Copy(line, 1, spacePos - 1);
            bLabel := Trim(Copy(line, spacePos + 1, MaxInt));
          end
          else
          begin
            uri := line;
            bLabel := '';
          end;
          bPath := DecodeUri(uri);
          if bLabel = '' then
            bLabel := ExtractFileName(bPath);
          if bLabel = '' then
            bLabel := bPath;
          if (bPath <> homeDir) and
             (bPath <> homeDir + '/Desktop') and
             (bPath <> homeDir + '/Documents') and
             (bPath <> homeDir + '/Downloads') and
             (bPath <> homeDir + '/Pictures') and
             (bPath <> homeDir + '/Music') and
             (bPath <> homeDir + '/Videos') and
             DirectoryExists(bPath) then
            AddPlace(compNode, bLabel, bPath, FIconBookmark);
        end;
      end;
      CloseFile(tf);
    end;
  end;

  { Section 2: Devices / Mounts }
  devNode := FPlacesTree.AddNode('Devices');
  devNode.IsHeader := True;
  devNode.Expanded := True;
  devCount := 0;

  seenMounts := TStringList.Create();
  try
    seenMounts.Add('/');
    if FileExists('/proc/mounts') then
    begin
      AssignFile(tf, '/proc/mounts');
      {$I-}
      Reset(tf);
      {$I+}
      if IOResult = 0 then
      begin
        while not Eof(tf) do
        begin
          ReadLn(tf, line);
          line := Trim(line);
          if line = '' then Continue;
          spacePos := Pos(' ', line);
          if spacePos = 0 then Continue;
          dev := Copy(line, 1, spacePos - 1);
          sub := Trim(Copy(line, spacePos + 1, MaxInt));
          spacePos := Pos(' ', sub);
          if spacePos = 0 then Continue;
          mnt := DecodeMountEscape(Copy(sub, 1, spacePos - 1));

          if (Pos('/media/', mnt) = 1) or
             (Pos('/run/media/', mnt) = 1) or
             (Pos('/mnt/', mnt) = 1) then
          begin
            if (seenMounts.IndexOf(mnt) < 0) and DirectoryExists(mnt) then
            begin
              seenMounts.Add(mnt);
              bLabel := ExtractFileName(mnt);
              if bLabel = '' then bLabel := mnt;
              AddPlace(devNode, bLabel, mnt, FIconDrive);
              Inc(devCount);
            end;
          end;
        end;
        CloseFile(tf);
      end;
    end;
  finally
    seenMounts.Free();
  end;

  if devCount = 0 then
    AddPlace(devNode, 'File System', '/', FIconDrive);

  FPlacesTree.RebuildVisibleNodes();
end;

procedure TFtFileDialog.RefreshList();
var
  Sr: TSearchRec;
  Dirs, Files: array of TFileEntry;
  DirCount, FileCount, r, i: Integer;
  entry: TFileEntry;
  rowIdx: Integer;

  function CompareEntries(const A, B: TFileEntry): Integer;
  begin
    case FSortCol of
      1: begin
           if A.Size < B.Size then Result := -1
           else if A.Size > B.Size then Result := 1
           else Result := CompareText(A.Name, B.Name);
         end;
      2: begin
           if A.ModTime < B.ModTime then Result := -1
           else if A.ModTime > B.ModTime then Result := 1
           else Result := CompareText(A.Name, B.Name);
         end;
      3: begin
           Result := CompareText(A.TypeDesc, B.TypeDesc);
           if Result = 0 then
             Result := CompareText(A.Name, B.Name);
         end;
      else
        Result := CompareText(A.Name, B.Name);
    end;
    if FSortDesc then
      Result := -Result;
  end;

  procedure SortEntries(var Arr: array of TFileEntry; Count: Integer);
  var
    ii, jj: Integer;
    tmp: TFileEntry;
  begin
    for ii := 0 to Count - 2 do
      for jj := 0 to Count - 2 - ii do
        if CompareEntries(Arr[jj], Arr[jj + 1]) > 0 then
        begin
          tmp := Arr[jj];
          Arr[jj] := Arr[jj + 1];
          Arr[jj + 1] := tmp;
        end;
  end;

begin
  FFileTable.Clear();
  if Assigned(FIconView) then
    FIconView.Clear();
  DirCount := 0;
  FileCount := 0;
  SetLength(Dirs, 0);
  SetLength(Files, 0);

  if not DirectoryExists(FCurrentDir) then
  begin
    if Assigned(FStatusLabel) then
      FStatusLabel.Text := '0 items';
    Exit;
  end;

  if FindFirst(IncludeTrailingPathDelimiter(FCurrentDir) + '*', faAnyFile, Sr) = 0 then
  begin
    repeat
      if (Sr.Name = '.') or (Sr.Name = '..') then
        Continue;
      if (not FShowHiddenFiles) and (Length(Sr.Name) > 0) and (Sr.Name[1] = '.') then
        Continue;
      if (FSearchFilter <> '') and (Pos(LowerCase(FSearchFilter), LowerCase(Sr.Name)) = 0) then
        Continue;

      entry.Name := Sr.Name;
      entry.IsDir := (Sr.Attr and faDirectory) <> 0;
      entry.Size := Sr.Size;
      entry.ModTime := FileDateToDateTime(Sr.Time);

      if (not entry.IsDir) and (not MatchesActiveFilter(entry.Name)) then
        Continue;

      ResolveFileTypeMeta(entry.Name, entry.IsDir, entry.IconName, entry.TypeDesc);

      if entry.IsDir then
      begin
        Inc(DirCount);
        SetLength(Dirs, DirCount);
        Dirs[DirCount - 1] := entry;
      end
      else
      begin
        Inc(FileCount);
        SetLength(Files, FileCount);
        Files[FileCount - 1] := entry;
      end;
    until FindNext(Sr) <> 0;
    FindClose(Sr);
  end;

  SortEntries(Dirs, DirCount);
  SortEntries(Files, FileCount);
  UpdateSortIndicators();

  { Insert directories first }
  for i := 0 to DirCount - 1 do
  begin
    rowIdx := FFileTable.AddRow([Dirs[i].Name, '--', FormatFileTime(Dirs[i].ModTime), Dirs[i].TypeDesc]);
    TFtTableRow(FFileTable.Rows[rowIdx]).Tag := 1;
    FFileTable.SetCellIcon(rowIdx, 0, GetCachedIcon('folder', 16));

    if Assigned(FIconView) then
    begin
      rowIdx := FIconView.AddItem(Dirs[i].Name, GetCachedIcon('folder', 48), 'folder');
      FIconView.Items[rowIdx].Tag := 1;
    end;
  end;

  { Insert files }
  for i := 0 to FileCount - 1 do
  begin
    rowIdx := FFileTable.AddRow([Files[i].Name,
      FormatFileSize(Files[i].Size),
      FormatFileTime(Files[i].ModTime),
      Files[i].TypeDesc]);
    TFtTableRow(FFileTable.Rows[rowIdx]).Tag := 0;
    FFileTable.SetCellIcon(rowIdx, 0, GetCachedIcon(Files[i].IconName, 16));

    if Assigned(FIconView) then
    begin
      rowIdx := FIconView.AddItem(Files[i].Name, GetCachedIcon(Files[i].IconName, 48), Files[i].IconName);
      FIconView.Items[rowIdx].Tag := 0;
      FIconView.Items[rowIdx].SubText := FormatFileSize(Files[i].Size);
    end;
  end;

  if Assigned(FStatusLabel) then
    FStatusLabel.Text := Format('%d items (%d folders, %d files)',
      [DirCount + FileCount, DirCount, FileCount]);

  FFileTable.Invalidate();
  if Assigned(FIconView) then
    FIconView.Invalidate();
end;

procedure TFtFileDialog.NavigateTo(const APath: string);
var
  absPath: string;
begin
  absPath := ExcludeTrailingPathDelimiter(APath);
  if absPath = '' then
    absPath := '/';

  if not DirectoryExists(absPath) then
    Exit;

  { Do not push duplicate if already at this path }
  if (FHistory.Count > 0) and (FHistoryPos >= 0) and (FHistoryPos < FHistory.Count) and
     (FHistory[FHistoryPos] = absPath) then
    Exit;

  { Prune forward history }
  while FHistory.Count > FHistoryPos + 1 do
    FHistory.Delete(FHistory.Count - 1);

  FHistory.Add(absPath);
  Inc(FHistoryPos);

  FCurrentDir := absPath;
  FPathBar.NavigateTo(absPath);
  RefreshList();
  UpdateNavButtons();

  if FDialogType = fdtSelectFolder then
    FEntryName.Text := absPath
  else
    FEntryName.Text := '';
end;

procedure TFtFileDialog.GoBack();
begin
  if FHistoryPos > 0 then
  begin
    Dec(FHistoryPos);
    FCurrentDir := FHistory[FHistoryPos];
    FPathBar.NavigateTo(FCurrentDir);
    RefreshList();
    UpdateNavButtons();
  end;
end;

procedure TFtFileDialog.GoForward();
begin
  if FHistoryPos < FHistory.Count - 1 then
  begin
    Inc(FHistoryPos);
    FCurrentDir := FHistory[FHistoryPos];
    FPathBar.NavigateTo(FCurrentDir);
    RefreshList();
    UpdateNavButtons();
  end;
end;

procedure TFtFileDialog.GoUp();
var
  parent: string;
begin
  parent := ExtractFileDir(ExcludeTrailingPathDelimiter(FCurrentDir));
  if parent <> FCurrentDir then
    NavigateTo(parent);
end;

procedure TFtFileDialog.GoHome();
var
  homeDir: string;
begin
  homeDir := GetEnvironmentVariable('HOME');
  if homeDir = '' then
    homeDir := '/';
  NavigateTo(homeDir);
end;

procedure TFtFileDialog.CreateNewFolder();
var
  basePath, candidate: string;
  suffix: Integer;
begin
  basePath := IncludeTrailingPathDelimiter(FCurrentDir) + 'New Folder';
  candidate := basePath;
  suffix := 2;
  while DirectoryExists(candidate) or FileExists(candidate) do
  begin
    candidate := basePath + ' (' + IntToStr(suffix) + ')';
    Inc(suffix);
  end;
  try
    MkDir(candidate);
    RefreshList();
  except
    { Ignore folder creation errors in protected directories }
  end;
end;

procedure TFtFileDialog.CommitSelection();
var
  selIdx: Integer;
  selName, typedName: string;
  fullPath: string;
begin
  if FDialogType = fdtSelectFolder then
  begin
    typedName := Trim(FEntryName.Text);
    if (typedName <> '') and DirectoryExists(typedName) then
      FSelectedPath := ExcludeTrailingPathDelimiter(typedName)
    else
      FSelectedPath := FCurrentDir;
    if FSelectedPath = '' then
      FSelectedPath := '/';
    FWindow.ModalResult := mrOk;
    FWindow.Hide();
    Exit;
  end;

  typedName := Trim(FEntryName.Text);
  if (FDialogType = fdtSaveFile) and (typedName <> '') then
  begin
    fullPath := IncludeTrailingPathDelimiter(FCurrentDir) + typedName;
    FSelectedPath := fullPath;
    FWindow.ModalResult := mrOk;
    FWindow.Hide();
    Exit;
  end;

  if (FViewMode = ftdvmGrid) and Assigned(FIconView) then
  begin
    selIdx := FIconView.SelectedIndex;
    if (selIdx >= 0) and (selIdx < FIconView.ItemCount) and
       (FIconView.Items[selIdx].Tag = 0) then
    begin
      selName := FIconView.Items[selIdx].Text;
      fullPath := IncludeTrailingPathDelimiter(FCurrentDir) + selName;
      FEntryName.Text := selName;
      FSelectedPath := fullPath;
      FWindow.ModalResult := mrOk;
      FWindow.Hide();
      Exit;
    end;
  end
  else
  begin
    selIdx := FFileTable.SelectedRow;
    if (selIdx >= 0) and (selIdx < FFileTable.RowCount) and
       (TFtTableRow(FFileTable.Rows[selIdx]).Tag = 0) then
    begin
      selName := FFileTable.GetCell(selIdx, 0);
      fullPath := IncludeTrailingPathDelimiter(FCurrentDir) + selName;
      FEntryName.Text := selName;
      FSelectedPath := fullPath;
      FWindow.ModalResult := mrOk;
      FWindow.Hide();
      Exit;
    end;
  end;

  if typedName <> '' then
  begin
    fullPath := IncludeTrailingPathDelimiter(FCurrentDir) + typedName;
    FSelectedPath := fullPath;
    FWindow.ModalResult := mrOk;
    FWindow.Hide();
    Exit;
  end;
end;

procedure TFtFileDialog.UpdateNavButtons();
begin
  FBtnBack.Enabled := FHistoryPos > 0;
  FBtnForward.Enabled := FHistoryPos < FHistory.Count - 1;
  FBtnUp.Enabled := ExcludeTrailingPathDelimiter(FCurrentDir) <> '/';
  FBtnBack.Invalidate();
  FBtnForward.Invalidate();
  FBtnUp.Invalidate();
end;

procedure TFtFileDialog.UpdateViewModeButton();
var
  isDark: Boolean;
begin
  if not Assigned(FBtnViewMode) then Exit;
  isDark := FtGetDarkMode();
  if FViewMode = ftdvmList then
  begin
    FBtnViewMode.LoadIconFromSVG(FtGetIconSvg('view-grid', isDark));
    FBtnViewMode.Hint := 'Grid View (Ctrl+2)';
  end
  else
  begin
    FBtnViewMode.LoadIconFromSVG(FtGetIconSvg('view-list', isDark));
    FBtnViewMode.Hint := 'List View (Ctrl+1)';
  end;
end;

procedure TFtFileDialog.UpdateToolbarIcons();
var
  isDark: Boolean;
begin
  isDark := FtGetDarkMode();
  if Assigned(FBtnBack) then FBtnBack.LoadIconFromSVG(GetNavBackSvg(isDark));
  if Assigned(FBtnForward) then FBtnForward.LoadIconFromSVG(GetNavForwardSvg(isDark));
  if Assigned(FBtnUp) then FBtnUp.LoadIconFromSVG(GetNavUpSvg(isDark));
  if Assigned(FBtnHome) then FBtnHome.LoadIconFromSVG(FtGetIconSvg('outline-home', isDark));
  if Assigned(FBtnHidden) then FBtnHidden.LoadIconFromSVG(GetHiddenSvg(isDark));
  if Assigned(FBtnNewFolder) then FBtnNewFolder.LoadIconFromSVG(GetNewFolderSvg(isDark));
  UpdateViewModeButton();

  if Assigned(FStatusLabel) then
  begin
    if isDark then
      FStatusLabel.InlineStyle := 'color: #94a3b8; font-size: 11px;'
    else
      FStatusLabel.InlineStyle := 'color: #64748b; font-size: 11px;';
  end;

  { Refresh cached place and file icons for the active theme }
  FreeIcons();
  InitIcons();
  PopulatePlaces();
  RefreshList();
  UpdateLayout();
  if Assigned(FWindow) then
    FWindow.InvalidateStyle();
end;

procedure TFtFileDialog.HandleSplitterChange(Sender: TObject; Position: Double);
begin
  UpdateLayout();
end;

procedure TFtFileDialog.UpdateLayout();
var
  W, H: Integer;
  sidebarW: Integer;
  contentX, contentW: Integer;
  isDark: Boolean;
begin
  if not Assigned(FWindow) then Exit;
  W := FWindow.Width;
  H := FWindow.Height;
  isDark := FtGetDarkMode();

  sidebarW := Round(FSplitter.SplitterPos);
  if sidebarW < 140 then sidebarW := 140;
  if sidebarW > W - 420 then sidebarW := W - 420;
  if sidebarW < 140 then sidebarW := 140;

  { 1. Left Sidebar: full-height borderless places tree matching filesama }
  FPlacesTree.X := 0;
  FPlacesTree.Y := 0;
  FPlacesTree.Width := sidebarW;
  FPlacesTree.Height := H;
  if isDark then
    FPlacesTree.InlineStyle := 'background-color: #18181b; border: none; border-radius: 0px;'
  else
    FPlacesTree.InlineStyle := 'background-color: #f6f8fa; border: none; border-radius: 0px;';

  { 2. Splitter divider between sidebar and right content }
  FSplitter.X := 0;
  FSplitter.Y := 0;
  FSplitter.Width := W;
  FSplitter.Height := H;

  { 3. Right Content Flexbox Layout }
  contentX := sidebarW + Round(FSplitter.SplitterSize) + 8;
  contentW := W - contentX - MARGIN_X;
  if contentW < 200 then contentW := 200;

  if Assigned(FRightVBox) then
  begin
    FRightVBox.SetBounds(contentX, 8, contentW, H - 18);
    FRightVBox.UpdateLayout();
  end;

  FWindow.Invalidate();
end;

procedure TFtFileDialog.OnWindowResize(Sender: TObject;
  NewWidth, NewHeight: Integer);
begin
  UpdateLayout();
end;

{ ── Class callbacks ── }

class procedure TFtFileDialog.CbBtnBack(Sender: Pointer; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).GoBack();
end;

class procedure TFtFileDialog.CbBtnForward(Sender: Pointer; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).GoForward();
end;

class procedure TFtFileDialog.CbBtnUp(Sender: Pointer; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).GoUp();
end;

class procedure TFtFileDialog.CbBtnHome(Sender: Pointer; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).GoHome();
end;

class procedure TFtFileDialog.CbBtnNewFolder(Sender: Pointer; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).CreateNewFolder();
end;

class procedure TFtFileDialog.CbBtnHidden(Sender: Pointer; Toggled: cint32;
  UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
begin
  dlg := TFtFileDialog(UserData);
  dlg.FShowHiddenFiles := (Toggled <> 0);
  dlg.RefreshList();
end;

procedure TFtFileDialog.SetViewMode(AMode: TFtDialogViewMode);
var
  selIdx: Integer;
begin
  FViewMode := AMode;
  UpdateViewModeButton();

  if Assigned(FFileTable) and Assigned(FIconView) then
  begin
    if FViewMode = ftdvmList then
    begin
      selIdx := FIconView.SelectedIndex;
      FIconView.Visible := False;
      FFileTable.Visible := True;
      if (selIdx >= 0) and (selIdx < FFileTable.RowCount) then
        FFileTable.SelectedRow := selIdx;
    end
    else
    begin
      selIdx := FFileTable.SelectedRow;
      FFileTable.Visible := False;
      FIconView.Visible := True;
      FIconView.SetFocus();
      if (selIdx >= 0) and (selIdx < FIconView.ItemCount) then
        FIconView.SelectedIndex := selIdx;
    end;
  end;

  if Assigned(FRightVBox) then
    FRightVBox.UpdateLayout();
  if Assigned(FWindow) then
    FWindow.Invalidate();
end;

class procedure TFtFileDialog.CbBtnViewMode(Sender: Pointer; UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
begin
  dlg := TFtFileDialog(UserData);
  if dlg.FViewMode = ftdvmList then
    dlg.SetViewMode(ftdvmGrid)
  else
    dlg.SetViewMode(ftdvmList);
end;

class procedure TFtFileDialog.CbFilterChange(Sender: Pointer; SelectedIndex: cint32;
  Text: PChar; UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
begin
  dlg := TFtFileDialog(UserData);
  if Assigned(dlg) then
  begin
    dlg.FActiveFilterIdx := SelectedIndex;
    dlg.RefreshList();
  end;
end;

class procedure TFtFileDialog.CbIconSelect(Sender: Pointer; ItemIndex: Integer;
  UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
  item: TFtIconViewItem;
begin
  dlg := TFtFileDialog(UserData);
  if not Assigned(dlg.FIconView) or (ItemIndex < 0) or (ItemIndex >= dlg.FIconView.ItemCount) then
    Exit;

  item := dlg.FIconView.Items[ItemIndex];
  if item.Tag = 1 then
  begin
    if dlg.FDialogType = fdtSelectFolder then
      dlg.FEntryName.Text :=
        IncludeTrailingPathDelimiter(dlg.FCurrentDir) + item.Text;
  end
  else
  begin
    if dlg.FDialogType <> fdtSelectFolder then
      dlg.FEntryName.Text := item.Text;
  end;

  dlg.FEntryName.Invalidate();
end;

class procedure TFtFileDialog.CbIconActivate(Sender: Pointer; ItemIndex: Integer;
  UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
  item: TFtIconViewItem;
  fullPath: string;
begin
  dlg := TFtFileDialog(UserData);
  if not Assigned(dlg.FIconView) or (ItemIndex < 0) or (ItemIndex >= dlg.FIconView.ItemCount) then
    Exit;

  item := dlg.FIconView.Items[ItemIndex];
  fullPath := IncludeTrailingPathDelimiter(dlg.FCurrentDir) + item.Text;

  if item.Tag = 1 then
  begin
    dlg.FPendingNavigate := fullPath;
  end
  else
  begin
    if dlg.FDialogType <> fdtSelectFolder then
    begin
      dlg.FEntryName.Text := item.Text;
      dlg.FSelectedPath := fullPath;
      dlg.FWindow.ModalResult := mrOk;
      dlg.FWindow.Hide();
    end;
  end;
end;

class procedure TFtFileDialog.CbPathBarNavigate(Sender: Pointer;
  const APath: PChar; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).FPendingNavigate := string(APath);
end;

class procedure TFtFileDialog.CbPlaceSelect(Sender: Pointer; Node: Pointer;
  UserData: Pointer); cdecl;
var
  tn: TFtTreeNode;
  path: string;
begin
  tn := TFtTreeNode(Node);
  if Assigned(tn) and (not tn.IsHeader) and Assigned(tn.Data) then
  begin
    path := string(PChar(tn.Data));
    TFtFileDialog(UserData).FPendingNavigate := path;
  end;
end;

class procedure TFtFileDialog.CbFileSelect(Sender: Pointer; RowIndex: Integer;
  UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
  selName: string;
begin
  dlg := TFtFileDialog(UserData);
  if (RowIndex < 0) or (RowIndex >= dlg.FFileTable.RowCount) then
    Exit;

  selName := dlg.FFileTable.GetCell(RowIndex, 0);

  if TFtTableRow(dlg.FFileTable.Rows[RowIndex]).Tag = 1 then
  begin
    { Directory — update name entry to show path, do not navigate yet }
    if dlg.FDialogType = fdtSelectFolder then
      dlg.FEntryName.Text :=
        IncludeTrailingPathDelimiter(dlg.FCurrentDir) + selName;
  end
  else
  begin
    { File — reflect in name entry }
    if dlg.FDialogType <> fdtSelectFolder then
      dlg.FEntryName.Text := selName;
  end;

  dlg.FEntryName.Invalidate();
end;

procedure TFtFileDialog.HandleFileDoubleClick(Sender: TObject;
  RowIndex: Integer);
var
  selName, fullPath: string;
begin
  if (RowIndex < 0) or (RowIndex >= FFileTable.RowCount) then
    Exit;

  selName := FFileTable.GetCell(RowIndex, 0);
  fullPath := IncludeTrailingPathDelimiter(FCurrentDir) + selName;

  if TFtTableRow(FFileTable.Rows[RowIndex]).Tag = 1 then
  begin
    { Folder double-clicked: navigate into directory }
    FPendingNavigate := fullPath;
  end
  else
  begin
    { File double-clicked: open/select file and commit }
    if FDialogType <> fdtSelectFolder then
    begin
      FEntryName.Text := selName;
      FSelectedPath := fullPath;
      FWindow.ModalResult := mrOk;
      FWindow.Hide();
    end;
  end;
end;

procedure TFtFileDialog.HandleColumnClick(Sender: TObject;
  ColumnIndex: Integer);
begin
  if FSortCol = ColumnIndex then
    FSortDesc := not FSortDesc
  else
  begin
    FSortCol := ColumnIndex;
    FSortDesc := False;
  end;
  RefreshList();
end;

class procedure TFtFileDialog.CbBtnAction(Sender: Pointer;
  UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).CommitSelection();
end;

class procedure TFtFileDialog.CbBtnCancel(Sender: Pointer;
  UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
begin
  dlg := TFtFileDialog(UserData);
  dlg.FSelectedPath := '';
  dlg.FWindow.ModalResult := mrCancel;
  dlg.FWindow.Hide();
end;

class procedure TFtFileDialog.CbEntrySubmit(Sender: Pointer;
  Text: PChar; UserData: Pointer); cdecl;
begin
  TFtFileDialog(UserData).CommitSelection();
end;

procedure TFtFileDialog.ToggleSearch();
begin
  if not Assigned(FSearchEntry) then Exit;
  if FSearchEntry.Focused and (FSearchEntry.Text <> '') then
  begin
    FSearchEntry.Text := '';
    FSearchFilter := '';
    RefreshList();
  end
  else
  begin
    FSearchEntry.SetFocus();
    FSearchEntry.SelectAll();
  end;
end;

class procedure TFtFileDialog.CbSearchChange(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
begin
  dlg := TFtFileDialog(UserData);
  if Assigned(dlg) then
  begin
    dlg.FSearchFilter := Trim(StrPas(Text));
    dlg.RefreshList();
  end;
end;

class procedure TFtFileDialog.CbWindowKey(Sender: Pointer; KeySym: Cardinal; IsDown: cint32; UserData: Pointer); cdecl;
var
  dlg: TFtFileDialog;
  mods: Cardinal;
  hasCtrl, hasAlt, hasShift, isEditingText: Boolean;
begin
  if IsDown = 0 then Exit;
  dlg := TFtFileDialog(UserData);
  if dlg = nil then Exit;

  mods := FtGetKeyboardModifiers();
  hasShift := (mods and FT_KEY_MOD_SHIFT) <> 0;
  hasCtrl := (mods and FT_KEY_MOD_CONTROL) <> 0;
  hasAlt := (mods and FT_KEY_MOD_ALT) <> 0;
  isEditingText := (Assigned(dlg.FWindow) and (dlg.FWindow.FocusedWidget is TFtTextInput)) or
                   (Assigned(dlg.FPathBar) and (dlg.FPathBar.Mode = ftpbmEdit));

  // Escape ($FF1B):
  // 1. If pathbar is in edit mode, revert to breadcrumbs
  // 2. If search filter is active, clear search filter
  // 3. Otherwise cancel dialog
  if KeySym = $FF1B then
  begin
    if Assigned(dlg.FPathBar) and (dlg.FPathBar.Mode = ftpbmEdit) then
    begin
      dlg.FPathBar.CancelEdit();
      Exit;
    end;
    if Assigned(dlg.FSearchEntry) and (dlg.FSearchEntry.Text <> '') then
    begin
      dlg.FSearchEntry.Text := '';
      dlg.FSearchFilter := '';
      dlg.RefreshList();
      Exit;
    end;
    dlg.FSelectedPath := '';
    dlg.FWindow.ModalResult := mrCancel;
    dlg.FWindow.Hide();
    Exit;
  end;

  // Backspace ($FF08): Return to previous directory when not editing text
  if (KeySym = $FF08) and (not hasCtrl) and (not hasAlt) and (not isEditingText) then
  begin
    dlg.GoBack();
    Exit;
  end;

  // Ctrl+Shift+N ($6E / $4E): Create New Folder
  if hasCtrl and hasShift and ((KeySym = $6E) or (KeySym = $4E)) then
  begin
    dlg.CreateNewFolder();
    Exit;
  end;

  // Ctrl+L ($6C / $4C): Toggle path bar location entry mode
  if hasCtrl and ((KeySym = $6C) or (KeySym = $4C)) then
  begin
    if Assigned(dlg.FPathBar) then
    begin
      if dlg.FPathBar.Mode = ftpbmBreadcrumbs then
        dlg.FPathBar.Mode := ftpbmEdit
      else
        dlg.FPathBar.Mode := ftpbmBreadcrumbs;
    end;
    Exit;
  end;

  // Ctrl+F ($66 / $46): Focus filter entry
  if hasCtrl and ((KeySym = $66) or (KeySym = $46)) then
  begin
    dlg.ToggleSearch();
    Exit;
  end;

  // Ctrl+H ($68 / $48): Toggle hidden files
  if hasCtrl and ((KeySym = $68) or (KeySym = $48)) then
  begin
    dlg.FShowHiddenFiles := not dlg.FShowHiddenFiles;
    if Assigned(dlg.FBtnHidden) then
      dlg.FBtnHidden.Toggled := dlg.FShowHiddenFiles;
    dlg.RefreshList();
    Exit;
  end;

  // Ctrl+1 ($31): Switch to List View
  if hasCtrl and (KeySym = $31) then
  begin
    dlg.SetViewMode(ftdvmList);
    Exit;
  end;

  // Ctrl+2 ($32): Switch to Grid View
  if hasCtrl and (KeySym = $32) then
  begin
    dlg.SetViewMode(ftdvmGrid);
    Exit;
  end;

  // Ctrl + Plus / Equal / KP_Add: Zoom In Grid View
  if hasCtrl and ((KeySym = $002B) or (KeySym = $003D) or (KeySym = $FFAB)) then
  begin
    if (dlg.FViewMode = ftdvmGrid) and Assigned(dlg.FIconView) then
    begin
      dlg.FIconView.ZoomIn();
      Exit;
    end;
  end;

  // Ctrl + Minus / KP_Subtract: Zoom Out Grid View
  if hasCtrl and ((KeySym = $002D) or (KeySym = $FFAD)) then
  begin
    if (dlg.FViewMode = ftdvmGrid) and Assigned(dlg.FIconView) then
    begin
      dlg.FIconView.ZoomOut();
      Exit;
    end;
  end;

  // Ctrl + 0: Reset Grid View Zoom
  if hasCtrl and ((KeySym = $0030) or (KeySym = $FFB0)) then
  begin
    if (dlg.FViewMode = ftdvmGrid) and Assigned(dlg.FIconView) then
    begin
      dlg.FIconView.ZoomLevel := ftizNormal;
      Exit;
    end;
  end;

  // Alt+Home ($FF50): Go Home
  if hasAlt and (KeySym = $FF50) then
  begin
    dlg.GoHome();
    Exit;
  end;

  // Alt+Up ($FF52): Go up
  if hasAlt and (KeySym = $FF52) then
  begin
    dlg.GoUp();
    Exit;
  end;

  // Alt+Left ($FF51): Go back
  if hasAlt and (KeySym = $FF51) then
  begin
    dlg.GoBack();
    Exit;
  end;

  // Alt+Right ($FF53): Go forward
  if hasAlt and (KeySym = $FF53) then
  begin
    dlg.GoForward();
    Exit;
  end;

  // F5 ($FFC2): Refresh
  if KeySym = $FFC2 then
  begin
    dlg.RefreshList();
    Exit;
  end;
end;

{ ── Execute ── }

function TFtFileDialog.Execute(): Boolean;
var
  prevModal: TFtWindow;
  lastDarkMode: Boolean;
begin
  BuildUI();
  lastDarkMode := FtGetDarkMode();
  FPendingNavigate := '';
  FWindow.SetPosition(
    (FWindow.ScreenWidth  - DIALOG_W) div 2,
    (FWindow.ScreenHeight - DIALOG_H) div 2);

  { Custom modal loop — we can't use ShowModal() because we need to
    process deferred navigations between event dispatches. }
  prevModal := GModalWindow;
  FWindow.ModalResult := mrNone;
  FWindow.IsModal := True;
  GModalWindow := FWindow;
  FWindow.Show();
  FWindow.BringToFront();
  while (FWindow.ModalResult = mrNone) and FWindow.Visible do
  begin
    if Assigned(GProcessEventsProc) then
      GProcessEventsProc();

    if FtGetDarkMode() <> lastDarkMode then
    begin
      lastDarkMode := FtGetDarkMode();
      UpdateToolbarIcons();
    end;

    { Process deferred directory navigation }
    if FPendingNavigate <> '' then
    begin
      NavigateTo(FPendingNavigate);
      FPendingNavigate := '';
    end;

    Sleep(5);
  end;
  FWindow.IsModal := False;
  GModalWindow := prevModal;
  if Assigned(prevModal) then
    prevModal.BringToFront()
  else if Assigned(GActiveWindow) and (GActiveWindow <> FWindow) then
    GActiveWindow.BringToFront();

  Result := (FWindow.ModalResult = mrOk) and (FSelectedPath <> '');
end;

{ ── Subclasses ── }

constructor TFtOpenFileDialog.Create();
begin
  inherited Create(fdtOpenFile);
end;

constructor TFtSaveFileDialog.Create();
begin
  inherited Create(fdtSaveFile);
end;

constructor TFtSelectFolderDialog.Create();
begin
  inherited Create(fdtSelectFolder);
end;

{ ── Convenience functions ── }

function FtDialogOpenFile(const ATitle: string; const ADir: string;
  const AFilter: string): string;
var
  dlg: TFtOpenFileDialog;
begin
  Result := '';
  dlg := TFtOpenFileDialog.Create();
  try
    if ADir <> '' then
      dlg.Directory := ADir;
    dlg.Filter := AFilter;
    if dlg.Execute() then
      Result := dlg.SelectedPath;
  finally
    dlg.Free();
  end;
end;

function FtDialogSaveFile(const ATitle: string; const ADir: string;
  const ADefaultName: string; const AFilter: string): string;
var
  dlg: TFtSaveFileDialog;
begin
  Result := '';
  dlg := TFtSaveFileDialog.Create();
  try
    if ADir <> '' then
      dlg.Directory := ADir;
    dlg.DefaultName := ADefaultName;
    dlg.Filter := AFilter;
    if dlg.Execute() then
      Result := dlg.SelectedPath;
  finally
    dlg.Free();
  end;
end;

function FtDialogSelectFolder(const ATitle: string;
  const ADir: string): string;
var
  dlg: TFtSelectFolderDialog;
begin
  Result := '';
  dlg := TFtSelectFolderDialog.Create();
  try
    if ADir <> '' then
      dlg.Directory := ADir;
    if dlg.Execute() then
      Result := dlg.SelectedPath;
  finally
    dlg.Free();
  end;
end;

{ ─────────────────────── TFtMessageDialog ────────────────────────────────── }

constructor TFtMessageDialog.Create(const ATitle, AInstruction, AMessage: string;
  ADialogType: TFtMessageDialogSeverity = ftmdInfo;
  AButtons: TFtMessageDialogButtons = ftmbOk);
begin
  inherited Create();
  FTitle := ATitle;
  FInstruction := AInstruction;
  FMessage := AMessage;
  FDialogType := ADialogType;
  FButtonsType := AButtons;
  FDetails := '';
  FVerificationText := '';
  FVerificationChecked := False;
  FCustomIconSvg := '';
  FWindow := nil;
  FDefaultResult := mrOk;
  FCancelResult := mrCancel;
  FDetailsExpanded := False;
  SetLength(FButtons, 0);
  SetupDefaultButtons();
end;

destructor TFtMessageDialog.Destroy();
begin
  if Assigned(FWindow) then
  begin
    FWindow.Free();
    FWindow := nil;
  end;
  SetLength(FButtons, 0);
  inherited Destroy();
end;

procedure TFtMessageDialog.ClearButtons();
begin
  SetLength(FButtons, 0);
  FButtonsType := ftmbCustom;
end;

procedure TFtMessageDialog.AddButton(const ACaption: string; AModalResult: Integer;
  AIsDefault: Boolean = False; AIsDestructive: Boolean = False);
var
  idx: Integer;
begin
  idx := Length(FButtons);
  SetLength(FButtons, idx + 1);
  FButtons[idx].Text := ACaption;
  FButtons[idx].ModalResult := AModalResult;
  FButtons[idx].IsDefault := AIsDefault;
  FButtons[idx].IsDestructive := AIsDestructive;
  if AIsDefault then
    FDefaultResult := AModalResult;
end;

procedure TFtMessageDialog.SetupDefaultButtons();
begin
  if Length(FButtons) > 0 then Exit;

  case FButtonsType of
    ftmbOk:
      begin
        AddButton('OK', mrOk, True, False);
        FDefaultResult := mrOk;
        FCancelResult := mrOk;
      end;
    ftmbOkCancel:
      begin
        AddButton('Cancel', mrCancel, False, False);
        AddButton('OK', mrOk, True, False);
        FDefaultResult := mrOk;
        FCancelResult := mrCancel;
      end;
    ftmbYesNo:
      begin
        AddButton('No', mrNo, False, False);
        AddButton('Yes', mrYes, True, False);
        FDefaultResult := mrYes;
        FCancelResult := mrNo;
      end;
    ftmbYesNoCancel:
      begin
        AddButton('Cancel', mrCancel, False, False);
        AddButton('No', mrNo, False, False);
        AddButton('Yes', mrYes, True, False);
        FDefaultResult := mrYes;
        FCancelResult := mrCancel;
      end;
    ftmbRetryCancel:
      begin
        AddButton('Cancel', mrCancel, False, False);
        AddButton('Retry', mrRetry, True, False);
        FDefaultResult := mrRetry;
        FCancelResult := mrCancel;
      end;
  end;
end;

function TFtMessageDialog.GetEffectiveTitle(): string;
begin
  if FTitle <> '' then
    Exit(FTitle);
  case FDialogType of
    ftmdInfo: Result := 'Information';
    ftmdWarning:     Result := 'Warning';
    ftmdError:       Result := 'Error';
    ftmdQuestion:    Result := 'Question';
    ftmdSuccess:     Result := 'Success';
    else            Result := 'Notice';
  end;
end;

function TFtMessageDialog.GetDialogIconSvg(): string;
begin
  if FCustomIconSvg <> '' then
    Exit(FCustomIconSvg);
  case FDialogType of
    ftmdInfo: Result := FtGetIconSvg('dialog-info');
    ftmdWarning:     Result := FtGetIconSvg('dialog-warning');
    ftmdError:       Result := FtGetIconSvg('dialog-error');
    ftmdQuestion:    Result := FtGetIconSvg('dialog-question');
    ftmdSuccess:     Result := FtGetIconSvg('dialog-success');
    else            Result := '';
  end;
end;

class procedure TFtMessageDialog.CbButtonClick(Sender: Pointer; UserData: Pointer); cdecl;
var
  dlg: TFtMessageDialog;
  btn: TFtButton;
begin
  dlg := TFtMessageDialog(UserData);
  btn := TFtButton(Sender);
  if Assigned(dlg) and Assigned(btn) and Assigned(dlg.FWindow) then
  begin
    dlg.FWindow.ModalResult := btn.Tag;
    dlg.FWindow.Hide();
  end;
end;

class procedure TFtMessageDialog.CbToggleDetails(Sender: Pointer; UserData: Pointer); cdecl;
var
  dlg: TFtMessageDialog;
  newH: Integer;
begin
  dlg := TFtMessageDialog(UserData);
  if not Assigned(dlg) or not Assigned(dlg.FWindow) then Exit;
  dlg.FDetailsExpanded := not dlg.FDetailsExpanded;
  if Assigned(dlg.FDetailsTextArea) then
    dlg.FDetailsTextArea.Visible := dlg.FDetailsExpanded;
  if dlg.FDetailsExpanded then
  begin
    if Assigned(dlg.FBtnToggleDetails) then
      dlg.FBtnToggleDetails.Text := 'Details ▲';
    newH := dlg.FWindow.Height + 140;
  end
  else
  begin
    if Assigned(dlg.FBtnToggleDetails) then
      dlg.FBtnToggleDetails.Text := 'Details ▼';
    newH := dlg.FWindow.Height - 140;
  end;
  dlg.FWindow.Resize(dlg.FWindow.Width, newH);
  dlg.FWindow.UpdateLayout();
  dlg.FWindow.Invalidate();
end;

class procedure TFtMessageDialog.CbVerificationToggle(Sender: Pointer; Checked: cint32; UserData: Pointer); cdecl;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog(UserData);
  if Assigned(dlg) then
    dlg.FVerificationChecked := (Checked <> 0);
end;

class procedure TFtMessageDialog.CbWindowKey(AWindow: Pointer; AKeySym: Cardinal; AIsDown: Integer; AUserData: Pointer); cdecl;
var
  dlg: TFtMessageDialog;
begin
  if AIsDown = 0 then Exit;
  dlg := TFtMessageDialog(AUserData);
  if not Assigned(dlg) or not Assigned(dlg.FWindow) then Exit;

  // Return / Enter (XK_Return: $FF0D=65293, XK_KP_Enter: $FF8D=65421)
  if (AKeySym = 65293) or (AKeySym = 65421) then
  begin
    dlg.FWindow.ModalResult := dlg.FDefaultResult;
    dlg.FWindow.Hide();
  end
  // Escape (XK_Escape: $FF1B=65307)
  else if (AKeySym = 65307) then
  begin
    dlg.FWindow.ModalResult := dlg.FCancelResult;
    dlg.FWindow.Hide();
  end;
end;

procedure TFtMessageDialog.BuildUI();
var
  dlgW, dlgH: Integer;
  contentW, textColW: Integer;
  sysFont, fntInst, fntMsg: TFtFont;
  instLines, msgLines: TFtTextLineArray;
  instH, msgH, textH, contentH: Integer;
  verificationH, detailsH, buttonsH: Integer;
  svgIcon: string;
  btn: TFtButton;
  i: Integer;
  posX, posY: Integer;
  btnW: Integer;
  measurer: TFtLabel;
  detailsHBox: TFtHBox;
begin
  if Assigned(FWindow) then Exit;

  SetupDefaultButtons();

  dlgW := 480;
  contentW := dlgW - 40;
  textColW := contentW - 48 - 16; { 48px icon + 16px gap }

  sysFont := FtGetSystemFont();
  if not Assigned(sysFont) then
    sysFont := FtFontManager().GetFont('sans-serif,10');

  instH := 0;
  msgH := 0;
  measurer := TFtLabel.Create(nil);
  try
    measurer.WordWrap := True;
    if FInstruction <> '' then
    begin
      fntInst := FtFontManager().GetFont(sysFont.FamilyName + ',' + IntToStr(Round(sysFont.Size * 1.15)) + ',bold');
      if not Assigned(fntInst) then fntInst := sysFont;
      measurer.Text := FInstruction;
      instLines := measurer.BuildLines(fntInst, textColW);
      instH := Length(instLines) * Round(fntInst.Size * 1.35) + 6;
      if instH < Round(fntInst.Size * 1.35) then instH := Round(fntInst.Size * 1.35) + 6;
    end;

    if FMessage <> '' then
    begin
      fntMsg := sysFont;
      measurer.Text := FMessage;
      msgLines := measurer.BuildLines(fntMsg, textColW);
      msgH := Length(msgLines) * Round(fntMsg.Size * 1.35) + 6;
      if msgH < Round(fntMsg.Size * 1.35) then msgH := Round(fntMsg.Size * 1.35) + 6;
    end;
  finally
    measurer.Free();
  end;

  textH := instH + msgH;
  if (FInstruction <> '') and (FMessage <> '') then
    textH := textH + 6;
  contentH := Max(48, textH);

  verificationH := 0;
  if FVerificationText <> '' then
    verificationH := 26 + 12;

  detailsH := 0;
  if FDetails <> '' then
    detailsH := 28 + 10;

  buttonsH := 32 + 16;
  dlgH := 40 + contentH + detailsH + verificationH + buttonsH;
  if dlgH < 170 then dlgH := 170;

  FWindow := FtCreateWindow(dlgW, dlgH, GetEffectiveTitle(), ftwtDialog);
  FWindow.OnWindowKey := @CbWindowKey;
  FWindow.WindowUserData := Self;

  FRootVBox := TFtVBox.Create(FWindow);
  FRootVBox.SetBounds(0, 0, dlgW, dlgH);
  FRootVBox.SetPadding(20.0, 20.0);
  FRootVBox.Gap := 14.0;
  FWindow.RootLayout := FRootVBox;

  FContentHBox := TFtHBox.Create(FRootVBox);
  FContentHBox.AlignItems := ftaiStart;
  FContentHBox.Gap := 16.0;

  svgIcon := GetDialogIconSvg();
  if svgIcon <> '' then
  begin
    FIconWidget := TFtImage.Create(FContentHBox, 0, 0, 48, 48);
    FIconWidget.LoadSVGFromString(svgIcon);
    FIconWidget.PreferredWidth := 48;
    FIconWidget.PreferredHeight := 48;
    FIconWidget.FlexShrink := 0.0;
  end;

  FTextVBox := TFtVBox.Create(FContentHBox);
  FTextVBox.FlexGrow := 1.0;
  FTextVBox.Gap := 6.0;

  if FInstruction <> '' then
  begin
    FInstructionLabel := TFtLabel.Create(FTextVBox);
    FInstructionLabel.WordWrap := True;
    FInstructionLabel.Text := FInstruction;
    FInstructionLabel.FontDesc := sysFont.FamilyName + ',' + IntToStr(Round(sysFont.Size * 1.15)) + ',bold';
    FInstructionLabel.PreferredHeight := instH;
  end;

  if FMessage <> '' then
  begin
    FMessageLabel := TFtLabel.Create(FTextVBox);
    FMessageLabel.WordWrap := True;
    FMessageLabel.Text := FMessage;
    if FInstruction <> '' then
      FMessageLabel.InlineStyle := 'color: #64748b;'
    else
      FMessageLabel.InlineStyle := '';
    FMessageLabel.PreferredHeight := msgH;
  end;

  if FDetails <> '' then
  begin
    detailsHBox := TFtHBox.Create(FRootVBox);
    detailsHBox.PreferredHeight := 28;
    detailsHBox.AlignItems := ftaiCenter;

    FBtnToggleDetails := TFtButton.Create(detailsHBox);
    FBtnToggleDetails.Text := 'Details ▼';
    FBtnToggleDetails.SetBounds(0, 0, 96, 26);
    FBtnToggleDetails.PreferredWidth := 96;
    FBtnToggleDetails.PreferredHeight := 26;
    FBtnToggleDetails.InlineStyle := 'font-size: 11px;';
    FBtnToggleDetails.OnClick := @CbToggleDetails;
    FBtnToggleDetails.UserData := Self;

    FDetailsTextArea := TFtTextArea.Create(FRootVBox);
    FDetailsTextArea.Text := FDetails;
    FDetailsTextArea.ReadOnly := True;
    FDetailsTextArea.Visible := False;
    FDetailsTextArea.SetBounds(0, 0, contentW, 110);
    FDetailsTextArea.PreferredHeight := 110;
    FDetailsTextArea.InlineStyle := 'font-family: monospace; font-size: 11px;';
  end;

  FFooterHBox := TFtHBox.Create(FRootVBox);
  FFooterHBox.AlignItems := ftaiCenter;
  FFooterHBox.Gap := 10.0;

  if FVerificationText <> '' then
  begin
    FVerificationCheckBox := TFtCheckBox.Create(FFooterHBox);
    FVerificationCheckBox.Text := FVerificationText;
    FVerificationCheckBox.Checked := FVerificationChecked;
    FVerificationCheckBox.OnChange := @CbVerificationToggle;
    FVerificationCheckBox.UserData := Self;
  end;

  TFtSpacer.Create(FFooterHBox).FlexGrow := 1.0;

  for i := 0 to High(FButtons) do
  begin
    btn := TFtButton.Create(FFooterHBox);
    btn.Text := FButtons[i].Text;
    btn.Tag := FButtons[i].ModalResult;
    btn.OnClick := @CbButtonClick;
    btn.UserData := Self;
    btn.PreferredHeight := 32;
    btnW := Max(80, Round(btn.GetPreferredWidth() + 20));
    btn.SetBounds(0, 0, btnW, 32);
    btn.PreferredWidth := btnW;
    if FButtons[i].IsDefault then
      btn.InlineStyle := 'background-color: #2563eb; color: #ffffff; border-color: #1d4ed8; font-weight: bold;'
    else if FButtons[i].IsDestructive then
      btn.InlineStyle := 'background-color: #ef4444; color: #ffffff; border-color: #dc2626; font-weight: bold;';
  end;

  if Assigned(GActiveWindow) and (GActiveWindow <> FWindow) and (GActiveWindow.Width > 0) then
  begin
    posX := GActiveWindow.X + (GActiveWindow.Width - dlgW) div 2;
    posY := GActiveWindow.Y + (GActiveWindow.Height - dlgH) div 2;
  end
  else
  begin
    posX := (FWindow.ScreenWidth - dlgW) div 2;
    posY := (FWindow.ScreenHeight - dlgH) div 2;
  end;
  if posX < 10 then posX := 10;
  if posY < 30 then posY := 30;
  FWindow.SetPosition(posX, posY);
  FWindow.UpdateLayout();
end;

function TFtMessageDialog.ShowModal(): Integer;
begin
  BuildUI();
  FWindow.ShowModal();
  if Assigned(FVerificationCheckBox) then
    FVerificationChecked := FVerificationCheckBox.Checked;
  Result := FWindow.ModalResult;
  if (Result = mrCancel) and (FCancelResult <> mrNone) then
    Result := FCancelResult;
end;

function FtShowMessage(const AMessage: string; const ATitle: string = ''): Integer;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create(ATitle, '', AMessage, ftmdInfo, ftmbOk);
  try
    Result := dlg.ShowModal();
  finally
    dlg.Free();
  end;
end;

function FtShowInfo(const ATitle, AInstruction, AMessage: string): Integer;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create(ATitle, AInstruction, AMessage, ftmdInfo, ftmbOk);
  try
    Result := dlg.ShowModal();
  finally
    dlg.Free();
  end;
end;

function FtShowWarning(const ATitle, AInstruction, AMessage: string): Integer;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create(ATitle, AInstruction, AMessage, ftmdWarning, ftmbOk);
  try
    Result := dlg.ShowModal();
  finally
    dlg.Free();
  end;
end;

function FtShowError(const ATitle, AInstruction, AMessage: string; const ADetails: string = ''): Integer;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create(ATitle, AInstruction, AMessage, ftmdError, ftmbOk);
  try
    dlg.Details := ADetails;
    Result := dlg.ShowModal();
  finally
    dlg.Free();
  end;
end;

function FtConfirm(const ATitle, AInstruction, AMessage: string): Boolean;
var
  dlg: TFtMessageDialog;
begin
  dlg := TFtMessageDialog.Create(ATitle, AInstruction, AMessage, ftmdQuestion, ftmbYesNo);
  try
    Result := (dlg.ShowModal() = mrYes);
  finally
    dlg.Free();
  end;
end;

function FtConfirmWithVerification(const ATitle, AInstruction, AMessage, AVerificationText: string;
  var AVerificationChecked: Boolean): Boolean;
var
  dlg: TFtMessageDialog;
  res: Integer;
begin
  dlg := TFtMessageDialog.Create(ATitle, AInstruction, AMessage, ftmdQuestion, ftmbYesNo);
  try
    dlg.VerificationText := AVerificationText;
    dlg.VerificationChecked := AVerificationChecked;
    res := dlg.ShowModal();
    AVerificationChecked := dlg.VerificationChecked;
    Result := (res = mrYes);
  finally
    dlg.Free();
  end;
end;

end.
