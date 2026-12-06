unit Ft.Widget.Buttons;

{$mode objfpc}{$H+}

interface

uses
  ctypes, SysUtils, Classes, Math,
  Floria.Canvas.CPU, Floria.Font,
  Floria.Image.Core, Floria.Image.BMP, Floria.Image.PNG, Floria.Image.JPEG, Floria.Image.WebP,
  Floria.SVG.DOM, Floria.SVG.Parser, Floria.SVG.Rasterizer,
  Ft.Canvas,
  Ft.Widget, Ft.Widget.Texts, Ft.Theme, Ft.Css, Ft.Animation;

type
    TFtClickCallback = procedure(Sender: Pointer; UserData: Pointer); cdecl;
  TFtHoverCallback = procedure(Sender: Pointer; Hovered: cint32; UserData: Pointer); cdecl;
  TFtPressCallback = procedure(Sender: Pointer; Pressed: cint32; UserData: Pointer); cdecl;
  TFtToggleCallback = procedure(Sender: Pointer; Toggled: cint32; UserData: Pointer); cdecl;

  TFtButtonIconPosition = (
    ftbipLeft = 0,    // Icon to the left of text (default)
    ftbipRight = 1,   // Icon to the right of text
    ftbipTop = 2,     // Icon above text
    ftbipOnly = 3     // Icon only (centered, text hidden/ignored)
  );

  TFtButtonPaintCallback = procedure(Sender: Pointer; Canvas: Pointer; X, Y, W, H: Double; State: cint32; UserData: Pointer); cdecl;

  TFtButton = class(TFtWidget)
  private
    FState: TFtButtonState;
    FIsMouseDown: Boolean;
    FCanToggle: Boolean;
    FToggled: Boolean;
    FFlat: Boolean;
    FCornerRadius: Double;
    FEnableShadow: Integer;
    FOnClick: TFtClickCallback;
    FOnHover: TFtHoverCallback;
    FOnPress: TFtPressCallback;
    FOnToggle: TFtToggleCallback;
    FUserData: Pointer;

    // Icon support
    FIcon: TFloriaImage;
    FOwnsIcon: Boolean;
    FSVGContent: string;
    FIconPosition: TFtButtonIconPosition;
    FIconWidth: Integer;
    FIconHeight: Integer;
    FIconGap: Integer;
    FPaddingX: Double;
    FAlignment: TFtTextAlignment;
    FHasExplicitAlignment: Boolean;

    // Custom drawing callbacks
    FOnPaintIcon: TFtButtonPaintCallback;
    FOnPaintIconUserData: Pointer;
    FOnPaint: TFtButtonPaintCallback;
    FOnPaintUserData: Pointer;

    procedure SetToggled(AValue: Boolean);
    procedure SetCanToggle(AValue: Boolean);
    procedure SetFlat(AValue: Boolean);
    function IsEffectiveFlat(): Boolean;
    procedure SetCornerRadius(AValue: Double);
    procedure SetEnableShadow(AValue: Integer);
    procedure SetIconPosition(AValue: TFtButtonIconPosition);
    procedure SetIconWidth(AValue: Integer);
    procedure SetIconHeight(AValue: Integer);
    procedure SetIconGap(AValue: Integer);
    procedure SetPaddingX(AValue: Double);
    procedure SetAlignment(AValue: TFtTextAlignment);
    procedure ReloadIconSVG();
  public
    Text: string;
    constructor Create(AParent: TFtWidget); override;
    destructor Destroy(); override;

    procedure ClearIcon();
    procedure SetIconBitmap(ABitmap: TFloriaImage; AOwnsBitmap: Boolean = False);
    procedure LoadIconFromFile(const AFilePath: string);
    procedure LoadIconFromSVG(const ASVGContent: string);
    procedure SetIconSize(AWidth, AHeight: Integer);
    procedure GetIconSize(out AWidth, AHeight: Integer);

    function GetElementType(): string; override;
    function GetStatePseudoClass(): string; override;
    function GetEffectiveHint(): string; override;
    function GetEffectiveAlignment(): TFtTextAlignment;
    function GetPreferredWidth(): Integer; override;
    function GetPreferredHeight(): Integer; override;
    procedure SetEnabled(AValue: Boolean); override;
    procedure Draw(Canvas: TFtCanvas); override;
    procedure Click(); override;
    procedure MouseEnter(); override;
    procedure MouseLeave(); override;
    procedure MouseDown(AX, AY: Integer; AButton: Integer); override;
    procedure MouseUp(AX, AY: Integer; AButton: Integer); override;
    procedure KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string); override;
    procedure KeyUp(AKeySym: Cardinal; AState: Cardinal); override;
    procedure LostFocus(); override;

    property State: TFtButtonState read FState;
    property CanToggle: Boolean read FCanToggle write SetCanToggle;
    property Toggled: Boolean read FToggled write SetToggled;
    property Flat: Boolean read FFlat write SetFlat;
    property CornerRadius: Double read FCornerRadius write SetCornerRadius;
    property EnableShadow: Integer read FEnableShadow write SetEnableShadow;
    property OnClick: TFtClickCallback read FOnClick write FOnClick;
    property OnHover: TFtHoverCallback read FOnHover write FOnHover;
    property OnPress: TFtPressCallback read FOnPress write FOnPress;
    property OnToggle: TFtToggleCallback read FOnToggle write FOnToggle;
    property UserData: Pointer read FUserData write FUserData;

    property Icon: TFloriaImage read FIcon;
    property OwnsIcon: Boolean read FOwnsIcon write FOwnsIcon;
    property IconPosition: TFtButtonIconPosition read FIconPosition write SetIconPosition;
    property IconWidth: Integer read FIconWidth write SetIconWidth;
    property IconHeight: Integer read FIconHeight write SetIconHeight;
    property IconGap: Integer read FIconGap write SetIconGap;
    property PaddingX: Double read FPaddingX write SetPaddingX;
    property Alignment: TFtTextAlignment read FAlignment write SetAlignment;
    property OnPaintIcon: TFtButtonPaintCallback read FOnPaintIcon write FOnPaintIcon;
    property OnPaintIconUserData: Pointer read FOnPaintIconUserData write FOnPaintIconUserData;
    property OnPaint: TFtButtonPaintCallback read FOnPaint write FOnPaint;
    property OnPaintUserData: Pointer read FOnPaintUserData write FOnPaintUserData;
  end;

  TFtToggleButton = class(TFtButton)
  public
    constructor Create(AParent: TFtWidget); override;
  end;

  TFtWindowButtonKind = (
    ftwbClose,      // '×' vector cross with scarlet glowing halo on hover/click
    ftwbMinimize,   // '—' horizontal dash with amber halo on hover/click
    ftwbMaximize,   // Dual outward chevrons (Mac-style) with emerald halo on hover/click
    ftwbRestore,    // Dual inward chevrons (Mac-style) with emerald halo on hover/click
    ftwbShade,      // '▴' window rollup chevron
    ftwbPin,        // '•' pin / stick-on-top indicator
    ftwbMenu,       // '☰' window hamburger / dots menu
    ftwbAdd         // '+' new tab / add button
  );

  TFtWindowButtonStyle = (
    ftwsCircle,     // Circular pill/halo (macOS traffic lights, modern tabs)
    ftwsSquircle,   // Rounded rectangle (modern GTK / GNOME header bar)
    ftwsSquare      // Flat rectangle (traditional Windows caption button)
  );

  TFtWindowButton = class(TFtWidget)
  private
    FKind: TFtWindowButtonKind;
    FStyle: TFtWindowButtonStyle;
    FState: TFtButtonState;
    FIsMouseDown: Boolean;
    FGlyphArm: Double;
    FHoverProgress: Double;
    FTransitionStartMs: QWord;
    FTransitionDurationMs: Integer;
    FEffectiveDurationMs: Integer;
    FTransitionStartVal: Double;
    FTransitionTargetVal: Double;
    FTransitionActive: Boolean;
    FOnClick: TFtClickCallback;
    FOnHover: TFtHoverCallback;
    FOnPress: TFtPressCallback;
    FUserData: Pointer;
    procedure SetKind(AValue: TFtWindowButtonKind);
    procedure SetStyle(AValue: TFtWindowButtonStyle);
    procedure SetGlyphArm(AValue: Double);
    procedure SetTransitionDuration(AValue: Integer);
    procedure StartHoverTransition(ATarget: Double);
  protected
    procedure SetEnabled(AValue: Boolean); override;
  public
    constructor Create(AParent: TFtWidget); override;
    constructor CreateKind(AParent: TFtWidget; AKind: TFtWindowButtonKind; AStyle: TFtWindowButtonStyle = ftwsCircle);
    destructor Destroy(); override;

    function GetElementType(): string; override;
    function GetStatePseudoClass(): string; override;
    function GetEffectiveHint(): string; override;

    procedure Draw(Canvas: TFtCanvas); override;
    procedure Click(); override;
    procedure MouseEnter(); override;
    procedure MouseLeave(); override;
    procedure MouseDown(AX, AY: Integer; AButton: Integer); override;
    procedure MouseUp(AX, AY: Integer; AButton: Integer); override;

    class procedure DrawWindowButton(
      Canvas: TFtCanvas;
      BX, BY, BW, BH: Double;
      AKind: TFtWindowButtonKind;
      AStyle: TFtWindowButtonStyle;
      AState: TFtButtonState;
      DarkMode: Boolean;
      AGlyphArm: Double = 0.0;
      AHoverProgress: Double = -1.0
    );

    property Kind: TFtWindowButtonKind read FKind write SetKind;
    property Style: TFtWindowButtonStyle read FStyle write SetStyle;
    property State: TFtButtonState read FState;
    property GlyphArm: Double read FGlyphArm write SetGlyphArm;
    property TransitionDuration: Integer read FTransitionDurationMs write SetTransitionDuration;
    property HoverProgress: Double read FHoverProgress;
    property OnClick: TFtClickCallback read FOnClick write FOnClick;
    property OnHover: TFtHoverCallback read FOnHover write FOnHover;
    property OnPress: TFtPressCallback read FOnPress write FOnPress;
    property UserData: Pointer read FUserData write FUserData;
  end;

