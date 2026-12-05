unit Ft.Theme;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, Floria.Canvas.Agg, Ft.Canvas, Floria.Font;

type
  { Button interactive states }
  TFtButtonState = (ftbsNormal = 0, ftbsHovered = 1, ftbsPressed = 2);

  { ScrollBar orientation }
  TFtOrientation = (ftoHorizontal = 0, ftoVertical = 1);

  { RGB Color representation (0.0 .. 1.0) }
  TFtRgbColor = record
    R, G, B: Double;
  end;

  { Forward declarations }
  TFtTheme = class;
  TFtThemeManager = class;

  TFtThemeChangeNotify = procedure() of object;

  { Modern Vector Theme representation and fallback renderer }
  TFtTheme = class
  private
    FName: string;
    FDarkMode: Boolean;
    FCornerRadius: Double;
    FEnableShadow: Boolean;
    FShadowOffsetY: Double;
    FShadowBlur: Double;
    FShadowOpacity: Double;

    FColorsCached: Boolean;
    FCachedAccent: TFtRgbColor;
    FCachedText: TFtRgbColor;
    FCachedInputBg: TFtRgbColor;
    FCachedInputBorder: TFtRgbColor;
    FCachedScrollbarTrack: TFtRgbColor;
    FCachedWindowBgR, FCachedWindowBgG, FCachedWindowBgB, FCachedWindowBgA: Double;
    FCachedWindowBgHasColor: Boolean;

    procedure EnsureColorsCached();
  public
    procedure InvalidateColorCache();
    constructor Create(const AName: string = 'default'); virtual;
    destructor Destroy(); override;

    function GetName(): string; virtual;
    procedure SetName(const AValue: string); virtual;
    function GetDarkMode(): Boolean; virtual;
    procedure SetDarkMode(AValue: Boolean); virtual;

    function GetCornerRadius(): Double; virtual;
    procedure SetCornerRadius(AValue: Double); virtual;
    function GetEnableShadow(): Boolean; virtual;
    procedure SetEnableShadow(AValue: Boolean); virtual;

    function HasDarkMode(): Boolean; virtual;
    // ARadius > 0 rounds the background and leaves the corners unpainted, so the
    // window surface must be ARGB and start transparent (see TFtWindow.Paint).
    procedure DrawWindowBackground(Canvas: TFtCanvas; W, H: Integer;
                                   AOpacity: Double = 1.0; ARadius: Double = 0.0); virtual;
    procedure DrawButton(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                         State: TFtButtonState; Toggled: Boolean; 
                         const Caption: string; Font: TFtFont); virtual;
    procedure DrawButtonEx(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                           State: TFtButtonState; Toggled: Boolean; 
                           const Caption: string; Font: TFtFont;
                           CustomRadius: Double = -1.0; CustomShadow: Integer = -1;
                           Flat: Boolean = False); virtual;
    procedure DrawSwitch(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                         State: TFtButtonState; Checked: Boolean; 
                         const Caption: string; Font: TFtFont); virtual;
    procedure DrawSwitchEx(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                           State: TFtButtonState; Checked: Boolean; 
                           const Caption: string; Font: TFtFont;
                           CustomRadius: Double = -1.0; CustomShadow: Integer = -1); virtual;
    function GetWindowBgColor(): TFtRgbColor; virtual;
    function GetAccentColor(): TFtRgbColor; virtual;
    function GetTextColor(): TFtRgbColor; virtual;
    function GetInputBackground(): TFtRgbColor; virtual;
    function GetInputBorder(): TFtRgbColor; virtual;
    function GetInputPlaceholderColor(): TFtRgbColor; virtual;
    procedure DrawFocusRing(Canvas: TFtCanvas; X, Y, W, H: Double; Radius: Double); virtual;
    procedure DrawInputPlate(Canvas: TFtCanvas; X, Y, W, H: Double; Focused: Boolean; CustomRadius: Double = -1.0); virtual;
    function GetScrollBarTrackColor(): TFtRgbColor; virtual;
    function GetScrollBarThumbColor(): TFtRgbColor; virtual;
    procedure DrawScrollBar(Canvas: TFtCanvas; X, Y, W, H: Double; 
                            Orientation: TFtOrientation; 
                            ThumbX, ThumbY, ThumbW, ThumbH: Double;
                            Hovered, Dragging: Boolean;
                            CustomRadius: Double = -1.0); virtual;
    function GetMenuBackground(): TFtRgbColor; virtual;
    function GetMenuBorder(): TFtRgbColor; virtual;
    function GetMenuHoverBackground(): TFtRgbColor; virtual;
    function GetMenuHoverTextColor(): TFtRgbColor; virtual;
    function GetMenuDisabledTextColor(): TFtRgbColor; virtual;
    function GetMenuTextColor(): TFtRgbColor; virtual;
    function GetMenuSeparatorColor(): TFtRgbColor; virtual;
    procedure DrawMenuBar(Canvas: TFtCanvas; X, Y, W, H: Integer); virtual;
    procedure DrawMenuBarItem(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                              const Caption: string; Font: TFtFont; 
                              Hovered, Active: Boolean); virtual;
    procedure DrawPopupMenuPlate(Canvas: TFtCanvas; X, Y, W, H: Integer; CustomRadius: Double = -1.0); virtual;
    procedure DrawMenuHeader(Canvas: TFtCanvas; X, Y, W, H: Integer; const Title: string; Font: TFtFont = nil); virtual;
    procedure DrawPopupMenuItem(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                                const Caption, Shortcut: string; Font: TFtFont; 
                                Hovered, Enabled, Checked, HasSubMenu: Boolean;
                                const Icon: string = ''); virtual;
    procedure DrawMenuSeparator(Canvas: TFtCanvas; X, Y, W: Integer); virtual;
    function GetTooltipBackground(): TFtRgbColor; virtual;
    function GetTooltipBorder(): TFtRgbColor; virtual;
    function GetTooltipTextColor(): TFtRgbColor; virtual;
    procedure DrawTooltipPlate(Canvas: TFtCanvas; X, Y, W, H: Integer; CustomRadius: Double = 0.0); virtual;

    property Name: string read GetName write SetName;
    property DarkMode: Boolean read GetDarkMode write SetDarkMode;
    property CornerRadius: Double read GetCornerRadius write SetCornerRadius;
    property EnableShadow: Boolean read GetEnableShadow write SetEnableShadow;
    property ShadowOffsetY: Double read FShadowOffsetY write FShadowOffsetY;
    property ShadowBlur: Double read FShadowBlur write FShadowBlur;
    property ShadowOpacity: Double read FShadowOpacity write FShadowOpacity;
  end;

  { Default theme class alias }
  TFtThemeDefault = TFtTheme;

  { CSS Theme Manager: scans themes/*.css and applies stylesheets dynamically }
  TFtThemeManager = class
  private
    FCurrentTheme: TFtTheme;
    FDarkMode: Boolean;
    FExplicitDarkMode: Boolean;
    FExplicitTheme: Boolean;
    FThemes: TStringList;
    FOnThemeChange: TFtThemeChangeNotify;
    procedure ScanThemeDirectories();
    function FindThemePath(const AName: string): string;
    procedure SetDarkMode(AValue: Boolean);
  public
    constructor Create();
    destructor Destroy(); override;

    procedure SetDarkModeInternal(AValue: Boolean);
    function SetTheme(const AName: string): Boolean;
    function GetThemeName(): string;
    function GetAvailableThemes(): string;
    function HasDarkMode(const AName: string): Boolean;
    function LoadThemeFile(const AFilePath: string): Boolean;
    function LoadThemeDir(const ADirPath: string): Integer;

    function GetCornerRadius(): Double;
    procedure SetCornerRadius(AValue: Double);
    function GetEnableShadow(): Boolean;
    procedure SetEnableShadow(AValue: Boolean);

    property CurrentTheme: TFtTheme read FCurrentTheme;
    property DarkMode: Boolean read FDarkMode write SetDarkMode;
    property ExplicitDarkMode: Boolean read FExplicitDarkMode write FExplicitDarkMode;
    property ExplicitTheme: Boolean read FExplicitTheme write FExplicitTheme;
    property CornerRadius: Double read GetCornerRadius write SetCornerRadius;
    property EnableShadow: Boolean read GetEnableShadow write SetEnableShadow;
    property OnThemeChange: TFtThemeChangeNotify read FOnThemeChange write FOnThemeChange;
  end;

function FtThemeManager(): TFtThemeManager;
function FtGetTheme(): TFtTheme;
function FtSetTheme(const AName: string): Boolean;
function FtGetThemeName(): string;
function FtGetAvailableThemes(): string;
function FtGetDarkMode(): Boolean;
procedure FtSetDarkMode(AValue: Boolean);
procedure FtSetDarkModeInternal(AValue: Boolean);
function FtThemeIsExplicitDarkMode(): Boolean;
function FtThemeHasDarkMode(const AName: string): Boolean;
function FtThemeLoadFile(const AFilePath: string): Boolean;
function FtThemeLoadDir(const ADirPath: string): Integer;
function FtGetCornerRadius(): Double;
procedure FtSetCornerRadius(AValue: Double);
function FtGetEnableShadow(): Boolean;
procedure FtSetEnableShadow(AValue: Boolean);
function MakeRgbColor(R, G, B: Double): TFtRgbColor;
function FtFitTextWithEllipsis(const AText: string; AFont: TFtFont; AMaxWidth: Double): string;

implementation

uses
  IniFiles, Ft.Css;

const
  DEFAULT_THEME_CSS =
    'window {' + LineEnding +
    '    background-color: #f0f2f5;' + LineEnding +
    '    color: #1e293b;' + LineEnding +
    '}' + LineEnding +
    'window.dark {' + LineEnding +
    '    background-color: #18181b;' + LineEnding +
    '    color: #f1f5f9;' + LineEnding +
    '}' + LineEnding +
    'button {' + LineEnding +
    '    background-color: #f5f7fa;' + LineEnding +
    '    color: #334155;' + LineEnding +
    '    border-color: #ccd1d9;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    border-radius: 7px;' + LineEnding +
    '    box-shadow: 1;' + LineEnding +
    '    transition: all 150ms ease;' + LineEnding +
    '}' + LineEnding +
    'button:hover {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    border-color: #3b82f6;' + LineEnding +
    '    color: #1d4ed8;' + LineEnding +
    '}' + LineEnding +
    'button:active {' + LineEnding +
    '    background-color: #e2e8f0;' + LineEnding +
    '    border-color: #2563eb;' + LineEnding +
    '    color: #0f172a;' + LineEnding +
    '}' + LineEnding +
    'button.dark {' + LineEnding +
    '    background-color: #25282e;' + LineEnding +
    '    color: #d9dee6;' + LineEnding +
    '    border-color: #3b4048;' + LineEnding +
    '}' + LineEnding +
    'button.dark:hover {' + LineEnding +
    '    background-color: #2d323b;' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '    color: #ffffff;' + LineEnding +
    '}' + LineEnding +
    'button.dark:active {' + LineEnding +
    '    background-color: #1b1d22;' + LineEnding +
    '    border-color: #3b82f6;' + LineEnding +
    '    color: #e2e8f0;' + LineEnding +
    '}' + LineEnding +
    'button:checked {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    border-color: #2563eb;' + LineEnding +
    '    color: #ffffff;' + LineEnding +
    '}' + LineEnding +
    'button.dark:checked {' + LineEnding +
    '    background-color: #2563eb;' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '    color: #ffffff;' + LineEnding +
    '}' + LineEnding +
    'windowbutton {' + LineEnding +
    '    transition: all 180ms ease-out;' + LineEnding +
    '}' + LineEnding +
    'entry, textarea, pathbar, urlentry {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    color: #0f172a;' + LineEnding +
    '    border-color: #cbd5e1;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    border-radius: 5px;' + LineEnding +
    '    box-shadow: 0;' + LineEnding +
    '    transition: border-color 150ms ease;' + LineEnding +
    '}' + LineEnding +
    'urlentry, urlentry.dark {' + LineEnding +
    '    border-radius: 9999px;' + LineEnding +
    '}' + LineEnding +
    'entry:focus, textarea:focus, pathbar:focus, urlentry:focus {' + LineEnding +
    '    border-color: #3b82f6;' + LineEnding +
    '}' + LineEnding +
    'entry.dark, textarea.dark, pathbar.dark, urlentry.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    color: #f4f4f5;' + LineEnding +
    '    border-color: #3f3f46;' + LineEnding +
    '}' + LineEnding +
    'entry.dark:focus, textarea.dark:focus, pathbar.dark:focus, urlentry.dark:focus {' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '}' + LineEnding +
    'switch {' + LineEnding +
    '    background-color: #cbd5e1;' + LineEnding +
    '    border-color: #94a3b8;' + LineEnding +
    '    border-radius: 9999px;' + LineEnding +
    '    transition: all 200ms ease;' + LineEnding +
    '}' + LineEnding +
    'switch:checked {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    border-color: #2563eb;' + LineEnding +
    '}' + LineEnding +
    'switch.dark {' + LineEnding +
    '    background-color: #3f3f46;' + LineEnding +
    '    border-color: #52525b;' + LineEnding +
    '}' + LineEnding +
    'switch.dark:checked {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '}' + LineEnding +
    'label {' + LineEnding +
    '    color: #1e293b;' + LineEnding +
    '}' + LineEnding +
    'label.dark {' + LineEnding +
    '    color: #f1f5f9;' + LineEnding +
    '}' + LineEnding +
    'scrollbar {' + LineEnding +
    '    background-color: #f0f2f5;' + LineEnding +
    '    color: #cbd5e1;' + LineEnding +
    '    border-radius: 3px;' + LineEnding +
    '    transition: all 150ms ease;' + LineEnding +
    '}' + LineEnding +
    'scrollbar:hover {' + LineEnding +
    '    color: #94a3b8;' + LineEnding +
    '}' + LineEnding +
    'scrollbar:active {' + LineEnding +
    '    color: #64748b;' + LineEnding +
    '}' + LineEnding +
    'scrollbar.dark {' + LineEnding +
    '    background-color: #18181b;' + LineEnding +
    '    color: #3f3f46;' + LineEnding +
    '}' + LineEnding +
    'scrollbar.dark:hover {' + LineEnding +
    '    color: #52525b;' + LineEnding +
    '}' + LineEnding +
    'menu {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    border-color: #cbd5e1;' + LineEnding +
    '    color: #1e293b;' + LineEnding +
    '    border-radius: 6px;' + LineEnding +
    '}' + LineEnding +
    'menu:hover {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    color: #ffffff;' + LineEnding +
    '}' + LineEnding +
    'menu:disabled {' + LineEnding +
    '    color: #94a3b8;' + LineEnding +
    '}' + LineEnding +
    'menu.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    border-color: #3f3f46;' + LineEnding +
    '    color: #f4f4f5;' + LineEnding +
    '}' + LineEnding +
    'menu.dark:hover {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    color: #ffffff;' + LineEnding +
    '}' + LineEnding +
    'menu.dark:disabled {' + LineEnding +
    '    color: #71717a;' + LineEnding +
    '}' + LineEnding +
    'panel, card {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    border-color: #cbd5e1;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    border-radius: 6px;' + LineEnding +
    '}' + LineEnding +
    'panel.dark, card.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    border-color: #3f3f46;' + LineEnding +
    '}' + LineEnding +
    'checkbox, radio {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    border-color: #94a3b8;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    color: #1e293b;' + LineEnding +
    '    transition: all 150ms ease;' + LineEnding +
    '}' + LineEnding +
    'checkbox:checked, radio:checked {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    border-color: #2563eb;' + LineEnding +
    '}' + LineEnding +
    'checkbox.dark, radio.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    border-color: #52525b;' + LineEnding +
    '    color: #f1f5f9;' + LineEnding +
    '}' + LineEnding +
    'checkbox.dark:checked, radio.dark:checked {' + LineEnding +
    '    background-color: #3b82f6;' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '}' + LineEnding +
    'combobox {' + LineEnding +
    '    background-color: #ffffff;' + LineEnding +
    '    border-color: #cbd5e1;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    border-radius: 6px;' + LineEnding +
    '    color: #0f172a;' + LineEnding +
    '    box-shadow: 1;' + LineEnding +
    '    transition: border-color 150ms ease;' + LineEnding +
    '}' + LineEnding +
    'combobox:focus {' + LineEnding +
    '    border-color: #3b82f6;' + LineEnding +
    '}' + LineEnding +
    'combobox.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    border-color: #3f3f46;' + LineEnding +
    '    color: #f4f4f5;' + LineEnding +
    '}' + LineEnding +
    'combobox.dark:focus {' + LineEnding +
    '    border-color: #60a5fa;' + LineEnding +
    '}' + LineEnding +
    'slider {' + LineEnding +
    '    background-color: #cbd5e1;' + LineEnding +
    '    color: #3b82f6;' + LineEnding +
    '}' + LineEnding +
    'slider.dark {' + LineEnding +
    '    background-color: #3f3f46;' + LineEnding +
    '    color: #60a5fa;' + LineEnding +
    '}' + LineEnding +
    'progressbar {' + LineEnding +
    '    background-color: #e2e8f0;' + LineEnding +
    '    border-color: #cbd5e1;' + LineEnding +
    '    border-width: 1px;' + LineEnding +
    '    border-radius: 6px;' + LineEnding +
    '    color: #3b82f6;' + LineEnding +
    '}' + LineEnding +
    'progressbar.dark {' + LineEnding +
    '    background-color: #27272a;' + LineEnding +
    '    border-color: #3f3f46;' + LineEnding +
    '    color: #60a5fa;' + LineEnding +
    '}';

var
  uThemeManager: TFtThemeManager = nil;

function MakeRgb(R, G, B: Double): TFtRgbColor;
begin
  Result.R := R;
  Result.G := G;
  Result.B := B;
end;

function MakeRgbColor(R, G, B: Double): TFtRgbColor;
begin
  Result := MakeRgb(R, G, B);
end;

function FtFitTextWithEllipsis(const AText: string; AFont: TFtFont; AMaxWidth: Double): string;
const
  Ellipsis = '…';
var
  ellipsisW: Double;
  p, endP: PChar;
  charLen: Integer;
  offsets: array of Integer;
  count: Integer;
  lowIdx, highIdx, midIdx: Integer;
  candidate: string;
begin
  if (AText = '') or (AMaxWidth <= 0.0) then Exit('');
  if not Assigned(AFont) then AFont := FtGetSystemFont();
  if AFont.GetTextWidth(AText) <= AMaxWidth then Exit(AText);

  ellipsisW := AFont.GetTextWidth(Ellipsis);
  if ellipsisW > AMaxWidth then Exit('');

  // Collect UTF-8 character boundary byte offsets
  p := PChar(AText);
  endP := p + Length(AText);
  SetLength(offsets, Length(AText) + 1);
  offsets[0] := 0;
  count := 0;

  while p < endP do
  begin
    charLen := 1;
    if (Byte(p^) and $80) = 0 then charLen := 1
    else if (Byte(p^) and $E0) = $C0 then charLen := 2
    else if (Byte(p^) and $F0) = $E0 then charLen := 3
    else if (Byte(p^) and $F8) = $F0 then charLen := 4;
    if p + charLen > endP then Break;

    // Attach combining marks (e.g. U+3099, U+309A, U+0300..U+036F) to previous character offset
    if (count > 0) and (
       ((charLen = 3) and (Byte(p^) = $E3) and (Byte(p[1]) = $82) and ((Byte(p[2]) = $99) or (Byte(p[2]) = $9A))) or
       ((charLen = 2) and (Byte(p^) = $CC) and ((Byte(p[1]) >= $80) and (Byte(p[1]) <= $BF))) or
       ((charLen = 2) and (Byte(p^) = $CD) and ((Byte(p[1]) >= $80) and (Byte(p[1]) <= $AF)))
    ) then
    begin
      Inc(p, charLen);
      offsets[count] := p - PChar(AText);
      Continue;
    end;

    Inc(p, charLen);
    Inc(count);
    offsets[count] := p - PChar(AText);
  end;

  lowIdx := 0;
  highIdx := count;
  while lowIdx < highIdx do
  begin
    midIdx := (lowIdx + highIdx + 1) div 2;
    candidate := Copy(AText, 1, offsets[midIdx]) + Ellipsis;
    if AFont.GetTextWidth(candidate) <= AMaxWidth then
      lowIdx := midIdx
    else
      highIdx := midIdx - 1;
  end;

  if lowIdx > 0 then
    Result := TrimRight(Copy(AText, 1, offsets[lowIdx])) + Ellipsis
  else
    Result := Ellipsis;
end;

{ TFtTheme }

constructor TFtTheme.Create(const AName: string);
begin
  inherited Create();
  FName := AName;
  FDarkMode := False;
  FCornerRadius := 6.0;
  FEnableShadow := True;
  FShadowOffsetY := 2.0;
  FShadowBlur := 6.5;
  FShadowOpacity := 0.10;
  InvalidateColorCache();
end;

destructor TFtTheme.Destroy();
begin
  inherited Destroy();
end;

function TFtTheme.GetName(): string;
begin
  Result := FName;
end;

procedure TFtTheme.SetName(const AValue: string);
begin
  if FName <> AValue then
  begin
    FName := AValue;
    InvalidateColorCache();
  end;
end;

function TFtTheme.GetDarkMode(): Boolean;
begin
  Result := FDarkMode;
end;

procedure TFtTheme.SetDarkMode(AValue: Boolean);
begin
  if FDarkMode <> AValue then
  begin
    FDarkMode := AValue;
    InvalidateColorCache();
  end;
end;

procedure TFtTheme.InvalidateColorCache();
begin
  FColorsCached := False;
end;

function TFtTheme.GetCornerRadius(): Double;
begin
  Result := FCornerRadius;
end;

procedure TFtTheme.SetCornerRadius(AValue: Double);
begin
  FCornerRadius := AValue;
end;

function TFtTheme.GetEnableShadow(): Boolean;
begin
  Result := FEnableShadow;
end;

procedure TFtTheme.SetEnableShadow(AValue: Boolean);
begin
  FEnableShadow := AValue;
end;

function TFtTheme.HasDarkMode(): Boolean;
begin
  Result := True;
end;

procedure TFtTheme.EnsureColorsCached();
var
  cls: string;
  st: TFtWidgetStyle;
begin
  if FColorsCached then Exit;

  if FDarkMode then cls := 'dark' else cls := '';

  // Window background
  st := FtGetStyleSheet().ResolveStyle('window', '', cls, '', '');
  FCachedWindowBgHasColor := st.HasBgColor;
  if st.HasBgColor then
  begin
    FCachedWindowBgR := st.BgColor.R;
    FCachedWindowBgG := st.BgColor.G;
    FCachedWindowBgB := st.BgColor.B;
    FCachedWindowBgA := st.BgColor.A;
  end;

  // Accent
  st := FtGetStyleSheet().ResolveStyle('switch', '', cls, ':checked', '');
  if st.HasBgColor then
    FCachedAccent := MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B)
  else
    FCachedAccent := MakeRgb(0.23, 0.51, 0.96);

  // Text
  st := FtGetStyleSheet().ResolveStyle('label', '', cls, '', '');
  if not st.HasTextColor then
    st := FtGetStyleSheet().ResolveStyle('window', '', cls, '', '');
  if st.HasTextColor then
    FCachedText := MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else if FDarkMode then
    FCachedText := MakeRgb(0.95, 0.96, 0.97)
  else
    FCachedText := MakeRgb(0.12, 0.15, 0.18);

  // Input Background
  st := FtGetStyleSheet().ResolveStyle('entry', '', cls, '', '');
  if st.HasBgColor then
    FCachedInputBg := MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B)
  else if FDarkMode then
    FCachedInputBg := MakeRgb(0.15, 0.17, 0.20)
  else
    FCachedInputBg := MakeRgb(1.0, 1.0, 1.0);

  // Input Border
  st := FtGetStyleSheet().ResolveStyle('entry', '', cls, '', '');
  if st.HasBorderColor then
    FCachedInputBorder := MakeRgb(st.BorderColor.R, st.BorderColor.G, st.BorderColor.B)
  else if FDarkMode then
    FCachedInputBorder := MakeRgb(0.30, 0.33, 0.38)
  else
    FCachedInputBorder := MakeRgb(0.80, 0.82, 0.85);

  // Scrollbar Track
  st := FtGetStyleSheet().ResolveStyle('scrollbar', '', cls, '', '');
  if st.HasBgColor then
    FCachedScrollbarTrack := MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B)
  else if FDarkMode then
    FCachedScrollbarTrack := MakeRgb(0.16, 0.18, 0.20)
  else
    FCachedScrollbarTrack := MakeRgb(0.90, 0.91, 0.93);

  FColorsCached := True;
end;

procedure TFtTheme.DrawWindowBackground(Canvas: TFtCanvas; W, H: Integer;
  AOpacity: Double; ARadius: Double);
var
  effA: Double;
begin
  EnsureColorsCached();
  if FCachedWindowBgHasColor then
  begin
    effA := FCachedWindowBgA * AOpacity;
    if ARadius > 0.0 then
      Canvas.DrawRoundedRect(0, 0, W, H, ARadius, FCachedWindowBgR, FCachedWindowBgG, FCachedWindowBgB, effA)
    else
      Canvas.DrawRect(0, 0, W, H, FCachedWindowBgR, FCachedWindowBgG, FCachedWindowBgB, effA);
  end
  else if FDarkMode then
  begin
    if ARadius > 0.0 then
      Canvas.DrawRoundedRect(0, 0, W, H, ARadius, 0.09, 0.09, 0.11, AOpacity)
    else
      Canvas.DrawRect(0, 0, W, H, 0.09, 0.09, 0.11, AOpacity);
  end
  else
  begin
    if ARadius > 0.0 then
      Canvas.DrawRoundedRect(0, 0, W, H, ARadius, 0.94, 0.95, 0.96, AOpacity)
    else
      Canvas.DrawRect(0, 0, W, H, 0.94, 0.95, 0.96, AOpacity);
  end;
end;

procedure TFtTheme.DrawButton(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                              State: TFtButtonState; Toggled: Boolean; 
                              const Caption: string; Font: TFtFont);
begin
  DrawButtonEx(Canvas, X, Y, W, H, State, Toggled, Caption, Font, -1.0, -1);
end;

procedure TFtTheme.DrawButtonEx(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                                State: TFtButtonState; Toggled: Boolean; 
                                const Caption: string; Font: TFtFont;
                                CustomRadius: Double; CustomShadow: Integer;
                                Flat: Boolean);
var
  actualFont: TFtFont;
  rad, textR, textG, textB, plateR, plateG, plateB, borderR, borderG, borderB: Double;
  haloR, haloG, haloB: Double;
  textY: Integer;
  shOffY, shBlur, shOpac: Double;
  hasShadow: Boolean;
  tw, availW: Double;
  fitCaption: string;
begin
  if CustomRadius >= 0.0 then
    rad := CustomRadius
  else
    rad := FCornerRadius;

  if CustomShadow >= 0 then
    hasShadow := (CustomShadow = 1)
  else
    hasShadow := FEnableShadow;

  shOffY := FShadowOffsetY;
  shBlur := FShadowBlur;
  shOpac := FShadowOpacity;
  haloR := 0.23; haloG := 0.51; haloB := 0.96;

  if FDarkMode then
  begin
    case State of
      ftbsNormal:
      begin
        plateR := 0.22; plateG := 0.24; plateB := 0.26;
        borderR := 0.32; borderG := 0.35; borderB := 0.38;
        textR := 0.85; textG := 0.87; textB := 0.90;
      end;
      ftbsHovered:
      begin
        plateR := 0.28; plateG := 0.31; plateB := 0.34;
        borderR := 0.38; borderG := 0.65; borderB := 0.98;
        textR := 1.00; textG := 1.00; textB := 1.00;
        haloR := 0.38; haloG := 0.65; haloB := 0.98;
      end;
      ftbsPressed:
      begin
        plateR := 0.16; plateG := 0.18; plateB := 0.20;
        borderR := 0.23; borderG := 0.51; borderB := 0.96;
        textR := 0.85; textG := 0.86; textB := 0.88;
      end;
    end;
  end
  else
  begin
    case State of
      ftbsNormal:
      begin
        plateR := 0.96; plateG := 0.97; plateB := 0.98;
        borderR := 0.80; borderG := 0.82; borderB := 0.85;
        textR := 0.20; textG := 0.25; textB := 0.33;
      end;
      ftbsHovered:
      begin
        plateR := 1.00; plateG := 1.00; plateB := 1.00;
        borderR := 0.23; borderG := 0.51; borderB := 0.96;
        textR := 0.11; textG := 0.30; textB := 0.85;
        haloR := 0.23; haloG := 0.51; haloB := 0.96;
      end;
      ftbsPressed:
      begin
        plateR := 0.88; plateG := 0.91; plateB := 0.94;
        borderR := 0.15; borderG := 0.39; borderB := 0.92;
        textR := 0.06; textG := 0.09; textB := 0.16;
      end;
    end;
  end;

  if Toggled then
  begin
    plateR := 0.23; plateG := 0.51; plateB := 0.96;
    borderR := 0.18; borderG := 0.42; borderB := 0.85;
    textR := 1.0; textG := 1.0; textB := 1.0;
  end;

  // 1. Signature Floria squircle hover halo bloom
  if not Flat and (State = ftbsHovered) and (rad > 0.0) then
    Canvas.DrawRoundedRect(X - 1.5, Y - 1.5, W + 3.0, H + 3.0, rad + 1.0, haloR, haloG, haloB, 0.20);

  // 2. Drop shadow
  if not Flat and hasShadow and (State <> ftbsPressed) then
    Canvas.DrawShadow(X, Y, W, H, rad, 0.0, shOffY, shBlur, 0.0, 0.0, 0.0, shOpac);

  // 3. Button plate
  if not Flat or Toggled then
    Canvas.DrawRoundedRect(X, Y, W, H, rad, plateR, plateG, plateB)
  else if State = ftbsHovered then
  begin
    if FDarkMode then
      Canvas.DrawRoundedRect(X, Y, W, H, rad, 1.0, 1.0, 1.0, 0.08)
    else
      Canvas.DrawRoundedRect(X, Y, W, H, rad, 0.0, 0.0, 0.0, 0.06);
  end
  else if State = ftbsPressed then
  begin
    if FDarkMode then
      Canvas.DrawRoundedRect(X, Y, W, H, rad, 1.0, 1.0, 1.0, 0.14)
    else
      Canvas.DrawRoundedRect(X, Y, W, H, rad, 0.0, 0.0, 0.0, 0.12);
  end;

  // 4. Border outline
  if not Flat or Toggled then
    Canvas.DrawRoundedRectOutline(X, Y, W, H, rad, 1.0, borderR, borderG, borderB);

  // 5. Centered text with tactile pressed shift
  if Caption <> '' then
  begin
    if not Assigned(Font) then
      actualFont := FtGetSystemFont()
    else
      actualFont := Font;
    textY := Y;
    if State = ftbsPressed then
      Inc(textY);

    Canvas.PushClipRect(X + 2, Y + 1, W - 4, H - 2);
    try
      tw := actualFont.GetTextWidth(Caption);
      availW := W - 8.0;
      if (availW > 0.0) and (tw > availW) then
        fitCaption := FtFitTextWithEllipsis(Caption, actualFont, availW)
      else
        fitCaption := Caption;
      Canvas.DrawTextCentered(X, textY, W, H, fitCaption, actualFont, textR, textG, textB);
    finally
      Canvas.PopClipRect();
    end;
  end;
end;

procedure TFtTheme.DrawSwitch(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                              State: TFtButtonState; Checked: Boolean; 
                              const Caption: string; Font: TFtFont);
begin
  DrawSwitchEx(Canvas, X, Y, W, H, State, Checked, Caption, Font, -1.0, -1);
end;

procedure TFtTheme.DrawSwitchEx(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                                State: TFtButtonState; Checked: Boolean; 
                                const Caption: string; Font: TFtFont;
                                CustomRadius: Double; CustomShadow: Integer);
var
  trackW, trackH: Integer;
  rad, thumbD, thumbX, thumbY, labelX, labelY: Double;
  trackR, trackG, trackB, borderR, borderG, borderB, thumbR, thumbG, thumbB: Double;
  textR, textG, textB: Double;
  actualFont: TFtFont;
begin
  if (Caption <> '') and (W >= Round(H * 2.2)) then
  begin
    trackH := H;
    trackW := Round(H * 1.85);
    if trackW < 36 then trackW := 36;
    labelX := X + trackW + 8;
  end
  else
  begin
    trackH := H;
    trackW := W;
    labelX := X + W + 8;
  end;

  rad := trackH / 2.0;
  thumbD := trackH - 4.0;
  thumbY := Y + 2.0;

  if Checked then
    thumbX := X + trackW - thumbD - 2.0
  else
    thumbX := X + 2.0;

  if Checked then
  begin
    trackR := 0.23; trackG := 0.51; trackB := 0.96;
    borderR := 0.18; borderG := 0.42; borderB := 0.85;
    thumbR := 1.0; thumbG := 1.0; thumbB := 1.0;
  end
  else
  begin
    if FDarkMode then
    begin
      trackR := 0.25; trackG := 0.27; trackB := 0.30;
      borderR := 0.35; borderG := 0.38; borderB := 0.42;
      thumbR := 0.90; thumbG := 0.92; thumbB := 0.94;
    end
    else
    begin
      trackR := 0.85; trackG := 0.87; trackB := 0.90;
      borderR := 0.75; borderG := 0.77; borderB := 0.80;
      thumbR := 1.0; thumbG := 1.0; thumbB := 1.0;
    end;
  end;

  if FDarkMode then
  begin
    textR := 0.95; textG := 0.96; textB := 0.97;
  end
  else
  begin
    textR := 0.15; textG := 0.18; textB := 0.22;
  end;

  // Track plate
  Canvas.DrawRoundedRect(X, Y, trackW, trackH, rad, trackR, trackG, trackB);
  Canvas.DrawRoundedRectOutline(X, Y, trackW, trackH, rad, 1.0, borderR, borderG, borderB);

  // Thumb plate
  Canvas.DrawRoundedRect(thumbX, thumbY, thumbD, thumbD, thumbD / 2.0, thumbR, thumbG, thumbB);

  // Caption text
  if Caption <> '' then
  begin
    if not Assigned(Font) then
      actualFont := FtGetSystemFont()
    else
      actualFont := Font;
    labelY := Y + (H / 2.0) + (actualFont.Ascent - actualFont.Descent) / 2.0;
    Canvas.DrawText(labelX, labelY, Caption, actualFont, textR, textG, textB);
  end;
end;

function TFtTheme.GetWindowBgColor(): TFtRgbColor;
begin
  EnsureColorsCached();
  if FCachedWindowBgHasColor then
    Result := MakeRgbColor(FCachedWindowBgR, FCachedWindowBgG, FCachedWindowBgB)
  else if FDarkMode then
    Result := MakeRgbColor(0.09, 0.09, 0.11)
  else
    Result := MakeRgbColor(0.94, 0.95, 0.96);
end;

function TFtTheme.GetAccentColor(): TFtRgbColor;
begin
  EnsureColorsCached();
  Result := FCachedAccent;
end;

function TFtTheme.GetTextColor(): TFtRgbColor;
begin
  EnsureColorsCached();
  Result := FCachedText;
end;

function TFtTheme.GetInputBackground(): TFtRgbColor;
begin
  EnsureColorsCached();
  Result := FCachedInputBg;
end;

function TFtTheme.GetInputBorder(): TFtRgbColor;
begin
  EnsureColorsCached();
  Result := FCachedInputBorder;
end;

function TFtTheme.GetInputPlaceholderColor(): TFtRgbColor;
begin
  if FDarkMode then
    Result := MakeRgb(0.50, 0.53, 0.58)
  else
    Result := MakeRgb(0.60, 0.63, 0.68);
end;

// Intentionally draws nothing.
//
// This used to paint a static accent outline around every focused widget, which read
// as heavy and dated and competed with the widget's own hover and pressed feedback.
// Focus is now expressed by style instead: a widget can declare a `:focus` rule (and
// transitions on it), so the appearance on focus is a design decision per widget
// rather than one fixed ring imposed on all of them.
//
// Kept as a virtual so a theme can still opt back in.
procedure TFtTheme.DrawFocusRing(Canvas: TFtCanvas; X, Y, W, H: Double; Radius: Double);
begin
  // Deliberately empty. See the comment above.
end;

procedure TFtTheme.DrawInputPlate(Canvas: TFtCanvas; X, Y, W, H: Double; Focused: Boolean; CustomRadius: Double);
var
  rad: Double;
  bg, bd: TFtRgbColor;
begin
  if CustomRadius >= 0.0 then rad := CustomRadius else rad := 5.0;
  bg := GetInputBackground();
  if Focused then
    bd := GetAccentColor()
  else
    bd := GetInputBorder();

  Canvas.DrawRoundedRect(X, Y, W, H, rad, bg.R, bg.G, bg.B);
  Canvas.DrawRoundedRectOutline(X, Y, W, H, rad, 1.0, bd.R, bd.G, bd.B);
  if Focused then
    DrawFocusRing(Canvas, X, Y, W, H, rad);
end;

function TFtTheme.GetScrollBarTrackColor(): TFtRgbColor;
begin
  EnsureColorsCached();
  Result := FCachedScrollbarTrack;
end;

function TFtTheme.GetScrollBarThumbColor(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('scrollbar', '', cls, '', '');
  if st.HasTextColor then
    Result := MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else if FDarkMode then
    Result := MakeRgb(0.35, 0.38, 0.42)
  else
    Result := MakeRgb(0.72, 0.75, 0.78);
end;

procedure TFtTheme.DrawScrollBar(Canvas: TFtCanvas; X, Y, W, H: Double; 
                                Orientation: TFtOrientation; 
                                ThumbX, ThumbY, ThumbW, ThumbH: Double;
                                Hovered, Dragging: Boolean;
                                CustomRadius: Double);
var
  trackCol, thumbCol: TFtRgbColor;
  rad: Double;
begin
  if CustomRadius >= 0.0 then rad := CustomRadius else rad := 3.0;
  trackCol := GetScrollBarTrackColor();
  thumbCol := GetScrollBarThumbColor();

  if Dragging then
  begin
    thumbCol.R := thumbCol.R * 0.8;
    thumbCol.G := thumbCol.G * 0.8;
    thumbCol.B := thumbCol.B * 0.8;
  end
  else if Hovered then
  begin
    thumbCol.R := thumbCol.R * 0.9;
    thumbCol.G := thumbCol.G * 0.9;
    thumbCol.B := thumbCol.B * 0.9;
  end;

  Canvas.DrawRect(Round(X), Round(Y), Round(W), Round(H), trackCol.R, trackCol.G, trackCol.B);
  Canvas.DrawRoundedRect(ThumbX, ThumbY, ThumbW, ThumbH, rad, thumbCol.R, thumbCol.G, thumbCol.B);
end;

function TFtTheme.GetMenuBackground(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, '', '');
  if st.HasBgColor then
    Result := MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B)
  else if FDarkMode then
    Result := MakeRgb(0.18, 0.20, 0.23)
  else
    Result := MakeRgb(0.98, 0.99, 1.00);
end;

function TFtTheme.GetMenuBorder(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, '', '');
  if st.HasBorderColor then
    Result := MakeRgb(st.BorderColor.R, st.BorderColor.G, st.BorderColor.B)
  else if FDarkMode then
    Result := MakeRgb(0.30, 0.33, 0.38)
  else
    Result := MakeRgb(0.85, 0.87, 0.90);
end;

function TFtTheme.GetMenuHoverBackground(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, ':hover', '');
  if st.HasBgColor then
    Result := MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B)
  else
    Result := MakeRgb(0.23, 0.51, 0.96);
end;

function TFtTheme.GetMenuHoverTextColor(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, ':hover', '');
  if st.HasTextColor then
    Result := MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else
    Result := MakeRgb(1.0, 1.0, 1.0);
end;

function TFtTheme.GetMenuDisabledTextColor(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
  normalTxt: TFtRgbColor;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, ':disabled', '');
  normalTxt := GetMenuTextColor();
  if st.HasTextColor and
     ((Abs(st.TextColor.R - normalTxt.R) > 0.002) or
      (Abs(st.TextColor.G - normalTxt.G) > 0.002) or
      (Abs(st.TextColor.B - normalTxt.B) > 0.002)) then
    Result := MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else if FDarkMode then
    Result := MakeRgb(0.44, 0.44, 0.48) // zinc-500 #71717a
  else
    Result := MakeRgb(0.58, 0.64, 0.72); // slate-400 #94a3b8
end;

function TFtTheme.GetMenuTextColor(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('menu', '', cls, '', '');
  if st.HasTextColor then
    Result := MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B)
  else if FDarkMode then
    Result := MakeRgb(0.95, 0.96, 0.97)
  else
    Result := MakeRgb(0.12, 0.15, 0.18);
end;

function TFtTheme.GetMenuSeparatorColor(): TFtRgbColor;
begin
  if FDarkMode then
    Result := MakeRgb(0.26, 0.28, 0.32)
  else
    Result := MakeRgb(0.88, 0.90, 0.92);
end;

procedure TFtTheme.DrawMenuBar(Canvas: TFtCanvas; X, Y, W, H: Integer);
var
  bg, bd: TFtRgbColor;
begin
  bg := GetMenuBackground();
  bd := GetMenuBorder();
  Canvas.DrawRect(X, Y, W, H, bg.R, bg.G, bg.B);
  Canvas.DrawRect(X, Y + H - 1, W, 1, bd.R, bd.G, bd.B);
end;

procedure TFtTheme.DrawMenuBarItem(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                                  const Caption: string; Font: TFtFont; 
                                  Hovered, Active: Boolean);
var
  bg, txt: TFtRgbColor;
  actualFont: TFtFont;
begin
  if Active or Hovered then
  begin
    bg := GetMenuHoverBackground();
    txt := GetMenuHoverTextColor();
    Canvas.DrawRoundedRect(X + 2, Y + 2, W - 4, H - 4, 4.0, bg.R, bg.G, bg.B);
  end
  else
    txt := GetMenuTextColor();

  if Caption <> '' then
  begin
    if not Assigned(Font) then actualFont := FtGetSystemFont() else actualFont := Font;
    Canvas.DrawTextCentered(X, Y, W, H, Caption, actualFont, txt.R, txt.G, txt.B);
  end;
end;

procedure TFtTheme.DrawPopupMenuPlate(Canvas: TFtCanvas; X, Y, W, H: Integer; CustomRadius: Double);
var
  bg, bd: TFtRgbColor;
  rad: Double;
begin
  if CustomRadius >= 0.0 then rad := CustomRadius else rad := 6.0;
  bg := GetMenuBackground();
  bd := GetMenuBorder();
  if rad > 0.0 then
  begin
    Canvas.DrawShadow(X, Y, W, H, rad, 0.0, 3.0, 10.0, 0.0, 0.0, 0.0, 0.14);
    Canvas.DrawRoundedRect(X, Y, W, H, rad, bg.R, bg.G, bg.B);
    Canvas.DrawRoundedRectOutline(X, Y, W, H, rad, 1.0, bd.R, bd.G, bd.B);
  end
  else
  begin
    Canvas.DrawRect(X, Y, W, H, bg.R, bg.G, bg.B);
    Canvas.DrawRoundedRectOutline(X, Y, W, H, 0.0, 1.0, bd.R, bd.G, bd.B);
  end;
end;

function TFtTheme.GetTooltipBackground(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('tooltip', '', cls, '', '');
  if st.HasBgColor then
    Exit(MakeRgb(st.BgColor.R, st.BgColor.G, st.BgColor.B));
  Result := GetMenuBackground();
end;

function TFtTheme.GetTooltipBorder(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('tooltip', '', cls, '', '');
  if st.HasBorderColor then
    Exit(MakeRgb(st.BorderColor.R, st.BorderColor.G, st.BorderColor.B));
  Result := GetMenuBorder();
end;

function TFtTheme.GetTooltipTextColor(): TFtRgbColor;
var
  st: TFtWidgetStyle;
  cls: string;
begin
  if FDarkMode then cls := 'dark' else cls := '';
  st := FtGetStyleSheet().ResolveStyle('tooltip', '', cls, '', '');
  if st.HasTextColor then
    Exit(MakeRgb(st.TextColor.R, st.TextColor.G, st.TextColor.B));
  Result := GetTextColor();
end;

procedure TFtTheme.DrawTooltipPlate(Canvas: TFtCanvas; X, Y, W, H: Integer; CustomRadius: Double);
var
  bg, bd: TFtRgbColor;
  rad: Double;
begin
  if CustomRadius >= 0.0 then rad := CustomRadius else rad := 0.0;
  bg := GetTooltipBackground();
  bd := GetTooltipBorder();
  if rad > 0.0 then
  begin
    Canvas.DrawShadow(X, Y, W, H, rad, 0.0, 2.0, 6.0, 0.0, 0.0, 0.0, 0.14);
    Canvas.DrawRoundedRect(X, Y, W, H, rad, bg.R, bg.G, bg.B);
    Canvas.DrawRoundedRectOutline(X, Y, W, H, rad, 1.0, bd.R, bd.G, bd.B);
  end
  else
  begin
    Canvas.DrawRect(X, Y, W, H, bg.R, bg.G, bg.B);
    Canvas.DrawRoundedRectOutline(X, Y, W, H, 0.0, 1.0, bd.R, bd.G, bd.B);
  end;
end;

procedure TFtTheme.DrawMenuHeader(Canvas: TFtCanvas; X, Y, W, H: Integer; const Title: string; Font: TFtFont);
var
  txt: TFtRgbColor;
  actualFont: TFtFont;
  txtY: Double;
begin
  if Title = '' then Exit;
  if FDarkMode then
    txt := MakeRgb(0.55, 0.58, 0.65)
  else
    txt := MakeRgb(0.45, 0.48, 0.55);

  if not Assigned(Font) then actualFont := FtGetSystemFont() else actualFont := Font;
  txtY := Y + (H / 2.0) + (actualFont.Ascent - actualFont.Descent) / 2.0;
  Canvas.DrawText(X + 8, txtY, Title, actualFont, txt.R, txt.G, txt.B);
end;

procedure TFtTheme.DrawPopupMenuItem(Canvas: TFtCanvas; X, Y, W, H: Integer; 
                                    const Caption, Shortcut: string; Font: TFtFont; 
                                    Hovered, Enabled, Checked, HasSubMenu: Boolean;
                                    const Icon: string);
var
  bg, txt: TFtRgbColor;
  actualFont: TFtFont;
  txtY, icX, icY, arm, leg: Double;
  isVectorIcon: Boolean;
begin
  if Hovered and Enabled then
  begin
    bg := GetMenuHoverBackground();
    txt := GetMenuHoverTextColor();
    Canvas.DrawRoundedRect(X + 3, Y + 1, W - 6, H - 2, 4.0, bg.R, bg.G, bg.B);
  end
  else if not Enabled then
  begin
    txt := GetMenuDisabledTextColor();
  end
  else
  begin
    txt := GetMenuTextColor();
  end;

  if not Assigned(Font) then actualFont := FtGetSystemFont() else actualFont := Font;
  txtY := Y + (H / 2.0) + (actualFont.Ascent - actualFont.Descent) / 2.0;

  isVectorIcon := False;
  icX := X + 13.0;
  icY := Y + (H * 0.5);
  arm := 4.2;

  if (Icon = 'wb:close') or (Icon = 'close') or (Icon = '×') or (Icon = #$C3#$97) then
  begin
    isVectorIcon := True;
    Canvas.DrawLine(icX - arm, icY - arm, icX + arm, icY + arm, 1.4, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX + arm, icY - arm, icX - arm, icY + arm, 1.4, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:minimize') or (Icon = 'minimize') or (Icon = '—') or (Icon = #$E2#$80#$94) or (Icon = '-') then
  begin
    isVectorIcon := True;
    Canvas.DrawLine(icX - arm, icY, icX + arm, icY, 1.4, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:maximize') or (Icon = 'maximize') or (Icon = '⤢') or (Icon = #$E2#$A4#$A2) then
  begin
    isVectorIcon := True;
    leg := arm * 0.75;
    Canvas.DrawLine(icX + arm - leg, icY - arm, icX + arm, icY - arm, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX + arm, icY - arm, icX + arm, icY - arm + leg, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm + leg, icY + arm, icX - arm, icY + arm, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm, icY + arm, icX - arm, icY + arm - leg, 1.3, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:restore') or (Icon = 'restore') or (Icon = '⤡') or (Icon = #$E2#$A4#$A1) then
  begin
    isVectorIcon := True;
    leg := arm * 0.65;
    Canvas.DrawLine(icX + arm * 0.35, icY - arm * 0.35 - leg, icX + arm * 0.35, icY - arm * 0.35, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX + arm * 0.35 + leg, icY - arm * 0.35, icX + arm * 0.35, icY - arm * 0.35, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm * 0.35, icY + arm * 0.35 + leg, icX - arm * 0.35, icY + arm * 0.35, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm * 0.35 - leg, icY + arm * 0.35, icX - arm * 0.35, icY + arm * 0.35, 1.3, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:shade') or (Icon = 'shade') or (Icon = '^') or (Icon = '⌃') or (Icon = #$E2#$8C#$83) or (Icon = '▴') or (Icon = #$E2#$96#$B4) then
  begin
    isVectorIcon := True;
    Canvas.DrawLine(icX - arm, icY + arm * 0.35, icX, icY - arm * 0.45, 1.3, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX, icY - arm * 0.45, icX + arm, icY + arm * 0.35, 1.3, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:pin') or (Icon = 'pin') or (Icon = '•') or (Icon = #$E2#$80#$A2) then
  begin
    isVectorIcon := True;
    Canvas.DrawCircle(icX, icY, 2.2, txt.R, txt.G, txt.B, 1.0);
  end
  else if (Icon = 'wb:menu') or (Icon = 'menu') or (Icon = '☰') or (Icon = #$E2#$98#$B0) then
  begin
    isVectorIcon := True;
    Canvas.DrawLine(icX - arm, icY - 2.8, icX + arm, icY - 2.8, 1.2, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm, icY, icX + arm, icY, 1.2, txt.R, txt.G, txt.B, 1.0);
    Canvas.DrawLine(icX - arm, icY + 2.8, icX + arm, icY + 2.8, 1.2, txt.R, txt.G, txt.B, 1.0);
  end;

  if not isVectorIcon then
  begin
    if Icon <> '' then
      Canvas.DrawText(X + 6, txtY, Icon, actualFont, txt.R, txt.G, txt.B)
    else if Checked then
      Canvas.DrawText(X + 6, txtY, #$E2#$9C#$93, actualFont, txt.R, txt.G, txt.B);
  end;

  if Caption <> '' then
  begin
    if Shortcut <> '' then
      Canvas.DrawTextLeft(X + 24, Y, W - Round(actualFont.GetTextWidth(Shortcut)) - 36, H, Caption, actualFont, txt.R, txt.G, txt.B)
    else
      Canvas.DrawTextLeft(X + 24, Y, W - 32, H, Caption, actualFont, txt.R, txt.G, txt.B);
  end;

  if Shortcut <> '' then
  begin
    if not Enabled then
      Canvas.DrawText(X + W - Round(actualFont.GetTextWidth(Shortcut)) - 16, txtY, Shortcut, actualFont, txt.R, txt.G, txt.B)
    else
      Canvas.DrawText(X + W - Round(actualFont.GetTextWidth(Shortcut)) - 16, txtY, Shortcut, actualFont, txt.R * 0.8, txt.G * 0.8, txt.B * 0.8);
  end;

  if HasSubMenu then
  begin
    if Hovered and Enabled then
      Canvas.DrawSubMenuArrow(X + W - 14.0, Y + H * 0.5, txt.R, txt.G, txt.B, 1.0)
    else if not Enabled then
      Canvas.DrawSubMenuArrow(X + W - 14.0, Y + H * 0.5, txt.R, txt.G, txt.B, 0.5)
    else
      Canvas.DrawSubMenuArrow(X + W - 14.0, Y + H * 0.5, txt.R, txt.G, txt.B, 0.75);
  end;
end;

procedure TFtTheme.DrawMenuSeparator(Canvas: TFtCanvas; X, Y, W: Integer);
var
  sep: TFtRgbColor;
begin
  sep := GetMenuSeparatorColor();
  Canvas.DrawRect(X + 6, Y, W - 12, 1, sep.R, sep.G, sep.B);
end;

{ TFtThemeManager }

constructor TFtThemeManager.Create();
var
  envDm, envTheme, homeDir, iniPath: string;
  resolvedDark: Boolean;
  ini: TIniFile;
begin
  inherited Create();
  FCurrentTheme := TFtTheme.Create('default');
  FDarkMode := False;
  FExplicitDarkMode := False;
  FExplicitTheme := False;
  FThemes := TStringList.Create();
  FOnThemeChange := nil;

  ScanThemeDirectories();
  SetTheme('default');
  FExplicitTheme := False;

  // Universal theme detection
  resolvedDark := False;
  envDm := LowerCase(Trim(GetEnvironmentVariable('FT_DARK_MODE')));
  envTheme := LowerCase(Trim(GetEnvironmentVariable('FT_THEME')));
  if envTheme = '' then
    envTheme := LowerCase(Trim(GetEnvironmentVariable('SAMARINDA_THEME')));
  if envTheme = '' then
    envTheme := LowerCase(Trim(GetEnvironmentVariable('KIRANA_THEME')));

  if (envDm = '1') or (envDm = 'true') or (envDm = 'yes') or (envDm = 'dark') then
    resolvedDark := True
  else if (envDm = '0') or (envDm = 'false') or (envDm = 'no') or (envDm = 'light') then
    resolvedDark := False
  else if (envTheme = 'dark') or (Pos('dark', envTheme) > 0) then
    resolvedDark := True
  else if (envTheme = 'light') or (Pos('light', envTheme) > 0) then
    resolvedDark := False
  else
  begin
    homeDir := GetEnvironmentVariable('HOME');
    if homeDir <> '' then
    begin
      iniPath := homeDir + '/.config/samarinda/settings.ini';
      if FileExists(iniPath) then
      begin
        try
          ini := TIniFile.Create(iniPath);
          try
            if ini.ValueExists('Appearance', 'darkmode') then
              resolvedDark := ini.ReadBool('Appearance', 'darkmode', False)
            else if ini.ValueExists('Appearance', 'DarkMode') then
              resolvedDark := ini.ReadBool('Appearance', 'DarkMode', False);
          finally
            ini.Free();
          end;
        except
        end;
      end;
    end;
  end;

  SetDarkModeInternal(resolvedDark);
  FExplicitDarkMode := False;
end;

procedure TFtThemeManager.SetDarkMode(AValue: Boolean);
begin
  FExplicitDarkMode := True;
  SetDarkModeInternal(AValue);
end;

procedure TFtThemeManager.SetDarkModeInternal(AValue: Boolean);
begin
  if FDarkMode <> AValue then
  begin
    FDarkMode := AValue;
    FtSetCssDarkMode(AValue);
    if Assigned(FCurrentTheme) then
      FCurrentTheme.DarkMode := AValue;
    if Assigned(FOnThemeChange) then
      FOnThemeChange();
  end;
end;

destructor TFtThemeManager.Destroy();
begin
  FThemes.Free();
  FCurrentTheme.Free();
  inherited Destroy();
end;

function TFtThemeManager.FindThemePath(const AName: string): string;
var
  lower: string;
begin
  lower := LowerCase(Trim(AName));
  Result := FThemes.Values[lower];
  if (Result = '') or not FileExists(Result) then
  begin
    if FileExists('themes/' + lower + '.css') then
      Result := 'themes/' + lower + '.css'
    else if FileExists('../themes/' + lower + '.css') then
      Result := '../themes/' + lower + '.css';
  end;
end;

function TFtThemeManager.SetTheme(const AName: string): Boolean;
var
  lowerName, path: string;
begin
  lowerName := LowerCase(Trim(AName));
  FExplicitTheme := True;
  if lowerName = '' then lowerName := 'default';

  path := FindThemePath(lowerName);
  if (path <> '') and FileExists(path) then
  begin
    Result := FtGetStyleSheet().LoadFromFile(path);
  end
  else if lowerName = 'default' then
  begin
    Result := FtGetStyleSheet().LoadFromString(DEFAULT_THEME_CSS);
  end
  else
    Result := False;

  if Result then
  begin
    FCurrentTheme.Name := lowerName;
    FCurrentTheme.DarkMode := FDarkMode;
    if Assigned(FOnThemeChange) then
      FOnThemeChange();
  end;
end;

function TFtThemeManager.GetThemeName(): string;
begin
  if Assigned(FCurrentTheme) then
    Result := FCurrentTheme.Name
  else
    Result := 'default';
end;

function TFtThemeManager.GetAvailableThemes(): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to FThemes.Count - 1 do
  begin
    if Result <> '' then Result := Result + ',';
    Result := Result + FThemes.Names[i];
  end;
  if (Result = '') or (Pos('default', Result) = 0) then
  begin
    if Result <> '' then Result := 'default,' + Result else Result := 'default';
  end;
end;

function TFtThemeManager.HasDarkMode(const AName: string): Boolean;
begin
  Result := True;
end;

function TFtThemeManager.LoadThemeFile(const AFilePath: string): Boolean;
var
  cleanPath, baseName: string;
begin
  Result := False;
  cleanPath := Trim(AFilePath);
  if not FileExists(cleanPath) then Exit;

  baseName := LowerCase(ChangeFileExt(ExtractFileName(cleanPath), ''));
  if baseName <> '' then
  begin
    FThemes.Values[baseName] := cleanPath;
    Result := True;
  end;
end;

function TFtThemeManager.LoadThemeDir(const ADirPath: string): Integer;
var
  sr: TSearchRec;
  cleanDir: string;
begin
  Result := 0;
  cleanDir := ExcludeTrailingPathDelimiter(ADirPath);
  if not DirectoryExists(cleanDir) then Exit;

  if FindFirst(cleanDir + '/*.css', faAnyFile, sr) = 0 then
  begin
    repeat
      if (sr.Attr and faDirectory = 0) then
      begin
        if LoadThemeFile(cleanDir + '/' + sr.Name) then
          Inc(Result);
      end;
    until FindNext(sr) <> 0;
    FindClose(sr);
  end;
end;

procedure TFtThemeManager.ScanThemeDirectories();
var
  homeDir, customPath, dirItem: string;
  posDelim: Integer;
begin
  // Built-in themes in themes/ directory
  LoadThemeDir('themes');
  LoadThemeDir('../themes');
  LoadThemeDir('../../themes');

  homeDir := GetEnvironmentVariable('HOME');
  customPath := GetEnvironmentVariable('FT_THEME_PATH');
  while customPath <> '' do
  begin
    posDelim := Pos(':', customPath);
    if posDelim > 0 then
    begin
      dirItem := Copy(customPath, 1, posDelim - 1);
      Delete(customPath, 1, posDelim);
    end
    else
    begin
      dirItem := customPath;
      customPath := '';
    end;
    if dirItem <> '' then
      LoadThemeDir(Trim(dirItem));
  end;

  if homeDir <> '' then
  begin
    LoadThemeDir(homeDir + '/.config/floria/themes');
    LoadThemeDir(homeDir + '/.local/share/floria/themes');
  end;

  LoadThemeDir('/usr/share/floria/themes');
  LoadThemeDir('/etc/floria/themes');
end;

function TFtThemeManager.GetCornerRadius(): Double;
begin
  if Assigned(FCurrentTheme) then
    Result := FCurrentTheme.CornerRadius
  else
    Result := 6.0;
end;

procedure TFtThemeManager.SetCornerRadius(AValue: Double);
begin
  if Assigned(FCurrentTheme) then
  begin
    FCurrentTheme.CornerRadius := AValue;
    if Assigned(FOnThemeChange) then
      FOnThemeChange();
  end;
end;

function TFtThemeManager.GetEnableShadow(): Boolean;
begin
  if Assigned(FCurrentTheme) then
    Result := FCurrentTheme.EnableShadow
  else
    Result := True;
end;

procedure TFtThemeManager.SetEnableShadow(AValue: Boolean);
begin
  if Assigned(FCurrentTheme) then
  begin
    FCurrentTheme.EnableShadow := AValue;
    if Assigned(FOnThemeChange) then
      FOnThemeChange();
  end;
end;

function FtThemeManager(): TFtThemeManager;
begin
  if not Assigned(uThemeManager) then
    uThemeManager := TFtThemeManager.Create();
  Result := uThemeManager;
end;

function FtGetTheme(): TFtTheme;
begin
  Result := FtThemeManager().CurrentTheme;
end;

function FtSetTheme(const AName: string): Boolean;
begin
  Result := FtThemeManager().SetTheme(AName);
end;

function FtGetThemeName(): string;
begin
  Result := FtThemeManager().GetThemeName();
end;

function FtGetAvailableThemes(): string;
begin
  Result := FtThemeManager().GetAvailableThemes();
end;

function FtGetDarkMode(): Boolean;
begin
  Result := FtThemeManager().DarkMode;
end;

procedure FtSetDarkMode(AValue: Boolean);
begin
  FtThemeManager().DarkMode := AValue;
  if Assigned(FtThemeManager().OnThemeChange) then
    FtThemeManager().OnThemeChange();
end;

procedure FtSetDarkModeInternal(AValue: Boolean);
begin
  FtThemeManager().SetDarkModeInternal(AValue);
  if Assigned(FtThemeManager().OnThemeChange) then
    FtThemeManager().OnThemeChange();
end;

function FtThemeIsExplicitDarkMode(): Boolean;
begin
  Result := FtThemeManager().ExplicitDarkMode;
end;

function FtThemeHasDarkMode(const AName: string): Boolean;
begin
  Result := FtThemeManager().HasDarkMode(AName);
end;

function FtThemeLoadFile(const AFilePath: string): Boolean;
begin
  Result := FtThemeManager().LoadThemeFile(AFilePath);
end;

function FtThemeLoadDir(const ADirPath: string): Integer;
begin
  Result := FtThemeManager().LoadThemeDir(ADirPath);
end;

function FtGetCornerRadius(): Double;
begin
  Result := FtThemeManager().CornerRadius;
end;

procedure FtSetCornerRadius(AValue: Double);
begin
  FtThemeManager().CornerRadius := AValue;
end;

function FtGetEnableShadow(): Boolean;
begin
  Result := FtThemeManager().EnableShadow;
end;

procedure FtSetEnableShadow(AValue: Boolean);
begin
  FtThemeManager().EnableShadow := AValue;
end;

finalization
  if Assigned(uThemeManager) then
  begin
    uThemeManager.Free();
    uThemeManager := nil;
  end;

end.
