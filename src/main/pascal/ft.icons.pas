unit Ft.Icons;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes,
  Floria.Image.Core, Floria.SVG.DOM, Floria.SVG.Parser, Floria.SVG.Rasterizer;

{ ── Extensible Icon Manager & Theming System ── }

type
  TFtIconItem = class
  public
    Name: string;
    SvgLight: string;
    SvgDark: string;
    ResLight: string;
    ResDark: string;
    constructor Create(const AName, ASvgLight, ASvgDark: string;
                       const AResLight: string = ''; const AResDark: string = '');
  end;

  TFtIconManager = class
  private
    FCurrentTheme: string;
    FIcons: TStringList;
    FMonochromeLightColor: string;
    FMonochromeDarkColor: string;
    class function LoadSvgFromResource(const AResName: string): string;
    procedure RegisterResourceIcon(const AName, AResLight: string; const AResDark: string = '');
    procedure RegisterWithWhiteResource(const AName, AResLight: string);
    procedure RegisterDefaults();
  public
    constructor Create();
    destructor Destroy(); override;

    { Retrieve SVG markup — lazily reads RCDATA resources and adapts monochrome strokes in dark mode }
    function GetIconSvg(const AName: string; ADarkMode: Boolean = False): string;

    { Render icon SVG directly to a TFloriaImage bitmap at requested dimensions }
    function GetIconBitmap(const AName: string; AW: Integer = 16; AH: Integer = 16; ADarkMode: Boolean = False): TFloriaImage;

    { Register or override an icon for icon-theming support }
    procedure RegisterIcon(const AName, ASvgLight: string; const ASvgDark: string = '');
    function HasIcon(const AName: string): Boolean;

    { Customize palette for monochrome outline icons }
    procedure SetMonochromeColors(const ALightColor, ADarkColor: string);
    property MonochromeLightColor: string read FMonochromeLightColor write FMonochromeLightColor;
    property MonochromeDarkColor: string read FMonochromeDarkColor write FMonochromeDarkColor;
    property CurrentTheme: string read FCurrentTheme write FCurrentTheme;
  end;

{ Global singleton and convenience helpers }
function FtIconManager(): TFtIconManager;
function FtGetIconSvg(const AName: string; ADarkMode: Boolean = False): string;
function FtGetIconBitmap(const AName: string; AW: Integer = 16; AH: Integer = 16; ADarkMode: Boolean = False): TFloriaImage;
procedure FtRegisterIcon(const AName, ASvgLight: string; const ASvgDark: string = '');

implementation

{$R ft_icons.res}

var
  GIconManager: TFtIconManager = nil;

{ TFtIconItem }

constructor TFtIconItem.Create(const AName, ASvgLight, ASvgDark: string;
  const AResLight: string = ''; const AResDark: string = '');
begin
  inherited Create();
  Name := AName;
  SvgLight := ASvgLight;
  SvgDark := ASvgDark;
  ResLight := AResLight;
  ResDark := AResDark;
end;

{ TFtIconManager }

constructor TFtIconManager.Create();
begin
  inherited Create();
  FCurrentTheme := 'default';
  FIcons := TStringList.Create();
  FIcons.Sorted := True;
  FIcons.Duplicates := dupIgnore;
  FMonochromeLightColor := '#64748b';
  FMonochromeDarkColor  := '#cbd5e1';
  RegisterDefaults();
end;

destructor TFtIconManager.Destroy();
var
  i: Integer;
begin
  if Assigned(FIcons) then
  begin
    for i := 0 to FIcons.Count - 1 do
      FIcons.Objects[i].Free();
    FreeAndNil(FIcons);
  end;
  inherited Destroy();
end;

class function TFtIconManager.LoadSvgFromResource(const AResName: string): string;
var
  resHandle: TFPResourceHandle;
  stream: TResourceStream;
begin
  Result := '';
  if AResName = '' then Exit;

  resHandle := System.FindResource(HInstance, AResName, RT_RCDATA);
  if PtrInt(resHandle) = 0 then Exit;

  stream := TResourceStream.Create(HInstance, AResName, RT_RCDATA);
  try
    if stream.Size > 0 then
    begin
      SetLength(Result, stream.Size);
      stream.ReadBuffer(Result[1], stream.Size);
    end;
  finally
    stream.Free();
  end;
end;

procedure TFtIconManager.RegisterResourceIcon(const AName, AResLight: string; const AResDark: string = '');
var
  lowerName: string;
  idx: Integer;
  item: TFtIconItem;