implementation

{ TFtButton }

constructor TFtButton.Create(AParent: TFtWidget);
begin
  inherited Create(AParent);
  FFocusable := True;
  FState := ftbsNormal;
  FIsMouseDown := False;
  FCanToggle := False;
  FToggled := False;
  FFlat := False;
  FCornerRadius := -1.0;
  FEnableShadow := -1;
  FOnClick := nil;
  FOnHover := nil;
  FOnPress := nil;
  FOnToggle := nil;
  FUserData := nil;

  // Icon defaults
  FIcon := nil;
  FOwnsIcon := False;
  FIconPosition := ftbipLeft;
  FIconWidth := 0;
  FIconHeight := 0;
  FIconGap := 6;
  FPaddingX := -1.0;
  FAlignment := fttaCenter;
  FHasExplicitAlignment := False;
  FOnPaintIcon := nil;
  FOnPaintIconUserData := nil;
  FOnPaint := nil;
  FOnPaintUserData := nil;
end;

destructor TFtButton.Destroy();
begin
  ClearIcon();
  inherited Destroy();
end;

procedure TFtButton.ClearIcon();
begin
  if FOwnsIcon and Assigned(FIcon) then
  begin
    FIcon.Free();
    FIcon := nil;
  end
  else
    FIcon := nil;
  FOwnsIcon := False;
  FSVGContent := '';
  Invalidate();
end;

procedure TFtButton.SetIconBitmap(ABitmap: TFloriaImage; AOwnsBitmap: Boolean = False);
begin
  ClearIcon();
  FIcon := ABitmap;
  FOwnsIcon := AOwnsBitmap;
  FSVGContent := '';
  Invalidate();
end;

procedure TFtButton.ReloadIconSVG();
var
  svgDoc: TSVGDocument;
  tw, th: Integer;
begin
  if FSVGContent = '' then Exit;
  try
    svgDoc := TSVGParser.ParseString(FSVGContent);
    if Assigned(svgDoc) then
    begin
      try
        tw := FIconWidth;
        th := FIconHeight;
        if (tw <= 0) and (svgDoc.GetIntrinsicWidth() > 0) then
          tw := Round(svgDoc.GetIntrinsicWidth());
        if (th <= 0) and (svgDoc.GetIntrinsicHeight() > 0) then
          th := Round(svgDoc.GetIntrinsicHeight());
        if tw <= 0 then tw := 16;
        if th <= 0 then th := 16;
        if FOwnsIcon and Assigned(FIcon) then
          FIcon.Free();
        FIcon := TFloriaSVGRenderer.RenderToImage(svgDoc, tw, th, True);
        FOwnsIcon := True;
      finally
        svgDoc.Free();
      end;
    end;
  except
    // Keep existing icon if reload fails
  end;
end;

procedure TFtButton.LoadIconFromFile(const AFilePath: string);
var
  sl: TStringList;
begin
  ClearIcon();
  if not FileExists(AFilePath) then Exit;
  if LowerCase(ExtractFileExt(AFilePath)) = '.svg' then
  begin
    try
      sl := TStringList.Create();
      try
        sl.LoadFromFile(AFilePath);
        LoadIconFromSVG(sl.Text);
      finally
        sl.Free();
      end;
    except
      FIcon := nil;
    end;
  end
  else
  begin
    try
      FIcon := TFloriaImage.CreateFromFile(AFilePath);
      FOwnsIcon := True;
    except
      FIcon := nil;
    end;
  end;
  Invalidate();
end;

procedure TFtButton.LoadIconFromSVG(const ASVGContent: string);
var
  svgDoc: TSVGDocument;
  tw, th: Integer;
begin
  ClearIcon();
  if ASVGContent = '' then Exit;
  FSVGContent := ASVGContent;
  try
    svgDoc := TSVGParser.ParseString(ASVGContent);
    if Assigned(svgDoc) then
    begin
      try
        tw := FIconWidth;
        th := FIconHeight;
        if (tw <= 0) and (svgDoc.GetIntrinsicWidth() > 0) then
          tw := Round(svgDoc.GetIntrinsicWidth());
        if (th <= 0) and (svgDoc.GetIntrinsicHeight() > 0) then
          th := Round(svgDoc.GetIntrinsicHeight());
        if tw <= 0 then tw := 16;
        if th <= 0 then th := 16;
        FIcon := TFloriaSVGRenderer.RenderToImage(svgDoc, tw, th, True);
        FOwnsIcon := True;
      finally
        svgDoc.Free();
      end;
    end;
  except
    FIcon := nil;
  end;
  Invalidate();
end;

procedure TFtButton.SetIconSize(AWidth, AHeight: Integer);
begin
  if (FIconWidth <> AWidth) or (FIconHeight <> AHeight) then
  begin
    FIconWidth := AWidth;
    FIconHeight := AHeight;
    if FSVGContent <> '' then
      ReloadIconSVG();
    Invalidate();
  end;
end;

procedure TFtButton.GetIconSize(out AWidth, AHeight: Integer);
begin
  AWidth := FIconWidth;
  AHeight := FIconHeight;
end;

procedure TFtButton.SetIconPosition(AValue: TFtButtonIconPosition);
begin
  if FIconPosition <> AValue then
  begin
    FIconPosition := AValue;
    Invalidate();
  end;
end;

procedure TFtButton.SetIconWidth(AValue: Integer);
begin
  if FIconWidth <> AValue then
  begin
    FIconWidth := AValue;
    if FSVGContent <> '' then
      ReloadIconSVG();
    Invalidate();
  end;
end;

procedure TFtButton.SetIconHeight(AValue: Integer);
begin
  if FIconHeight <> AValue then
  begin
    FIconHeight := AValue;
    if FSVGContent <> '' then
      ReloadIconSVG();
    Invalidate();
  end;
end;

procedure TFtButton.SetIconGap(AValue: Integer);
begin
  if FIconGap <> AValue then
  begin
    FIconGap := AValue;
    Invalidate();
  end;
end;

procedure TFtButton.SetPaddingX(AValue: Double);
begin
  if FPaddingX <> AValue then
  begin
    FPaddingX := AValue;
    Invalidate();
  end;
end;

procedure TFtButton.SetAlignment(AValue: TFtTextAlignment);
begin
  FHasExplicitAlignment := True;
  if FAlignment <> AValue then
  begin
    FAlignment := AValue;
    Invalidate();
  end;
end;

function TFtButton.GetEffectiveAlignment(): TFtTextAlignment;
var
  st: TFtWidgetStyle;
begin
  if FHasExplicitAlignment then
    Result := FAlignment
  else
  begin
    st := GetResolvedStyle();
    if st.HasTextAlign then
    begin
      if (st.TextAlign = 'left') or (st.TextAlign = 'start') then
        Result := fttaLeft
      else if (st.TextAlign = 'right') or (st.TextAlign = 'end') then
        Result := fttaRight
      else if st.TextAlign = 'center' then
        Result := fttaCenter
      else
        Result := FAlignment;
    end
    else
      Result := FAlignment;
  end;
end;

procedure TFtButton.SetCornerRadius(AValue: Double);
begin
  if FCornerRadius <> AValue then
  begin
    FCornerRadius := AValue;
    Invalidate();
  end;
end;

function TFtButton.GetPreferredWidth(): Integer;
var
  fnt: TFtFont;
  reqW: Integer;
begin
  if FPreferredWidth > 0 then Exit(FPreferredWidth);
  reqW := 24; // padding
  if Text <> '' then
  begin
    fnt := GetFont();
    if Assigned(fnt) then
      reqW := reqW + Round(fnt.GetTextWidth(Text));
  end;
  if Assigned(FIcon) or Assigned(FOnPaintIcon) then
    reqW := reqW + FIconWidth + FIconGap;
  Result := Max(32, reqW);
end;

function TFtButton.GetPreferredHeight(): Integer;
var
  fnt: TFtFont;
begin
  if FPreferredHeight > 0 then Exit(FPreferredHeight);
  fnt := GetFont();
  if Assigned(fnt) then
    Result := Max(28, Round(fnt.Size * 1.5) + 10)
  else
    Result := 32;
end;

procedure TFtButton.SetEnableShadow(AValue: Integer);
begin
  if FEnableShadow <> AValue then
  begin
    FEnableShadow := AValue;
    Invalidate();
  end;
end;

procedure TFtButton.SetCanToggle(AValue: Boolean);
begin
  if FCanToggle <> AValue then
  begin
    FCanToggle := AValue;
    if not FCanToggle and FToggled then
      SetToggled(False);
  end;
end;

procedure TFtButton.SetFlat(AValue: Boolean);
begin
  if FFlat <> AValue then
  begin
    FFlat := AValue;
    Invalidate();
  end;
end;

function TFtButton.IsEffectiveFlat(): Boolean;
begin
  Result := FFlat or (Pos('flat', FStyleClass) > 0);
end;

procedure TFtButton.SetToggled(AValue: Boolean);
begin
  if FToggled <> AValue then
  begin
    FToggled := AValue;
    InvalidateStyle();
    Invalidate();
    if Assigned(FOnToggle) then
    begin
      if FToggled then
        FOnToggle(Self, 1, FUserData)
      else
        FOnToggle(Self, 0, FUserData);
    end;
  end;
end;

function TFtButton.GetElementType(): string;
begin
  Result := 'button';
end;

function TFtButton.GetStatePseudoClass(): string;
begin
  if not FEnabled then
    Result := ':disabled'
  else if FState = ftbsPressed then
    Result := ':active'
  else if FState = ftbsHovered then
    Result := ':hover'
  else if FCanToggle and FToggled then
    Result := ':checked'
  else if FFocused then
    Result := ':focus'
  else
    Result := '';
end;

function TFtButton.GetEffectiveHint(): string;
var
  f: TFtFont;
begin
  if not FShowHint or not Visible then Exit('');
  if FHint <> '' then Exit(FHint);
  if Text = '' then Exit('');
  f := GetFont();
  if not Assigned(f) then f := FtGetSystemFont();
  if Assigned(f) and (Width > 0) and (f.GetTextWidth(Text) > (Width - 16.0)) then
    Result := Text
  else
    Result := '';
end;

procedure TFtButton.SetEnabled(AValue: Boolean);
begin
  if FEnabled <> AValue then
  begin
    inherited SetEnabled(AValue);
    if not FEnabled then
    begin
      FState := ftbsNormal;
      FIsMouseDown := False;
    end;
    InvalidateStyle();
    Invalidate();
  end;
end;

procedure TFtButton.MouseEnter();
begin
  if not FEnabled then Exit;
  if FIsMouseDown then
    FState := ftbsPressed
  else
    FState := ftbsHovered;
  InvalidateStyle();
  Invalidate();
  if Assigned(FOnHover) then
    FOnHover(Self, 1, FUserData);
end;

procedure TFtButton.MouseLeave();
begin
  if not FEnabled then Exit;
  FState := ftbsNormal;
  InvalidateStyle();
  Invalidate();
  if Assigned(FOnHover) then
    FOnHover(Self, 0, FUserData);
end;

procedure TFtButton.MouseDown(AX, AY: Integer; AButton: Integer);
begin
  if not FEnabled then Exit;
  if (AButton in [4, 5, 6, 7]) and Assigned(Parent) then
    Parent.MouseDown(AX, AY, AButton);
  if AButton = 1 then
  begin
    FIsMouseDown := True;
    FState := ftbsPressed;
    InvalidateStyle();
    Invalidate();
    if Assigned(FOnPress) then
      FOnPress(Self, 1, FUserData);
  end;
end;