begin
  lowerName := LowerCase(Trim(AName));
  if lowerName = '' then Exit;

  idx := FIcons.IndexOf(lowerName);
  if idx >= 0 then
  begin
    item := TFtIconItem(FIcons.Objects[idx]);
    item.SvgLight := '';
    item.SvgDark := '';
    item.ResLight := AResLight;
    item.ResDark := AResDark;
  end
  else
  begin
    item := TFtIconItem.Create(lowerName, '', '', AResLight, AResDark);
    FIcons.AddObject(lowerName, item);
  end;
end;

procedure TFtIconManager.RegisterWithWhiteResource(const AName, AResLight: string);
begin
  RegisterResourceIcon(AName, AResLight);
  RegisterResourceIcon(AName + '-white', AResLight + '_WHITE');
end;

procedure TFtIconManager.RegisterIcon(const AName, ASvgLight: string; const ASvgDark: string = '');
var
  lowerName: string;
  idx: Integer;
  item: TFtIconItem;
begin
  lowerName := LowerCase(Trim(AName));
  if lowerName = '' then Exit;

  idx := FIcons.IndexOf(lowerName);
  if idx >= 0 then
  begin
    item := TFtIconItem(FIcons.Objects[idx]);
    item.SvgLight := ASvgLight;
    item.ResLight := '';
    item.SvgDark := ASvgDark;
    item.ResDark := '';
  end
  else
  begin
    item := TFtIconItem.Create(lowerName, ASvgLight, ASvgDark);
    FIcons.AddObject(lowerName, item);
  end;
end;

function TFtIconManager.HasIcon(const AName: string): Boolean;
var
  lowerName: string;
begin
  lowerName := LowerCase(Trim(AName));
  if FIcons.IndexOf(lowerName) >= 0 then
    Exit(True);
  if (Length(lowerName) > 6) and (Copy(lowerName, Length(lowerName) - 5, 6) = '-white') then
    Exit(HasIcon(Copy(lowerName, 1, Length(lowerName) - 6)));
  Result := False;
end;

procedure TFtIconManager.SetMonochromeColors(const ALightColor, ADarkColor: string);
begin
  if ALightColor <> '' then FMonochromeLightColor := ALightColor;
  if ADarkColor <> '' then FMonochromeDarkColor := ADarkColor;
end;

function TFtIconManager.GetIconSvg(const AName: string; ADarkMode: Boolean = False): string;
var
  lowerName, baseSvg: string;
  idx: Integer;
  item: TFtIconItem;
begin
  Result := '';
  lowerName := LowerCase(Trim(AName));
  idx := FIcons.IndexOf(lowerName);
  if idx < 0 then
  begin
    if (Length(lowerName) > 6) and (Copy(lowerName, Length(lowerName) - 5, 6) = '-white') then
    begin
      baseSvg := GetIconSvg(Copy(lowerName, 1, Length(lowerName) - 6), False);
      if baseSvg <> '' then
      begin
        Result := StringReplace(baseSvg, FMonochromeLightColor, '#ffffff', [rfReplaceAll, rfIgnoreCase]);
        if FMonochromeLightColor <> '#64748b' then
          Result := StringReplace(Result, '#64748b', '#ffffff', [rfReplaceAll, rfIgnoreCase]);
      end;
    end;
    Exit;
  end;

  item := TFtIconItem(FIcons.Objects[idx]);
  if (item.SvgLight = '') and (item.ResLight <> '') then
    item.SvgLight := LoadSvgFromResource(item.ResLight);

  if ADarkMode then
  begin
    if (item.SvgDark = '') and (item.ResDark <> '') then
      item.SvgDark := LoadSvgFromResource(item.ResDark);

    if item.SvgDark <> '' then
      Result := item.SvgDark
    else
      // Dynamically replace default slate with dark-mode monochrome palette
      Result := StringReplace(item.SvgLight, '#64748b', FMonochromeDarkColor, [rfReplaceAll, rfIgnoreCase]);
  end
  else
    Result := item.SvgLight;
end;

function TFtIconManager.GetIconBitmap(const AName: string; AW: Integer = 16; AH: Integer = 16; ADarkMode: Boolean = False): TFloriaImage;
var
  svg: string;
  doc: TSVGDocument;
begin
  Result := nil;
  svg := GetIconSvg(AName, ADarkMode);
  if svg = '' then Exit;

  try
    doc := TSVGParser.ParseString(svg);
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