procedure TFtButton.MouseUp(AX, AY: Integer; AButton: Integer);
begin
  if not FEnabled then Exit;
  if AButton = 1 then
  begin
    FIsMouseDown := False;
    if (AX >= X) and (AX < X + Width) and (AY >= Y) and (AY < Y + Height) then
      FState := ftbsHovered
    else
      FState := ftbsNormal;
    InvalidateStyle();
    Invalidate();
    if Assigned(FOnPress) then
      FOnPress(Self, 0, FUserData);
  end;
end;

procedure TFtButton.Click();
begin
  if not FEnabled then Exit;
  if FCanToggle then
    SetToggled(not FToggled);
  if Assigned(FOnClick) then
    FOnClick(Self, FUserData);
end;

procedure TFtButton.Draw(Canvas: TFtCanvas);
var
  effRadius: Double;
  st: TFtWidgetStyle;
  bw: Double;
  txtFont: TFtFont;
  txtR, txtG, txtB: Double;
  haloR, haloG, haloB: Double;
  shiftY: Integer;
  hasIcon, hasCustomIcon, hasText: Boolean;
  iw, ih, tw, th: Double;
  totalW, totalH, contentX, contentY: Double;
  iconX, iconY, textX, textY: Double;
  gap: Double;
  iconAlpha: Double;
  availW: Double;
  fitCaption: string;
  effAlign: TFtTextAlignment;
  padX: Double;
  curW: Double;
  effFlat: Boolean;
begin
  if not Visible then Exit;

  st := GetResolvedStyle();
  effAlign := GetEffectiveAlignment();
  effFlat := IsEffectiveFlat();
  padX := 8.0;
  if FPaddingX >= 0.0 then padX := FPaddingX;

  hasIcon := Assigned(FIcon) and (FIcon.Width > 0) and (FIcon.Height > 0);
  hasCustomIcon := Assigned(FOnPaintIcon);
  hasText := (Text <> '') and (FIconPosition <> ftbipOnly);

  if st.HasBgColor or st.HasBorderColor or st.HasBorderRadius or st.HasBorderWidth or st.HasTextColor then
  begin
    if st.HasBorderRadius then
      effRadius := st.BorderRadius
    else if FCornerRadius >= 0.0 then
      effRadius := FCornerRadius
    else
      effRadius := FtGetTheme().CornerRadius;

    // 1. Signature Floria squircle hover halo bloom
    if not effFlat and (FState = ftbsHovered) and (effRadius > 0.0) then
    begin
      if st.HasBorderColor then
      begin
        haloR := st.BorderColor.R;
        haloG := st.BorderColor.G;
        haloB := st.BorderColor.B;
      end
      else if FtGetDarkMode() then
      begin
        haloR := 0.38; haloG := 0.65; haloB := 0.98;
      end
      else
      begin
        haloR := 0.23; haloG := 0.51; haloB := 0.96;
      end;
      Canvas.DrawRoundedRect(X - 1.5, Y - 1.5, Width + 3.0, Height + 3.0, effRadius + 1.0, haloR, haloG, haloB, 0.20);
    end;

    // 2. Drop shadow
    if not effFlat and
       ((st.HasShadow and st.EnableShadow) or
       (not st.HasShadow and (FEnableShadow = 1)) or
       (not st.HasShadow and (FEnableShadow = -1) and FtGetTheme().EnableShadow)) then
    begin
      if FState <> ftbsPressed then
        Canvas.DrawShadow(X, Y, Width, Height, effRadius, 0.0, FtGetTheme().ShadowOffsetY, FtGetTheme().ShadowBlur, 0.0, 0.0, 0.0, FtGetTheme().ShadowOpacity);
    end;

    // 3. Background
    if st.HasBgColor then
    begin
      if (not effFlat or (FState <> ftbsNormal) or FToggled) and (st.BgColor.A > 0.0) then
        Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, st.BgColor.R, st.BgColor.G, st.BgColor.B, st.BgColor.A);
    end
    else if not effFlat or FToggled then
      Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, 0.23, 0.51, 0.96, 1.0)
    else if FState = ftbsHovered then
    begin
      if FtGetDarkMode() then
        Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, 1.0, 1.0, 1.0, 0.08)
      else
        Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, 0.0, 0.0, 0.0, 0.06);
    end
    else if FState = ftbsPressed then
    begin
      if FtGetDarkMode() then
        Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, 1.0, 1.0, 1.0, 0.14)
      else
        Canvas.DrawRoundedRect(X, Y, Width, Height, effRadius, 0.0, 0.0, 0.0, 0.12);
    end;

    // 4. Border outline
    bw := 1.0;
    if st.HasBorderWidth then bw := st.BorderWidth
    else if effFlat then bw := 0.0;
    if (bw > 0.0) and (not effFlat or FToggled) then
    begin
      if st.HasBorderColor then
        Canvas.DrawRoundedRectOutline(X, Y, Width, Height, effRadius, bw, st.BorderColor.R, st.BorderColor.G, st.BorderColor.B, st.BorderColor.A)
      else if st.HasBgColor then
        Canvas.DrawRoundedRectOutline(X, Y, Width, Height, effRadius, bw, st.BgColor.R * 0.8, st.BgColor.G * 0.8, st.BgColor.B * 0.8, 1.0);
    end;
  end
  else
  begin
    if (hasIcon or hasCustomIcon) or (effAlign <> fttaCenter) then
      FtGetTheme().DrawButtonEx(Canvas, X, Y, Width, Height, FState, FToggled, '', GetFont(), FCornerRadius, FEnableShadow, effFlat)
    else
      FtGetTheme().DrawButtonEx(Canvas, X, Y, Width, Height, FState, FToggled, Text, GetFont(), FCornerRadius, FEnableShadow, effFlat);
  end;

  shiftY := 0;
  if FState = ftbsPressed then
    shiftY := 1;

  // Resolve text font and color
  txtFont := GetFont();
  if not Assigned(txtFont) then
    txtFont := FtGetSystemFont();

  if st.HasTextColor then
  begin
    txtR := st.TextColor.R;
    txtG := st.TextColor.G;
    txtB := st.TextColor.B;
  end
  else if FToggled then
  begin
    txtR := 1.0; txtG := 1.0; txtB := 1.0;
  end
  else if FtGetDarkMode() then
  begin
    case FState of
      ftbsNormal:  begin txtR := 0.85; txtG := 0.87; txtB := 0.90; end;
      ftbsHovered: begin txtR := 1.00; txtG := 1.00; txtB := 1.00; end;
      ftbsPressed: begin txtR := 0.85; txtG := 0.86; txtB := 0.88; end;
    end;
  end
  else
  begin
    case FState of
      ftbsNormal:  begin txtR := 0.20; txtG := 0.25; txtB := 0.33; end;
      ftbsHovered: begin txtR := 0.11; txtG := 0.30; txtB := 0.85; end;
      ftbsPressed: begin txtR := 0.06; txtG := 0.09; txtB := 0.16; end;
    end;
  end;

  if not FEnabled then
  begin
    txtR := (txtR + 0.5) * 0.5;
    txtG := (txtG + 0.5) * 0.5;
    txtB := (txtB + 0.5) * 0.5;
  end;

  // Draw content (Icon and/or Text)
  Canvas.PushClipRect(Round(X + 2.0), Round(Y + 1.0), Round(Width - 4.0), Round(Height - 2.0));
  try
    if hasIcon or hasCustomIcon then
    begin
      // Measure icon dimensions
      iw := FIconWidth;
      ih := FIconHeight;
      if iw <= 0.0 then
      begin
        if hasIcon then iw := FIcon.Width else iw := 16.0;
      end;
      if ih <= 0.0 then
      begin
        if hasIcon then ih := FIcon.Height else ih := 16.0;
      end;
      // Scale down icon if it overflows button height
      if (Height > 10) and (ih > Height - 6.0) then
      begin
        iw := iw * ((Height - 6.0) / ih);
        ih := Height - 6.0;
      end;

      // Measure text
      tw := 0.0;
      th := 14.0;
      if hasText and Assigned(txtFont) then
      begin
        tw := txtFont.GetTextWidth(Text);
        th := txtFont.Height;
      end;

      gap := FIconGap;
      if gap < 0.0 then gap := 6.0;
      if not hasText then gap := 0.0;

      iconAlpha := 1.0;
      if not FEnabled then iconAlpha := 0.45;

      case FIconPosition of
        ftbipLeft:
        begin
          totalW := iw + gap + tw;
          case effAlign of
            fttaLeft:
            begin
              contentX := X + padX;
            end;
            fttaRight:
            begin
              contentX := X + Width - padX - totalW;
              if contentX < X + 4.0 then contentX := X + 4.0;
            end;
            else
            begin
              contentX := Round(X + (Width - totalW) / 2.0);
              if contentX < X + 4.0 then contentX := X + 4.0;
            end;
          end;

          iconX := Round(contentX);
          iconY := Round(Y + (Height - ih) / 2.0 + shiftY);
          textX := Round(contentX + iw + gap);
          textY := Round(Y + shiftY);

          if hasCustomIcon then
            FOnPaintIcon(Pointer(Self), Pointer(Canvas), iconX, iconY, iw, ih, Ord(FState), FOnPaintIconUserData)
          else if hasIcon then
            Canvas.DrawImageScaled(iconX, iconY, iw, ih, FIcon, iconAlpha);

          if hasText then
          begin
            availW := Width - (textX - X) - padX;
            if (availW > 0.0) and (tw > availW) then
              fitCaption := FtFitTextWithEllipsis(Text, txtFont, availW)
            else
              fitCaption := Text;
            Canvas.DrawTextLeft(textX, textY, availW, Height, fitCaption, txtFont, txtR, txtG, txtB);
          end;
        end;

        ftbipRight:
        begin
          totalW := iw + gap + tw;
          case effAlign of
            fttaLeft:
            begin
              contentX := X + padX;
            end;
            fttaRight:
            begin
              contentX := X + Width - padX - totalW;
              if contentX < X + 4.0 then contentX := X + 4.0;
            end;
            else
            begin
              contentX := Round(X + (Width - totalW) / 2.0);
              if contentX < X + 4.0 then contentX := X + 4.0;
            end;
          end;

          textX := Round(contentX);
          textY := Round(Y + shiftY);
          iconX := Round(contentX + tw + gap);
          if iconX > X + Width - padX - iw then
            iconX := Round(X + Width - padX - iw);
          iconY := Round(Y + (Height - ih) / 2.0 + shiftY);

          if hasText then
          begin
            availW := Math.Max(0.0, iconX - gap - textX);
            if (availW > 0.0) and (tw > availW) then
              fitCaption := FtFitTextWithEllipsis(Text, txtFont, availW)
            else
              fitCaption := Text;
            Canvas.DrawTextLeft(textX, textY, availW, Height, fitCaption, txtFont, txtR, txtG, txtB);
          end;

          if hasCustomIcon then
            FOnPaintIcon(Pointer(Self), Pointer(Canvas), iconX, iconY, iw, ih, Ord(FState), FOnPaintIconUserData)
          else if hasIcon then
            Canvas.DrawImageScaled(iconX, iconY, iw, ih, FIcon, iconAlpha);
        end;

        ftbipTop:
        begin
          totalH := ih + gap + th;
          contentY := Round(Y + (Height - totalH) / 2.0 + shiftY);
          if contentY < Y + 2.0 then contentY := Y + 2.0;
          textY := Round(contentY + ih + gap);

          case effAlign of
            fttaLeft:
              iconX := Round(X + padX);
            fttaRight:
              iconX := Round(X + Width - padX - iw);
            else
              iconX := Round(X + (Width - iw) / 2.0);
          end;
          iconY := contentY;

          if hasCustomIcon then
            FOnPaintIcon(Pointer(Self), Pointer(Canvas), iconX, iconY, iw, ih, Ord(FState), FOnPaintIconUserData)
          else if hasIcon then
            Canvas.DrawImageScaled(iconX, iconY, iw, ih, FIcon, iconAlpha);

          if hasText then
          begin
            availW := Math.Max(0.0, Width - padX * 2.0);
            if (availW > 0.0) and (tw > availW) then
              fitCaption := FtFitTextWithEllipsis(Text, txtFont, availW)
            else
              fitCaption := Text;

            case effAlign of
              fttaLeft:
                Canvas.DrawTextLeft(X + padX, textY, availW, th, fitCaption, txtFont, txtR, txtG, txtB);
              fttaRight:
              begin
                curW := txtFont.GetTextWidth(fitCaption);
                Canvas.DrawTextLeft(X + Width - padX - curW, textY, availW, th, fitCaption, txtFont, txtR, txtG, txtB);
              end;
              else
                Canvas.DrawTextCentered(Round(X), Round(textY), Round(Width), Round(th), fitCaption, txtFont, txtR, txtG, txtB);
            end;
          end;
        end;

        ftbipOnly:
        begin
          case effAlign of
            fttaLeft:
              iconX := Round(X + padX);
            fttaRight:
              iconX := Round(X + Width - padX - iw);
            else
              iconX := Round(X + (Width - iw) / 2.0);
          end;
          iconY := Round(Y + (Height - ih) / 2.0 + shiftY);

          if hasCustomIcon then
            FOnPaintIcon(Pointer(Self), Pointer(Canvas), iconX, iconY, iw, ih, Ord(FState), FOnPaintIconUserData)
          else if hasIcon then
            Canvas.DrawImageScaled(iconX, iconY, iw, ih, FIcon, iconAlpha);
        end;
      end;
    end
    else if Text <> '' then
    begin
      // Text-only button
      if (st.HasBgColor or st.HasBorderColor or st.HasBorderRadius or st.HasTextColor) or (effAlign <> fttaCenter) then
      begin
        tw := txtFont.GetTextWidth(Text);
        availW := Math.Max(0.0, Width - padX * 2.0);
        if (availW > 0.0) and (tw > availW) then
          fitCaption := FtFitTextWithEllipsis(Text, txtFont, availW)
        else
          fitCaption := Text;

        case effAlign of
          fttaLeft:
            Canvas.DrawTextLeft(X + padX, Y + shiftY, availW, Height, fitCaption, txtFont, txtR, txtG, txtB);
          fttaRight:
          begin
            curW := txtFont.GetTextWidth(fitCaption);
            Canvas.DrawTextLeft(X + Width - padX - curW, Y + shiftY, availW, Height, fitCaption, txtFont, txtR, txtG, txtB);
          end;
          else
            Canvas.DrawTextCentered(Round(X), Round(Y + shiftY), Round(Width), Round(Height), fitCaption, txtFont, txtR, txtG, txtB);
        end;
      end;
    end;
  finally
    Canvas.PopClipRect();
  end;

  // Custom post-draw overlay callback
  if Assigned(FOnPaint) then
    FOnPaint(Pointer(Self), Pointer(Canvas), X, Y + shiftY, Width, Height, Ord(FState), FOnPaintUserData);

  if FFocused then
  begin
    if st.HasBorderRadius then
      effRadius := st.BorderRadius
    else if FCornerRadius >= 0.0 then
      effRadius := FCornerRadius
    else
      effRadius := FtGetTheme().CornerRadius;
    FtGetTheme().DrawFocusRing(Canvas, X, Y, Width, Height, effRadius);
  end;

  inherited Draw(Canvas);