procedure TFtIconManager.RegisterDefaults();
begin
  { Navigation }
  RegisterResourceIcon('nav-back', 'FT_ICON_NAV_BACK');
  RegisterResourceIcon('nav-forward', 'FT_ICON_NAV_FORWARD');
  RegisterResourceIcon('nav-up', 'FT_ICON_NAV_UP');
  RegisterResourceIcon('new-folder', 'FT_ICON_NEW_FOLDER');
  RegisterResourceIcon('hidden', 'FT_ICON_HIDDEN');
  RegisterResourceIcon('eye', 'FT_ICON_HIDDEN');

  { Files & Directories }
  RegisterResourceIcon('folder', 'FT_ICON_FOLDER');
  RegisterResourceIcon('file', 'FT_ICON_FILE');
  RegisterResourceIcon('file-text', 'FT_ICON_FILE_TEXT');
  RegisterResourceIcon('text', 'FT_ICON_FILE_TEXT');
  RegisterResourceIcon('file-pdf', 'FT_ICON_FILE_PDF');
  RegisterResourceIcon('pdf', 'FT_ICON_FILE_PDF');
  RegisterResourceIcon('file-document', 'FT_ICON_FILE_DOCUMENT');
  RegisterResourceIcon('document', 'FT_ICON_FILE_DOCUMENT');
  RegisterResourceIcon('file-spreadsheet', 'FT_ICON_FILE_SPREADSHEET');
  RegisterResourceIcon('spreadsheet', 'FT_ICON_FILE_SPREADSHEET');
  RegisterResourceIcon('file-presentation', 'FT_ICON_FILE_PRESENTATION');
  RegisterResourceIcon('presentation', 'FT_ICON_FILE_PRESENTATION');
  RegisterResourceIcon('file-image', 'FT_ICON_FILE_IMAGE');
  RegisterResourceIcon('image', 'FT_ICON_FILE_IMAGE');
  RegisterResourceIcon('file-code', 'FT_ICON_FILE_CODE');
  RegisterResourceIcon('code', 'FT_ICON_FILE_CODE');
  RegisterResourceIcon('file-archive', 'FT_ICON_FILE_ARCHIVE');
  RegisterResourceIcon('archive', 'FT_ICON_FILE_ARCHIVE');
  RegisterResourceIcon('file-audio', 'FT_ICON_FILE_AUDIO');
  RegisterResourceIcon('audio', 'FT_ICON_FILE_AUDIO');
  RegisterResourceIcon('file-video', 'FT_ICON_FILE_VIDEO');
  RegisterResourceIcon('video', 'FT_ICON_FILE_VIDEO');
  RegisterResourceIcon('file-package', 'FT_ICON_FILE_PACKAGE');
  RegisterResourceIcon('package', 'FT_ICON_FILE_PACKAGE');
  RegisterResourceIcon('file-executable', 'FT_ICON_FILE_EXECUTABLE');
  RegisterResourceIcon('executable', 'FT_ICON_FILE_EXECUTABLE');
  RegisterResourceIcon('file-font', 'FT_ICON_FILE_FONT');
  RegisterResourceIcon('font', 'FT_ICON_FILE_FONT');
  RegisterResourceIcon('file-disk-image', 'FT_ICON_FILE_DISK_IMAGE');
  RegisterResourceIcon('disk-image', 'FT_ICON_FILE_DISK_IMAGE');
  RegisterResourceIcon('iso', 'FT_ICON_FILE_DISK_IMAGE');

  { Places }
  RegisterResourceIcon('place-home', 'FT_ICON_PLACE_HOME');
  RegisterResourceIcon('home', 'FT_ICON_PLACE_HOME');
  RegisterResourceIcon('place-desktop', 'FT_ICON_PLACE_DESKTOP');
  RegisterResourceIcon('desktop', 'FT_ICON_PLACE_DESKTOP');
  RegisterResourceIcon('place-documents', 'FT_ICON_PLACE_DOCUMENTS');
  RegisterResourceIcon('documents', 'FT_ICON_PLACE_DOCUMENTS');
  RegisterResourceIcon('place-downloads', 'FT_ICON_PLACE_DOWNLOADS');
  RegisterResourceIcon('downloads', 'FT_ICON_PLACE_DOWNLOADS');
  RegisterResourceIcon('place-pictures', 'FT_ICON_PLACE_PICTURES');
  RegisterResourceIcon('pictures', 'FT_ICON_PLACE_PICTURES');
  RegisterResourceIcon('place-music', 'FT_ICON_PLACE_MUSIC');
  RegisterResourceIcon('music', 'FT_ICON_PLACE_MUSIC');
  RegisterResourceIcon('place-drive', 'FT_ICON_PLACE_DRIVE');
  RegisterResourceIcon('drive', 'FT_ICON_PLACE_DRIVE');

  { Outline Icons (macOS Style) }
  RegisterResourceIcon('outline-home', 'FT_ICON_OUTLINE_HOME');
  RegisterResourceIcon('home-outline', 'FT_ICON_OUTLINE_HOME');
  RegisterResourceIcon('place-home-outline', 'FT_ICON_OUTLINE_HOME');
  RegisterResourceIcon('outline-desktop', 'FT_ICON_OUTLINE_DESKTOP');
  RegisterResourceIcon('desktop-outline', 'FT_ICON_OUTLINE_DESKTOP');
  RegisterResourceIcon('place-desktop-outline', 'FT_ICON_OUTLINE_DESKTOP');
  RegisterResourceIcon('outline-documents', 'FT_ICON_OUTLINE_DOCUMENTS');
  RegisterResourceIcon('documents-outline', 'FT_ICON_OUTLINE_DOCUMENTS');
  RegisterResourceIcon('place-documents-outline', 'FT_ICON_OUTLINE_DOCUMENTS');
  RegisterResourceIcon('outline-downloads', 'FT_ICON_OUTLINE_DOWNLOADS');
  RegisterResourceIcon('downloads-outline', 'FT_ICON_OUTLINE_DOWNLOADS');
  RegisterResourceIcon('place-downloads-outline', 'FT_ICON_OUTLINE_DOWNLOADS');
  RegisterResourceIcon('outline-pictures', 'FT_ICON_OUTLINE_PICTURES');
  RegisterResourceIcon('pictures-outline', 'FT_ICON_OUTLINE_PICTURES');
  RegisterResourceIcon('place-pictures-outline', 'FT_ICON_OUTLINE_PICTURES');
  RegisterResourceIcon('outline-music', 'FT_ICON_OUTLINE_MUSIC');
  RegisterResourceIcon('music-outline', 'FT_ICON_OUTLINE_MUSIC');
  RegisterResourceIcon('place-music-outline', 'FT_ICON_OUTLINE_MUSIC');
  RegisterResourceIcon('outline-drive', 'FT_ICON_OUTLINE_DRIVE');
  RegisterResourceIcon('drive-outline', 'FT_ICON_OUTLINE_DRIVE');
  RegisterResourceIcon('place-drive-outline', 'FT_ICON_OUTLINE_DRIVE');
  RegisterResourceIcon('outline-folder', 'FT_ICON_OUTLINE_FOLDER');
  RegisterResourceIcon('folder-outline', 'FT_ICON_OUTLINE_FOLDER');
  RegisterResourceIcon('outline-file', 'FT_ICON_OUTLINE_FILE');
  RegisterResourceIcon('file-outline', 'FT_ICON_OUTLINE_FILE');
  RegisterResourceIcon('outline-trash', 'FT_ICON_OUTLINE_TRASH');
  RegisterResourceIcon('trash-outline', 'FT_ICON_OUTLINE_TRASH');
  RegisterResourceIcon('place-trash-outline', 'FT_ICON_OUTLINE_TRASH');
  RegisterResourceIcon('trash', 'FT_ICON_OUTLINE_TRASH');
  RegisterResourceIcon('place-trash', 'FT_ICON_OUTLINE_TRASH');
  RegisterResourceIcon('outline-videos', 'FT_ICON_OUTLINE_VIDEOS');
  RegisterResourceIcon('videos-outline', 'FT_ICON_OUTLINE_VIDEOS');
  RegisterResourceIcon('place-videos-outline', 'FT_ICON_OUTLINE_VIDEOS');
  RegisterResourceIcon('videos', 'FT_ICON_OUTLINE_VIDEOS');
  RegisterResourceIcon('place-videos', 'FT_ICON_OUTLINE_VIDEOS');
  RegisterResourceIcon('outline-bookmark', 'FT_ICON_OUTLINE_BOOKMARK');
  RegisterResourceIcon('bookmark-outline', 'FT_ICON_OUTLINE_BOOKMARK');
  RegisterResourceIcon('place-bookmark-outline', 'FT_ICON_OUTLINE_BOOKMARK');
  RegisterResourceIcon('bookmark', 'FT_ICON_OUTLINE_BOOKMARK');
  RegisterResourceIcon('place-bookmark', 'FT_ICON_OUTLINE_BOOKMARK');

  { Utility Icons }
  RegisterResourceIcon('gear', 'FT_ICON_GEAR');
  RegisterResourceIcon('settings', 'FT_ICON_GEAR');
  RegisterResourceIcon('info', 'FT_ICON_INFO');
  RegisterResourceIcon('info-accent', 'FT_ICON_INFO_ACCENT', 'FT_ICON_INFO_ACCENT_DARK');
  RegisterResourceIcon('about-accent', 'FT_ICON_INFO_ACCENT', 'FT_ICON_INFO_ACCENT_DARK');
  RegisterResourceIcon('info-blue', 'FT_ICON_INFO_ACCENT', 'FT_ICON_INFO_ACCENT_DARK');
  RegisterResourceIcon('check', 'FT_ICON_CHECK');
  RegisterResourceIcon('close', 'FT_ICON_CLOSE');
  RegisterResourceIcon('search', 'FT_ICON_SEARCH');
  RegisterResourceIcon('refresh', 'FT_ICON_REFRESH');
  RegisterResourceIcon('view-list', 'FT_ICON_VIEW_LIST');
  RegisterResourceIcon('list', 'FT_ICON_VIEW_LIST');
  RegisterResourceIcon('view-grid', 'FT_ICON_VIEW_GRID');
  RegisterResourceIcon('grid', 'FT_ICON_VIEW_GRID');

  { Settings & System Icons }
  RegisterWithWhiteResource('wlan', 'FT_ICON_WLAN');
  RegisterWithWhiteResource('wifi', 'FT_ICON_WLAN');
  RegisterWithWhiteResource('network-wireless', 'FT_ICON_WLAN');
  RegisterWithWhiteResource('wired', 'FT_ICON_WIRED');
  RegisterWithWhiteResource('network-wired', 'FT_ICON_WIRED');
  RegisterWithWhiteResource('ethernet', 'FT_ICON_WIRED');
  RegisterWithWhiteResource('display', 'FT_ICON_DISPLAY');
  RegisterWithWhiteResource('monitor', 'FT_ICON_DISPLAY');
  RegisterWithWhiteResource('preferences-desktop-display', 'FT_ICON_DISPLAY');
  RegisterWithWhiteResource('appearance', 'FT_ICON_APPEARANCE');
  RegisterWithWhiteResource('palette', 'FT_ICON_APPEARANCE');
  RegisterWithWhiteResource('theme', 'FT_ICON_APPEARANCE');
  RegisterWithWhiteResource('preferences-desktop-theme', 'FT_ICON_APPEARANCE');
  RegisterWithWhiteResource('background', 'FT_ICON_BACKGROUND');
  RegisterWithWhiteResource('wallpaper', 'FT_ICON_BACKGROUND');
  RegisterWithWhiteResource('preferences-desktop-wallpaper', 'FT_ICON_BACKGROUND');
  RegisterWithWhiteResource('dock', 'FT_ICON_DOCK');
  RegisterWithWhiteResource('preferences-desktop-dock', 'FT_ICON_DOCK');
  RegisterWithWhiteResource('user', 'FT_ICON_USER');
  RegisterWithWhiteResource('avatar', 'FT_ICON_USER');
  RegisterWithWhiteResource('account', 'FT_ICON_USER');
  RegisterWithWhiteResource('system-users', 'FT_ICON_USER');
  RegisterWithWhiteResource('language', 'FT_ICON_LANGUAGE');
  RegisterWithWhiteResource('locale', 'FT_ICON_LANGUAGE');
  RegisterWithWhiteResource('preferences-desktop-locale', 'FT_ICON_LANGUAGE');
  RegisterWithWhiteResource('battery', 'FT_ICON_BATTERY');
  RegisterWithWhiteResource('power', 'FT_ICON_POWER');
  RegisterWithWhiteResource('battery-full', 'FT_ICON_BATTERY');
  RegisterWithWhiteResource('lock', 'FT_ICON_LOCK');
  RegisterWithWhiteResource('security', 'FT_ICON_LOCK');
  RegisterWithWhiteResource('padlock', 'FT_ICON_LOCK');
  RegisterWithWhiteResource('bluetooth', 'FT_ICON_BLUETOOTH');
  RegisterWithWhiteResource('sound', 'FT_ICON_SOUND');
  RegisterWithWhiteResource('audio', 'FT_ICON_SOUND');
  RegisterWithWhiteResource('volume', 'FT_ICON_SOUND');
  RegisterWithWhiteResource('volume-high', 'FT_ICON_SOUND');
  RegisterWithWhiteResource('volume-low', 'FT_ICON_VOLUME_LOW');
  RegisterWithWhiteResource('volume-mute', 'FT_ICON_VOLUME_MUTE');
  RegisterWithWhiteResource('mute', 'FT_ICON_VOLUME_MUTE');
  RegisterWithWhiteResource('about', 'FT_ICON_INFO');

  { Display, Appearance & Power Glyphs }
  RegisterWithWhiteResource('brightness-low', 'FT_ICON_BRIGHTNESS_LOW');
  RegisterWithWhiteResource('sun-low', 'FT_ICON_BRIGHTNESS_LOW');
  RegisterWithWhiteResource('brightness-high', 'FT_ICON_BRIGHTNESS_HIGH');
  RegisterWithWhiteResource('sun-high', 'FT_ICON_BRIGHTNESS_HIGH');
  RegisterWithWhiteResource('brightness', 'FT_ICON_BRIGHTNESS_HIGH');
  RegisterWithWhiteResource('selector', 'FT_ICON_SELECTOR');
  RegisterWithWhiteResource('chevron-up-down', 'FT_ICON_SELECTOR');
  RegisterWithWhiteResource('rotate-0', 'FT_ICON_ROTATE_0');
  RegisterWithWhiteResource('rotate-standard', 'FT_ICON_ROTATE_0');
  RegisterWithWhiteResource('rotate-90', 'FT_ICON_ROTATE_90');
  RegisterWithWhiteResource('rotate-180', 'FT_ICON_ROTATE_180');
  RegisterWithWhiteResource('rotate-270', 'FT_ICON_ROTATE_270');
  RegisterResourceIcon('theme-light', 'FT_ICON_THEME_LIGHT');
  RegisterResourceIcon('theme-dark', 'FT_ICON_THEME_DARK');
  RegisterResourceIcon('battery-bolt', 'FT_ICON_BATTERY_BOLT');
  RegisterResourceIcon('battery-outline-white', 'FT_ICON_BATTERY_OUTLINE_WHITE');
  RegisterResourceIcon('distro-logo', 'FT_ICON_DISTRO_LOGO', 'FT_ICON_DISTRO_LOGO_DARK');
  RegisterResourceIcon('samarinda-logo', 'FT_ICON_DISTRO_LOGO', 'FT_ICON_DISTRO_LOGO_DARK');
  RegisterResourceIcon('kirana-logo', 'FT_ICON_DISTRO_LOGO', 'FT_ICON_DISTRO_LOGO_DARK');
  RegisterWithWhiteResource('display-scale', 'FT_ICON_DISPLAY_SCALE');

  { Dialog Severity Icons }
  RegisterResourceIcon('dialog-info', 'FT_ICON_DIALOG_INFO');
  RegisterResourceIcon('dialog-warning', 'FT_ICON_DIALOG_WARNING');
  RegisterResourceIcon('dialog-error', 'FT_ICON_DIALOG_ERROR');
  RegisterResourceIcon('dialog-question', 'FT_ICON_DIALOG_QUESTION');
  RegisterResourceIcon('dialog-success', 'FT_ICON_DIALOG_SUCCESS');
end;

{ Global Accessors }

function FtIconManager(): TFtIconManager;
begin
  if not Assigned(GIconManager) then
    GIconManager := TFtIconManager.Create();
  Result := GIconManager;
end;

function FtGetIconSvg(const AName: string; ADarkMode: Boolean = False): string;
begin
  Result := FtIconManager().GetIconSvg(AName, ADarkMode);
end;

function FtGetIconBitmap(const AName: string; AW: Integer = 16; AH: Integer = 16; ADarkMode: Boolean = False): TFloriaImage;
begin
  Result := FtIconManager().GetIconBitmap(AName, AW, AH, ADarkMode);
end;

procedure FtRegisterIcon(const AName, ASvgLight: string; const ASvgDark: string = '');
begin
  FtIconManager().RegisterIcon(AName, ASvgLight, ASvgDark);
end;

finalization
  if Assigned(GIconManager) then
    FreeAndNil(GIconManager);

end.