end;

procedure TFtButton.KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string);
begin
  if not FEnabled then Exit;
  inherited KeyDown(AKeySym, AState, AChar);
  if (AKeySym = $20) then // Space
  begin
    if FState <> ftbsPressed then
    begin
      FState := ftbsPressed;
      InvalidateStyle();
      Invalidate();
    end;
  end
  else if (AKeySym = $FF0D) or (AKeySym = $FF8D) then // Return / Enter
  begin
    Click();
  end;
end;

procedure TFtButton.KeyUp(AKeySym: Cardinal; AState: Cardinal);
begin
  if not FEnabled then Exit;
  inherited KeyUp(AKeySym, AState);
  if (AKeySym = $20) then // Space
  begin
    if FState = ftbsPressed then
    begin
      FState := ftbsNormal;
      InvalidateStyle();
      Invalidate();
      Click();
    end;
  end;
end;

procedure TFtButton.LostFocus();
begin
  if FState = ftbsPressed then
  begin
    FState := ftbsNormal;
    InvalidateStyle();
    Invalidate();
  end;
  inherited LostFocus();
end;

{ TFtToggleButton }

constructor TFtToggleButton.Create(AParent: TFtWidget);
begin
  inherited Create(AParent);
  FCanToggle := True;
end;

{ TFtWindowButton }

constructor TFtWindowButton.Create(AParent: TFtWidget);
begin
  inherited Create(AParent);
  FKind := ftwbClose;
  FStyle := ftwsCircle;
  FState := ftbsNormal;
  FIsMouseDown := False;
  FGlyphArm := 0.0;
  FHoverProgress := 0.0;
  FTransitionStartMs := 0;
  FTransitionDurationMs := 180;
  FEffectiveDurationMs := 180;
  FTransitionStartVal := 0.0;
  FTransitionTargetVal := 0.0;
  FTransitionActive := False;
  FOnClick := nil;
  FOnHover := nil;
  FOnPress := nil;
  FUserData := nil;
  Width := 16;
  Height := 16;
end;

constructor TFtWindowButton.CreateKind(AParent: TFtWidget; AKind: TFtWindowButtonKind; AStyle: TFtWindowButtonStyle);
begin
  Create(AParent);
  FKind := AKind;
  FStyle := AStyle;
end;

destructor TFtWindowButton.Destroy();
begin
  if FTransitionActive then
  begin
    FTransitionActive := False;
    FtGetAnimator().UnregisterContinuous(Self);
  end;
  inherited Destroy();
end;

procedure TFtWindowButton.SetKind(AValue: TFtWindowButtonKind);
begin
  if FKind <> AValue then
  begin
    FKind := AValue;
    Invalidate();
  end;
end;

procedure TFtWindowButton.SetStyle(AValue: TFtWindowButtonStyle);
begin
  if FStyle <> AValue then
  begin
    FStyle := AValue;
    Invalidate();
  end;
end;

procedure TFtWindowButton.SetGlyphArm(AValue: Double);
begin
  if FGlyphArm <> AValue then
  begin
    FGlyphArm := AValue;
    Invalidate();
  end;
end;

procedure TFtWindowButton.SetTransitionDuration(AValue: Integer);
begin
  if AValue < 0 then AValue := 0;
  FTransitionDurationMs := AValue;
end;

procedure TFtWindowButton.SetEnabled(AValue: Boolean);
begin
  inherited SetEnabled(AValue);
  if not AValue then
  begin
    if FTransitionActive then
    begin
      FTransitionActive := False;
      FtGetAnimator().UnregisterContinuous(Self);
    end;
    FHoverProgress := 0.0;
    FState := ftbsNormal;
    Invalidate();
  end;
end;

procedure TFtWindowButton.StartHoverTransition(ATarget: Double);
var
  dur: Integer;
  st: TFtWidgetStyle;
begin
  dur := FTransitionDurationMs;
  st := GetResolvedStyle();
  if st.HasTransition and (st.TransitionDurationMs > 0) then
    dur := st.TransitionDurationMs;

  if (dur <= 0) or (Abs(FHoverProgress - ATarget) < 1e-4) then
  begin
    FHoverProgress := ATarget;
    if FTransitionActive then
    begin
      FTransitionActive := False;
      FtGetAnimator().UnregisterContinuous(Self);
    end;
    Invalidate();
    Exit;
  end;

  FTransitionStartVal := FHoverProgress;
  FTransitionTargetVal := ATarget;
  FTransitionStartMs := GetTickCount64();
  FEffectiveDurationMs := dur;
  if not FTransitionActive then
  begin
    FTransitionActive := True;
    FtGetAnimator().RegisterContinuous(Self);
  end;
  Invalidate();
end;

function TFtWindowButton.GetElementType(): string;
begin
  Result := 'windowbutton';
end;

function TFtWindowButton.GetStatePseudoClass(): string;
begin
  if not FEnabled then
    Result := ':disabled'
  else if FState = ftbsPressed then
    Result := ':active'
  else if FState = ftbsHovered then
    Result := ':hover'
  else
    Result := '';
end;

function TFtWindowButton.GetEffectiveHint(): string;
begin
  if not FShowHint or not Visible then Exit('');
  if FHint <> '' then Exit(FHint);
  case FKind of
    ftwbClose: Result := 'Close';
    ftwbMinimize: Result := 'Minimize';
    ftwbMaximize: Result := 'Maximize';
    ftwbRestore: Result := 'Restore';
    ftwbShade: Result := 'Shade';
    ftwbPin: Result := 'Pin';
    ftwbMenu: Result := 'Menu';
    ftwbAdd: Result := 'Add';
  else
    Result := '';
  end;
end;

procedure TFtWindowButton.Click();
begin
  inherited Click();
  if Assigned(FOnClick) then
    FOnClick(Pointer(Self), FUserData);
end;

procedure TFtWindowButton.MouseEnter();
begin
  inherited MouseEnter();
  if not FEnabled then Exit;
  if FIsMouseDown then
    FState := ftbsPressed
  else
    FState := ftbsHovered;
  InvalidateStyle();
  StartHoverTransition(1.0);
  if Assigned(FOnHover) then
    FOnHover(Pointer(Self), 1, FUserData);
end;

procedure TFtWindowButton.MouseLeave();
begin
  inherited MouseLeave();
  if not FEnabled then Exit;
  FState := ftbsNormal;
  InvalidateStyle();
  StartHoverTransition(0.0);
  if Assigned(FOnHover) then
    FOnHover(Pointer(Self), 0, FUserData);
end;

procedure TFtWindowButton.MouseDown(AX, AY: Integer; AButton: Integer);
begin
  inherited MouseDown(AX, AY, AButton);
  if not FEnabled then Exit;
  if AButton = 1 then
  begin
    FIsMouseDown := True;
    FState := ftbsPressed;
    InvalidateStyle();
    Invalidate();
    if Assigned(FOnPress) then
      FOnPress(Pointer(Self), 1, FUserData);
  end;
end;

procedure TFtWindowButton.MouseUp(AX, AY: Integer; AButton: Integer);
begin
  inherited MouseUp(AX, AY, AButton);
  if not FEnabled then Exit;
  if AButton = 1 then
  begin
    if FIsMouseDown then
    begin
      FIsMouseDown := False;
      if (AX >= X) and (AX < X + Width) and (AY >= Y) and (AY < Y + Height) then
      begin
        FState := ftbsHovered;
        InvalidateStyle();
        Invalidate();
        Click();
      end
      else
      begin
        FState := ftbsNormal;
        InvalidateStyle();
        StartHoverTransition(0.0);
      end;
      if Assigned(FOnPress) then
        FOnPress(Pointer(Self), 0, FUserData);
    end;
  end;
end;

procedure TFtWindowButton.Draw(Canvas: TFtCanvas);
var
  theme: TFtTheme;
  nowMs: QWord;
  elapsed, t, easedT: Double;
begin
  if not Visible then Exit;

  if FTransitionActive then
  begin
    nowMs := GetTickCount64();
    if nowMs <= FTransitionStartMs then
      elapsed := 0.0
    else
      elapsed := Double(nowMs - FTransitionStartMs);

    if (FEffectiveDurationMs <= 0) or (elapsed >= FEffectiveDurationMs) then
    begin
      FHoverProgress := FTransitionTargetVal;
      FTransitionActive := False;
      FtGetAnimator().UnregisterContinuous(Self);
    end
    else
    begin
      t := elapsed / FEffectiveDurationMs;
      if t < 0.0 then t := 0.0;
      if t > 1.0 then t := 1.0;
      // Smooth cubic ease-out: 1 - (1 - t)^3
      easedT := 1.0 - (1.0 - t) * (1.0 - t) * (1.0 - t);
      FHoverProgress := FTransitionStartVal + (FTransitionTargetVal - FTransitionStartVal) * easedT;
    end;
  end;

  theme := FtGetTheme();
  DrawWindowButton(Canvas, X, Y, Width, Height, FKind, FStyle, FState, theme.DarkMode, FGlyphArm, FHoverProgress);
end;

class procedure TFtWindowButton.DrawWindowButton(
  Canvas: TFtCanvas;
  BX, BY, BW, BH: Double;
  AKind: TFtWindowButtonKind;
  AStyle: TFtWindowButtonStyle;
  AState: TFtButtonState;
  DarkMode: Boolean;
  AGlyphArm: Double;
  AHoverProgress: Double
);
var
  cenX, cenY, btnRad, arm, leg, rad: Double;
  isPressed: Boolean;
  prog: Double;
  normBgR, normBgG, normBgB: Double;
  normBdR, normBdG, normBdB: Double;
  normGR, normGG, normGB: Double;
  hovBgR, hovBgG, hovBgB: Double;
  hovHaloR, hovHaloG, hovHaloB: Double;
  hovGR, hovGG, hovGB: Double;
  pressBgR, pressBgG, pressBgB: Double;
  curBgR, curBgG, curBgB: Double;
  gR, gG, gB, gA: Double;
  outlineA, cShift: Double;
begin
  cenX := BX + BW * 0.5;
  cenY := BY + BH * 0.5;
  btnRad := (BW * 0.5) - 1.0;
  if (BH * 0.5 - 1.0) < btnRad then
    btnRad := (BH * 0.5) - 1.0;
  if btnRad < 4.0 then btnRad := 4.0;

  arm := AGlyphArm;
  if arm <= 0.0 then
    arm := btnRad * 0.42;

  isPressed := (AState = ftbsPressed);

  if AHoverProgress >= 0.0 then
  begin
    prog := AHoverProgress;
    if prog < 0.0 then prog := 0.0;
    if prog > 1.0 then prog := 1.0;
  end
  else
  begin
    if (AState = ftbsHovered) or isPressed then
      prog := 1.0
    else
      prog := 0.0;
  end;

  if isPressed then
    cenY := cenY + 0.5;

  if DarkMode then
  begin
    normBgR := 0.22; normBgG := 0.24; normBgB := 0.26;
    normBdR := 0.32; normBdG := 0.35; normBdB := 0.38;
    normGR  := 0.85; normGG := 0.87; normGB := 0.90;
  end
  else
  begin
    normBgR := 0.96; normBgG := 0.97; normBgB := 0.98;
    normBdR := 0.80; normBdG := 0.82; normBdB := 0.85;
    normGR  := 0.32; normGG := 0.38; normGB := 0.46;
  end;

  case AKind of
    ftwbClose:
    begin
      hovBgR := 0.98; hovBgG := 0.06; hovBgB := 0.11; // #FA0F1B
      hovHaloR := 0.98; hovHaloG := 0.06; hovHaloB := 0.11;
      hovGR := 1.0; hovGG := 1.0; hovGB := 1.0;
      pressBgR := 0.70; pressBgG := 0.02; pressBgB := 0.05; // #B2060C
    end;

    ftwbMinimize:
    begin
      hovBgR := 0.96; hovBgG := 0.62; hovBgB := 0.04; // #F59E0B
      hovHaloR := 0.96; hovHaloG := 0.62; hovHaloB := 0.04;
      hovGR := 0.28; hovGG := 0.16; hovGB := 0.02;
      pressBgR := 0.78; pressBgG := 0.48; pressBgB := 0.02; // #C67600
    end;

    ftwbMaximize, ftwbRestore:
    begin
      hovBgR := 0.06; hovBgG := 0.72; hovBgB := 0.32; // #10B981
      hovHaloR := 0.06; hovHaloG := 0.72; hovHaloB := 0.32;
      hovGR := 1.0; hovGG := 1.0; hovGB := 1.0;
      pressBgR := 0.06; pressBgG := 0.52; pressBgB := 0.24; // #0E823E
    end;

  else
    hovBgR := 0.22; hovBgG := 0.50; hovBgB := 0.92;
    hovHaloR := 0.22; hovHaloG := 0.50; hovHaloB := 0.92;
    hovGR := 1.0; hovGG := 1.0; hovGB := 1.0;
    pressBgR := 0.18; pressBgG := 0.42; pressBgB := 0.75;
  end;

  if isPressed then
  begin
    curBgR := pressBgR; curBgG := pressBgG; curBgB := pressBgB;
    gR := hovGR; gG := hovGG; gB := hovGB; gA := 1.0;
  end
  else
  begin
    curBgR := normBgR + (hovBgR - normBgR) * prog;
    curBgG := normBgG + (hovBgG - normBgG) * prog;
    curBgB := normBgB + (hovBgB - normBgB) * prog;

    gR := normGR + (hovGR - normGR) * prog;
    gG := normGG + (hovGG - normGG) * prog;
    gB := normGB + (hovGB - normGB) * prog;
    gA := 1.0;
  end;

  case AStyle of
    ftwsCircle:
    begin
      if isPressed then
      begin
        Canvas.DrawCircle(cenX, cenY, btnRad - 0.5, curBgR, curBgG, curBgB, 1.0);
      end
      else
      begin
        if prog > 0.005 then
        begin
          Canvas.DrawCircle(cenX, cenY, btnRad + 2.5 * prog, hovHaloR, hovHaloG, hovHaloB, 0.20 * prog);
          Canvas.DrawCircle(cenX, cenY, btnRad + 1.2 * prog, hovHaloR, hovHaloG, hovHaloB, 0.40 * prog);
        end;
        Canvas.DrawCircle(cenX, cenY, btnRad, curBgR, curBgG, curBgB, 1.0);
        outlineA := 1.0 - prog;
        if outlineA > 0.01 then
          Canvas.DrawCircleOutline(cenX, cenY, btnRad, 1.0, normBdR, normBdG, normBdB, outlineA);
      end;
    end;

    ftwsSquircle:
    begin
      rad := 4.0;
      if isPressed then
      begin
        Canvas.DrawRoundedRect(BX + 1.0, BY + 1.0, BW - 2.0, BH - 2.0, rad, curBgR, curBgG, curBgB, 1.0);
      end
      else
      begin
        if prog > 0.005 then
        begin
          Canvas.DrawRoundedRect(BX - 1.5 * prog, BY - 1.5 * prog, BW + 3.0 * prog, BH + 3.0 * prog, rad + 1.0, hovHaloR, hovHaloG, hovHaloB, 0.20 * prog);
        end;
        Canvas.DrawRoundedRect(BX, BY, BW, BH, rad, curBgR, curBgG, curBgB, 1.0);
        outlineA := 1.0 - prog;
        if outlineA > 0.01 then
          Canvas.DrawRoundedRectOutline(BX, BY, BW, BH, rad, 1.0, normBdR, normBdG, normBdB, outlineA);
      end;
    end;

    ftwsSquare:
    begin
      if isPressed then
      begin
        Canvas.DrawRect(Round(BX), Round(BY), Round(BW), Round(BH), curBgR, curBgG, curBgB, 1.0);
      end
      else
      begin
        if prog > 0.005 then
        begin
          if AKind = ftwbClose then
            Canvas.DrawRect(Round(BX), Round(BY), Round(BW), Round(BH), 0.90, 0.10, 0.15, prog)
          else if DarkMode then
            Canvas.DrawRect(Round(BX), Round(BY), Round(BW), Round(BH), 0.30, 0.34, 0.38, prog)
          else
            Canvas.DrawRect(Round(BX), Round(BY), Round(BW), Round(BH), 0.35, 0.38, 0.42, prog);
        end;
      end;
    end;
  end;

  // Render Vector Glyphs
  case AKind of
    ftwbClose:
    begin
      Canvas.DrawLine(cenX - arm, cenY - arm, cenX + arm, cenY + arm, 1.4, gR, gG, gB, gA);
      Canvas.DrawLine(cenX + arm, cenY - arm, cenX - arm, cenY + arm, 1.4, gR, gG, gB, gA);
    end;

    ftwbMinimize:
    begin
      Canvas.DrawLine(cenX - arm, cenY, cenX + arm, cenY, 1.4, gR, gG, gB, gA);
    end;

    ftwbMaximize: // Mac-style outward chevrons with subtle expansion on hover
    begin
      cShift := 0.4 * prog;
      leg := arm * 0.8;
      // Top-right chevron (pointing ↗)
      Canvas.DrawLine(cenX + arm - leg + cShift, cenY - arm - cShift, cenX + arm + cShift, cenY - arm - cShift, 1.3, gR, gG, gB, gA);
      Canvas.DrawLine(cenX + arm + cShift, cenY - arm - cShift, cenX + arm + cShift, cenY - arm + leg - cShift, 1.3, gR, gG, gB, gA);
      // Bottom-left chevron (pointing ↙)
      Canvas.DrawLine(cenX - arm + leg - cShift, cenY + arm + cShift, cenX - arm - cShift, cenY + arm + cShift, 1.3, gR, gG, gB, gA);
      Canvas.DrawLine(cenX - arm - cShift, cenY + arm + cShift, cenX - arm - cShift, cenY + arm - leg + cShift, 1.3, gR, gG, gB, gA);
    end;

    ftwbRestore: // Mac-style inward chevrons with subtle inward convergence on hover
    begin
      cShift := 0.28 * prog;
      leg := arm * 0.68;
      // Top-right chevron (pointing inward ↙ toward center)
      // Inner vertex at (cenX + arm * 0.34 - cShift, cenY - arm * 0.34 + cShift)
      Canvas.DrawLine(
        cenX + arm * 0.34 - cShift, cenY - arm * 0.34 + cShift - leg,
        cenX + arm * 0.34 - cShift, cenY - arm * 0.34 + cShift,
        1.3, gR, gG, gB, gA);
      Canvas.DrawLine(
        cenX + arm * 0.34 - cShift + leg, cenY - arm * 0.34 + cShift,
        cenX + arm * 0.34 - cShift, cenY - arm * 0.34 + cShift,
        1.3, gR, gG, gB, gA);

      // Bottom-left chevron (pointing inward ↗ toward center)
      // Inner vertex at (cenX - arm * 0.34 + cShift, cenY + arm * 0.34 - cShift)
      Canvas.DrawLine(
        cenX - arm * 0.34 + cShift, cenY + arm * 0.34 - cShift + leg,
        cenX - arm * 0.34 + cShift, cenY + arm * 0.34 - cShift,
        1.3, gR, gG, gB, gA);
      Canvas.DrawLine(
        cenX - arm * 0.34 + cShift - leg, cenY + arm * 0.34 - cShift,
        cenX - arm * 0.34 + cShift, cenY + arm * 0.34 - cShift,
        1.3, gR, gG, gB, gA);
    end;

    ftwbShade:
    begin
      Canvas.DrawLine(cenX - arm, cenY + arm * 0.4, cenX, cenY - arm * 0.4, 1.3, gR, gG, gB, gA);
      Canvas.DrawLine(cenX, cenY - arm * 0.4, cenX + arm, cenY + arm * 0.4, 1.3, gR, gG, gB, gA);
    end;

    ftwbPin:
    begin
      Canvas.DrawCircle(cenX, cenY, arm * 0.45, gR, gG, gB, gA);
    end;

    ftwbMenu:
    begin
      Canvas.DrawLine(cenX - arm, cenY - arm * 0.6, cenX + arm, cenY - arm * 0.6, 1.2, gR, gG, gB, gA);
      Canvas.DrawLine(cenX - arm, cenY, cenX + arm, cenY, 1.2, gR, gG, gB, gA);
      Canvas.DrawLine(cenX - arm, cenY + arm * 0.6, cenX + arm, cenY + arm * 0.6, 1.2, gR, gG, gB, gA);
    end;

    ftwbAdd:
    begin
      Canvas.DrawLine(cenX - arm, cenY, cenX + arm, cenY, 1.3, gR, gG, gB, gA);
      Canvas.DrawLine(cenX, cenY - arm, cenX, cenY + arm, 1.3, gR, gG, gB, gA);
    end;
  end;
end;

end.
