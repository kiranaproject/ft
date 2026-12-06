unit Ft.Widget.Containers;

{$mode objfpc}{$H+}

interface

uses
  ctypes, SysUtils, Classes, Math, Floria.Canvas.CPU, Ft.Canvas, Floria.Font, Ft.Widget, Ft.Theme, Ft.Widget.ScrollBars, Ft.Css;

type
  TFtContainer = class(TFtWidget)
  protected
    FScrollBarMode: TFtScrollBarMode;
    FVScrollBar: TFtScrollBar;
    FHScrollBar: TFtScrollBar;
    FScrollX: Double;
    FScrollY: Double;
    FLastIntScrollX: Integer;
    FLastIntScrollY: Integer;
    FContentWidth: Double;
    FContentHeight: Double;
    FCornerRadius: Double;
    FPaddingX: Double;
    FPaddingY: Double;
    FDrawFrame: Boolean;
    FDrawFocusRing: Boolean;
    FAutoContentSize: Boolean;
    FBackdropBlur: Double;
    FOnScroll: TFtScrollCallback;
    FOnScrollEvent: TFtScrollEvent;
    FUserData: Pointer;
    FBackdropCache: Pointer;
    FCacheW: Integer;
    FCacheH: Integer;
    FCacheValid: Boolean;

    procedure SetScrollBarMode(AValue: TFtScrollBarMode); virtual;
    procedure SetScrollX(AValue: Double); virtual;
    procedure SetScrollY(AValue: Double); virtual;
    procedure SetCornerRadius(AValue: Double); virtual;
    procedure SetBackdropBlur(AValue: Double); virtual;
    procedure SetContentWidth(AValue: Double); virtual;
    procedure SetContentHeight(AValue: Double); virtual;
    procedure SetDrawFrame(AValue: Boolean); virtual;
    procedure SetPaddingX(AValue: Double); virtual;
    procedure SetPaddingY(AValue: Double); virtual;

    procedure HandleVScroll(Sender: TObject; Value: Double); virtual;
    procedure HandleHScroll(Sender: TObject; Value: Double); virtual;
    procedure DrawBackground(Canvas: TFtCanvas); virtual;
    procedure DrawContent(Canvas: TFtCanvas); virtual;
    procedure DrawChildren(Canvas: TFtCanvas); virtual;
    procedure ShiftChildren(DeltaX, DeltaY: Integer); virtual;
    procedure RecalculateContentSize(); virtual;
    procedure CaptureBackdropCache(Canvas: TFtCanvas); virtual;
    procedure RestoreBackdropCache(Canvas: TFtCanvas); virtual;
  public
    constructor Create(AParent: TFtWidget); override;
    destructor Destroy(); override;
    function GetElementType(): string; override;
    function GetStatePseudoClass(): string; override;
    function IsFocusedForDrawing(): Boolean; virtual;
    function HasBackdropBlur(): Boolean; override;
    function IsBackdropCacheValid(): Boolean; override;
    procedure InvalidateBackdropCache(); override;
    procedure Invalidate(); override;
    procedure InvalidateStyle(); override;

    procedure Draw(Canvas: TFtCanvas); override;
    procedure SetBounds(AX, AY, AW, AH: Integer); override;
    procedure UpdateLayout(); override;
    function HitTest(AX, AY: Integer): TFtWidget; override;
    procedure MouseDown(AX, AY: Integer; AButton: Integer); override;
    procedure InvalidateRect(AX, AY, AW, AH: Integer); override;

    function GetEffectiveCornerRadius(): Double; virtual;
    function GetInnerRadius(): Double; virtual;
    procedure GetRenderArea(out AX, AY, AW, AH, ARadius: Double); virtual;
    function GetChildRenderArea(out AX, AY, AW, AH, ARadius: Double): Boolean; override;

    procedure GetClientRect(out AX, AY, AW, AH: Double); virtual;
    function GetScrollViewportWidth(): Double; virtual;
    function GetScrollViewportHeight(): Double; virtual;
    procedure SetContentSize(AWidth, AHeight: Double);
    procedure SetScrollPos(AX, AY: Double);
    procedure SetPadding(APaddingX, APaddingY: Double);
    procedure AddChildRelative(AWidget: TFtWidget; ARelX, ARelY: Integer);
    procedure UpdateScrollBars(); virtual;

    property ScrollBarMode: TFtScrollBarMode read FScrollBarMode write SetScrollBarMode;
    property VScrollBar: TFtScrollBar read FVScrollBar;
    property HScrollBar: TFtScrollBar read FHScrollBar;
    property ScrollX: Double read FScrollX write SetScrollX;
    property ScrollY: Double read FScrollY write SetScrollY;
    property LastIntScrollX: Integer read FLastIntScrollX;
    property LastIntScrollY: Integer read FLastIntScrollY;
    property ContentWidth: Double read FContentWidth write SetContentWidth;
    property ContentHeight: Double read FContentHeight write SetContentHeight;
    property CornerRadius: Double read GetEffectiveCornerRadius write SetCornerRadius;
    property BackdropBlur: Double read FBackdropBlur write SetBackdropBlur;
    property PaddingX: Double read FPaddingX write SetPaddingX;
    property PaddingY: Double read FPaddingY write SetPaddingY;
    property DrawFrame: Boolean read FDrawFrame write SetDrawFrame;
    property DrawFocusRing: Boolean read FDrawFocusRing write FDrawFocusRing;
    property AutoContentSize: Boolean read FAutoContentSize write FAutoContentSize;
    property OnScroll: TFtScrollCallback read FOnScroll write FOnScroll;
    property OnScrollEvent: TFtScrollEvent read FOnScrollEvent write FOnScrollEvent;
    property UserData: Pointer read FUserData write FUserData;
  end;

  { TFtPanel — Themed / styled surface container with frame plate, padding, and borders }
  TFtPanel = class(TFtContainer)
  protected
    function GetElementType(): string; override;
  public
    constructor Create(AParent: TFtWidget); override;
  end;

implementation

uses
  Ft.Window;

{ TFtContainer }

constructor TFtContainer.Create(AParent: TFtWidget);
begin
  inherited Create(AParent);
  FFocusable := False;
  FScrollBarMode := ftsbmAutoBoth;
  FScrollX := 0.0;
  FScrollY := 0.0;
  FLastIntScrollX := 0;
  FLastIntScrollY := 0;
  FContentWidth := 0.0;
  FContentHeight := 0.0;
  FCornerRadius := -1.0;
  FBackdropBlur := -1.0;
  FPaddingX := 0.0;
  FPaddingY := 0.0;
  FDrawFrame := False;
  FDrawFocusRing := False;
  FAutoContentSize := True;
  FOnScroll := nil;
  FOnScrollEvent := nil;
  FUserData := nil;
  FBackdropCache := nil;
  FCacheW := 0;
  FCacheH := 0;
  FCacheValid := False;

  Width := 200;
  Height := 150;

  FVScrollBar := TFtScrollBar.Create(Self, ftoVertical);
  FVScrollBar.OnScrollEvent := @HandleVScroll;
  FHScrollBar := TFtScrollBar.Create(Self, ftoHorizontal);
  FHScrollBar.OnScrollEvent := @HandleHScroll;
end;

destructor TFtContainer.Destroy();
begin
  if Assigned(FBackdropCache) then
  begin
    FreeMem(FBackdropCache);
    FBackdropCache := nil;
  end;
  FVScrollBar := nil;
  FHScrollBar := nil;
  inherited Destroy();
end;

function TFtContainer.GetElementType(): string;
begin
  Result := 'container';
end;

{ TFtPanel }

constructor TFtPanel.Create(AParent: TFtWidget);
begin
  inherited Create(AParent);
  FDrawFrame := True;
  FDrawFocusRing := True;
  FPaddingX := 8.0;
  FPaddingY := 6.0;
  FCornerRadius := -1.0;
end;

function TFtPanel.GetElementType(): string;
begin
  Result := 'panel';
end;

function TFtContainer.IsFocusedForDrawing(): Boolean;
begin
  Result := FFocused;
end;

function TFtContainer.GetStatePseudoClass(): string;
begin
  if not FEnabled then
    Result := ':disabled'
  else if IsFocusedForDrawing() then
    Result := ':focus'
  else
    Result := '';
end;

function TFtContainer.HasBackdropBlur(): Boolean;
var
  st: TFtWidgetStyle;
begin
  if FBackdropBlur >= 0.0 then
    Result := (FBackdropBlur > 0.5)
  else
  begin
    st := GetResolvedStyle();
    Result := st.HasBackdropBlur and (st.BackdropBlur > 0.5);
  end;
end;

function TFtContainer.IsBackdropCacheValid(): Boolean;
begin
  Result := FCacheValid and Assigned(FBackdropCache);
end;

procedure TFtContainer.InvalidateBackdropCache();
begin
  FCacheValid := False;
end;

procedure TFtContainer.Invalidate();
begin
  InvalidateBackdropCache();
  inherited Invalidate();
end;

procedure TFtContainer.InvalidateStyle();
begin
  InvalidateBackdropCache();
  inherited InvalidateStyle();
end;

procedure TFtContainer.CaptureBackdropCache(Canvas: TFtCanvas);
var
  bufWidth, bufHeight: Integer;
  srcPixels, dstPixels: PByte;
  cw, ch, rx, ry, row: Integer;
  validX1, validX2, copyW, copyBytes: Integer;
begin
  if not Assigned(Canvas) or not (Canvas is TFtCanvasCPU) or not Assigned(TFtCanvasCPU(Canvas).Buffer) then Exit;
  cw := Width;
  ch := Height;
  rx := X;
  ry := Y;
  bufWidth := Canvas.Width;
  bufHeight := Canvas.Height;

  if (cw <= 0) or (ch <= 0) then Exit;

  if (FCacheW <> cw) or (FCacheH <> ch) or (FBackdropCache = nil) then
  begin
    if Assigned(FBackdropCache) then
      FreeMem(FBackdropCache);
    FCacheW := cw;
    FCacheH := ch;
    GetMem(FBackdropCache, FCacheW * FCacheH * 4);
  end;

  srcPixels := PByte(TFtCanvasCPU(Canvas).Buffer);
  dstPixels := PByte(FBackdropCache);

  validX1 := Max(0, rx);
  validX2 := Min(bufWidth, rx + FCacheW);
  copyW := validX2 - validX1;
  if copyW <= 0 then Exit;
  copyBytes := copyW * 4;

  for row := 0 to FCacheH - 1 do
  begin
    if (ry + row >= 0) and (ry + row < bufHeight) then
    begin
      Move(srcPixels[((ry + row) * bufWidth + validX1) * 4],
           dstPixels[(row * FCacheW + (validX1 - rx)) * 4],
           copyBytes);
    end;
  end;
  FCacheValid := True;
end;

procedure TFtContainer.RestoreBackdropCache(Canvas: TFtCanvas);
var
  bufWidth, bufHeight: Integer;
  srcPixels, dstPixels: PByte;
  cx, cy, cw, ch: Integer;
  rx, ry: Integer;
  startX, startY, copyW, copyH: Integer;
  row: Integer;
  copyBytes: Integer;
begin
  if not Assigned(Canvas) or not (Canvas is TFtCanvasCPU) or not Assigned(TFtCanvasCPU(Canvas).Buffer) or (FBackdropCache = nil) or not FCacheValid then Exit;

  bufWidth := Canvas.Width;
  bufHeight := Canvas.Height;
  rx := X;
  ry := Y;

  if Canvas.GetClipRect(cx, cy, cw, ch) then
  begin
    startX := Max(rx, Max(0, cx));
    startY := Max(ry, Max(0, cy));
    copyW := Min(rx + FCacheW, Min(bufWidth, cx + cw)) - startX;
    copyH := Min(ry + FCacheH, Min(bufHeight, cy + ch)) - startY;
  end
  else
  begin
    startX := Max(0, rx);
    startY := Max(0, ry);
    copyW := Min(bufWidth, rx + FCacheW) - startX;
    copyH := Min(bufHeight, ry + FCacheH) - startY;
  end;

  if (copyW <= 0) or (copyH <= 0) then Exit;
  copyBytes := copyW * 4;

  srcPixels := PByte(FBackdropCache);
  dstPixels := PByte(TFtCanvasCPU(Canvas).Buffer);

  for row := 0 to copyH - 1 do
  begin
    if (startY + row >= 0) and (startY + row < bufHeight) and
       (startY + row - ry >= 0) and (startY + row - ry < FCacheH) then
    begin
      Move(srcPixels[((startY + row - ry) * FCacheW + (startX - rx)) * 4],
           dstPixels[((startY + row) * bufWidth + startX) * 4],
           copyBytes);
    end;
  end;
end;

procedure TFtContainer.SetScrollBarMode(AValue: TFtScrollBarMode);
begin
  if FScrollBarMode <> AValue then
  begin
    FScrollBarMode := AValue;
    UpdateScrollBars();
    Invalidate();
  end;
end;

procedure TFtContainer.SetScrollPos(AX, AY: Double);
begin
  SetScrollX(AX);
  SetScrollY(AY);
end;

function TFtContainer.GetScrollViewportWidth(): Double;
begin
  Result := Math.Max(0.0, Width - (FPaddingX * 2.0));
  if Assigned(FVScrollBar) and FVScrollBar.Visible then
    Result := Math.Max(0.0, Result - FVScrollBar.Width - 2.0);
end;

function TFtContainer.GetScrollViewportHeight(): Double;
begin
  Result := Math.Max(0.0, Height - (FPaddingY * 2.0));
  if Assigned(FHScrollBar) and FHScrollBar.Visible then
    Result := Math.Max(0.0, Result - FHScrollBar.Height - 2.0);
end;

procedure TFtContainer.SetScrollX(AValue: Double);
var
  clamped: Double;
  newInt, delta: Integer;
  viewW, maxScroll: Double;
begin
  clamped := AValue;
  if clamped < 0.0 then clamped := 0.0;
  viewW := GetScrollViewportWidth();
  if (FContentWidth > 0.0) and (FContentWidth > viewW) then
    maxScroll := FContentWidth - viewW
  else if FContentWidth > 0.0 then
    maxScroll := 0.0
  else
    maxScroll := 1000000.0;
  if clamped > maxScroll then clamped := maxScroll;

  if Abs(FScrollX - clamped) > 1e-4 then
  begin
    FScrollX := clamped;
    newInt := Round(FScrollX);
    delta := newInt - FLastIntScrollX;
    FLastIntScrollX := newInt;
    if delta <> 0 then
      ShiftChildren(delta, 0);
    if Assigned(FHScrollBar) and FHScrollBar.Visible then
      FHScrollBar.Value := FScrollX;
    Invalidate();
    if Assigned(FOnScrollEvent) then
      FOnScrollEvent(Self, FScrollX);
    if Assigned(FOnScroll) then
      FOnScroll(Self, FScrollX, FUserData);
  end;
end;

procedure TFtContainer.SetScrollY(AValue: Double);
var
  clamped: Double;
  newInt, delta: Integer;
  viewH, maxScroll: Double;
begin
  clamped := AValue;
  if clamped < 0.0 then clamped := 0.0;
  viewH := GetScrollViewportHeight();
  if (FContentHeight > 0.0) and (FContentHeight > viewH) then
    maxScroll := FContentHeight - viewH
  else if FContentHeight > 0.0 then
    maxScroll := 0.0
  else
    maxScroll := 1000000.0;
  if clamped > maxScroll then clamped := maxScroll;

  if Abs(FScrollY - clamped) > 1e-4 then
  begin
    FScrollY := clamped;
    newInt := Round(FScrollY);
    delta := newInt - FLastIntScrollY;
    FLastIntScrollY := newInt;
    if delta <> 0 then
      ShiftChildren(0, delta);
    if Assigned(FVScrollBar) and FVScrollBar.Visible then
      FVScrollBar.Value := FScrollY;
    Invalidate();
    if Assigned(FOnScrollEvent) then
      FOnScrollEvent(Self, FScrollY);
    if Assigned(FOnScroll) then
      FOnScroll(Self, FScrollY, FUserData);
  end;
end;

procedure TFtContainer.SetCornerRadius(AValue: Double);
begin
  if Abs(FCornerRadius - AValue) > 1e-4 then
  begin
    FCornerRadius := AValue;
    Invalidate();
  end;
end;

procedure TFtContainer.SetBackdropBlur(AValue: Double);
begin
  if AValue < 0.0 then AValue := 0.0;
  if Abs(FBackdropBlur - AValue) > 1e-4 then
  begin
    FBackdropBlur := AValue;
    Invalidate();
  end;
end;

procedure TFtContainer.SetContentWidth(AValue: Double);
begin
  if Abs(FContentWidth - AValue) > 1e-4 then
  begin
    FContentWidth := Math.Max(0.0, AValue);
    UpdateScrollBars();
    Invalidate();
  end;
end;

procedure TFtContainer.SetContentHeight(AValue: Double);
begin
  if Abs(FContentHeight - AValue) > 1e-4 then
  begin
    FContentHeight := Math.Max(0.0, AValue);
    UpdateScrollBars();
    Invalidate();
  end;
end;

procedure TFtContainer.SetContentSize(AWidth, AHeight: Double);
begin
  FAutoContentSize := False;
  FContentWidth := Math.Max(0.0, AWidth);
  FContentHeight := Math.Max(0.0, AHeight);
  UpdateScrollBars();
  Invalidate();
end;

procedure TFtContainer.SetPadding(APaddingX, APaddingY: Double);
begin
  FPaddingX := APaddingX;
  FPaddingY := APaddingY;
  UpdateScrollBars();
  Invalidate();
end;

procedure TFtContainer.SetDrawFrame(AValue: Boolean);
begin
  if FDrawFrame <> AValue then
  begin
    FDrawFrame := AValue;
    Invalidate();
  end;
end;

procedure TFtContainer.SetPaddingX(AValue: Double);
begin
  if Abs(FPaddingX - AValue) > 1e-4 then
  begin
    FPaddingX := AValue;
    UpdateScrollBars();
    Invalidate();
  end;
end;

procedure TFtContainer.SetPaddingY(AValue: Double);
begin
  if Abs(FPaddingY - AValue) > 1e-4 then
  begin
    FPaddingY := AValue;
    UpdateScrollBars();
    Invalidate();
  end;
end;

procedure TFtContainer.HandleVScroll(Sender: TObject; Value: Double);
begin
  if Abs(FScrollY - Value) > 1e-4 then
    SetScrollY(Value);
end;

procedure TFtContainer.HandleHScroll(Sender: TObject; Value: Double);
begin
  if Abs(FScrollX - Value) > 1e-4 then
    SetScrollX(Value);
end;

procedure TFtContainer.ShiftChildren(DeltaX, DeltaY: Integer);
var
  i: Integer;
  child: TFtWidget;
begin
  if (DeltaX = 0) and (DeltaY = 0) then Exit;

  for i := 0 to Children.Count - 1 do
  begin
    child := TFtWidget(Children[i]);
    if (child <> FVScrollBar) and (child <> FHScrollBar) then
      child.SetBounds(child.X - DeltaX, child.Y - DeltaY, child.Width, child.Height);
  end;
end;

procedure TFtContainer.AddChildRelative(AWidget: TFtWidget; ARelX, ARelY: Integer);
begin
  if not Assigned(AWidget) then Exit;
  AWidget.X := Round(X + FPaddingX) - FLastIntScrollX + ARelX;
  AWidget.Y := Round(Y + FPaddingY) - FLastIntScrollY + ARelY;
  UpdateScrollBars();
end;

procedure TFtContainer.RecalculateContentSize();
var
  i: Integer;
  child: TFtWidget;
  maxW, maxH, viewH: Double;
  relR, relB: Double;
begin
  if not FAutoContentSize then Exit;
  maxW := 0.0;
  maxH := 0.0;
  for i := 0 to Children.Count - 1 do
  begin
    child := TFtWidget(Children[i]);
    if (child <> FVScrollBar) and (child <> FHScrollBar) and child.Visible then
    begin
      relR := (child.X - (X + FPaddingX) + FLastIntScrollX) + child.Width;
      relB := (child.Y - (Y + FPaddingY) + FLastIntScrollY) + child.Height;
      if relR > maxW then maxW := relR;
      if relB > maxH then maxH := relB;
    end;
  end;
  if (maxW > 0.0) or (maxH > 0.0) then
  begin
    viewH := Math.Max(0.0, Height - (FPaddingY * 2.0));
    if maxH > viewH then
      maxH := maxH + 24.0;
    FContentWidth := maxW;
    FContentHeight := maxH;
  end;
end;

procedure TFtContainer.GetClientRect(out AX, AY, AW, AH: Double);
var
  vBarW, hBarH: Double;
begin
  vBarW := 0.0;
  hBarH := 0.0;
  if Assigned(FVScrollBar) and FVScrollBar.Visible then
    vBarW := FVScrollBar.Width + 2.0;
  if Assigned(FHScrollBar) and FHScrollBar.Visible then
    hBarH := FHScrollBar.Height + 2.0;

  AX := X + FPaddingX;
  AY := Y + FPaddingY;
  AW := Math.Max(0.0, Width - (FPaddingX * 2.0) - vBarW);
  AH := Math.Max(0.0, Height - (FPaddingY * 2.0) - hBarH);
end;

function TFtContainer.GetEffectiveCornerRadius(): Double;
var
  st: TFtWidgetStyle;
  maxR: Double;
begin
  if FCornerRadius >= 0.0 then
    Result := FCornerRadius
  else
  begin
    st := GetResolvedStyle();
    if st.HasBorderRadius then
      Result := st.BorderRadius
    else if FDrawFrame then
      Result := FtGetTheme().CornerRadius
    else
      Result := 0.0;
  end;
  if (Height > 0) and (Width > 0) then
  begin
    maxR := Math.Min(Width * 0.5, Height * 0.5);
    if Result > maxR then
      Result := maxR;
  end;
end;

function TFtContainer.GetInnerRadius(): Double;
var
  outerRad, pad: Double;
  bw: Double;
  st: TFtWidgetStyle;
begin
  outerRad := GetEffectiveCornerRadius();
  if outerRad <= 0.5 then Exit(0.0);

  bw := 0.0;
  if FDrawFrame then
  begin
    st := GetResolvedStyle();
    bw := 1.0;
    if st.HasBorderWidth then bw := st.BorderWidth;
  end;

  pad := Math.Max(bw, Math.Max(FPaddingX, FPaddingY));
  Result := Math.Max(0.0, outerRad - pad);
end;

procedure TFtContainer.GetRenderArea(out AX, AY, AW, AH, ARadius: Double);
var
  bw: Double;
  st: TFtWidgetStyle;
  vBarW, hBarH: Double;
begin
  vBarW := 0.0;
  hBarH := 0.0;
  if Assigned(FVScrollBar) and FVScrollBar.Visible then
    vBarW := FVScrollBar.Width + 2.0;
  if Assigned(FHScrollBar) and FHScrollBar.Visible then
    hBarH := FHScrollBar.Height + 2.0;

  bw := 0.0;
  if FDrawFrame then
  begin
    st := GetResolvedStyle();
    bw := 1.0;
    if st.HasBorderWidth then bw := st.BorderWidth;
  end;

  AX := Math.Max(X + bw, X + FPaddingX);
  AY := Math.Max(Y + bw, Y + FPaddingY);
  AW := Math.Max(0.0, Width - (AX - X) - Math.Max(bw, FPaddingX) - vBarW);
  AH := Math.Max(0.0, Height - (AY - Y) - Math.Max(bw, FPaddingY) - hBarH);
  ARadius := GetInnerRadius();
end;

function TFtContainer.GetChildRenderArea(out AX, AY, AW, AH, ARadius: Double): Boolean;
begin
  GetRenderArea(AX, AY, AW, AH, ARadius);
  Result := True;
end;

procedure TFtContainer.UpdateScrollBars();
var
  barThickness: Double;
  vNeeded, hNeeded: Boolean;
  viewW, viewH: Double;
begin
  if (not Assigned(FVScrollBar)) or (not Assigned(FHScrollBar)) then Exit;

  RecalculateContentSize();

  barThickness := 9.0;
  viewW := Math.Max(0.0, Width - (FPaddingX * 2.0));
  viewH := Math.Max(0.0, Height - (FPaddingY * 2.0));

  vNeeded := False;
  hNeeded := False;

  case FScrollBarMode of
    ftsbmNone:
    begin
      vNeeded := False;
      hNeeded := False;
    end;
    ftsbmHorizontalOnly:
    begin
      hNeeded := FContentWidth > viewW;
    end;
    ftsbmVerticalOnly:
    begin
      vNeeded := FContentHeight > viewH;
    end;
    ftsbmAutoBoth:
    begin
      vNeeded := FContentHeight > viewH;
      if vNeeded then
        hNeeded := FContentWidth > (viewW - barThickness - 2.0)
      else
        hNeeded := FContentWidth > viewW;

      if hNeeded and not vNeeded then
        vNeeded := FContentHeight > (viewH - barThickness - 2.0);
    end;
  end;

  if vNeeded then
    viewW := Math.Max(0.0, viewW - barThickness - 2.0);
  if hNeeded then
    viewH := Math.Max(0.0, viewH - barThickness - 2.0);

  if FVScrollBar.Visible <> vNeeded then
    FVScrollBar.Visible := vNeeded;
  if FHScrollBar.Visible <> hNeeded then
    FHScrollBar.Visible := hNeeded;

  if vNeeded then
  begin
    FVScrollBar.X := X + Width - Round(barThickness) - 3;
    FVScrollBar.Y := Y + 3;
    FVScrollBar.Width := Round(barThickness);
    if hNeeded then
      FVScrollBar.Height := Height - 6 - Round(barThickness) - 2
    else
      FVScrollBar.Height := Height - 6;
    FVScrollBar.SetRange(0.0, Math.Max(0.0, FContentHeight - viewH), viewH);
    FVScrollBar.Step := 25.0;
  end;

  if hNeeded then
  begin
    FHScrollBar.X := X + 3;
    FHScrollBar.Y := Y + Height - Round(barThickness) - 3;
    if vNeeded then
      FHScrollBar.Width := Width - 6 - Round(barThickness) - 2
    else
      FHScrollBar.Width := Width - 6;
    FHScrollBar.Height := Round(barThickness);
    FHScrollBar.SetRange(0.0, Math.Max(0.0, FContentWidth - viewW), viewW);
    FHScrollBar.Step := 25.0;
  end;

  // Clamp scroll positions after scrollbar visibility/geometry are up to date
  if FContentHeight > viewH then
  begin
    if FScrollY > FContentHeight - viewH then
      SetScrollY(FContentHeight - viewH);
  end
  else
    SetScrollY(0.0);

  if FContentWidth > viewW then
  begin
    if FScrollX > FContentWidth - viewW then
      SetScrollX(FContentWidth - viewW);
  end
  else
    SetScrollX(0.0);

  if vNeeded and (Abs(FVScrollBar.Value - FScrollY) > 1e-4) then
    FVScrollBar.Value := FScrollY;
  if hNeeded and (Abs(FHScrollBar.Value - FScrollX) > 1e-4) then
    FHScrollBar.Value := FScrollX;
end;

procedure TFtContainer.SetBounds(AX, AY, AW, AH: Integer);
var
  dx, dy, i: Integer;
  child: TFtWidget;
begin
  dx := AX - X;
  dy := AY - Y;
  inherited SetBounds(AX, AY, AW, AH);
  if ((dx <> 0) or (dy <> 0)) and Assigned(Children) then
  begin
    for i := 0 to Children.Count - 1 do
    begin
      child := TFtWidget(Children[i]);
      if (child <> FVScrollBar) and (child <> FHScrollBar) then
        child.SetBounds(child.X + dx, child.Y + dy, child.Width, child.Height);
    end;
  end;
  UpdateScrollBars();
end;

procedure TFtContainer.UpdateLayout();
begin
  inherited UpdateLayout();
  UpdateScrollBars();
end;

procedure TFtContainer.DrawBackground(Canvas: TFtCanvas);
var
  st: TFtWidgetStyle;
  rad, bw: Double;
  bg: TFtRgbColor;
  cx, cy, cw, ch: Integer;
  drawShadow: Boolean;
  effBlur: Double;
begin
  st := GetResolvedStyle();
  if st.HasBgColor or st.HasBorderColor or st.HasBorderRadius or (FBackdropBlur > 0.5) or st.HasBackdropBlur then
  begin
    rad := GetEffectiveCornerRadius();

    // Drop shadow
    drawShadow := (st.HasShadow and st.EnableShadow) or (not st.HasShadow and FDrawFrame and FtGetTheme().EnableShadow);
    if drawShadow and Canvas.GetClipRect(cx, cy, cw, ch) then
    begin
      // If clip rect is strictly inside the container interior, the outer shadow is not touched
      if (cx >= X + 6) and (cy >= Y + 6) and (cx + cw <= X + Width - 6) and (cy + ch <= Y + Height - 6) then
        drawShadow := False;
    end;
    if drawShadow then
      Canvas.DrawShadow(X, Y, Width, Height, rad, 0.0, 2.0, 6.5, 0.0, 0.0, 0.0, 0.07);

    // Backdrop blur (frosted glass / acrylic effect)
    effBlur := 0.0;
    if FBackdropBlur >= 0.0 then
      effBlur := FBackdropBlur
    else if st.HasBackdropBlur and (st.BackdropBlur > 0.5) then
      effBlur := st.BackdropBlur;

    if (effBlur > 0.5) and IsBackdropCacheValid() then
    begin
      RestoreBackdropCache(Canvas);
      Exit;
    end;

    if effBlur > 0.5 then
    begin
      if not Canvas.GetClipRect(cx, cy, cw, ch) or
         FtIsWindowResizing() or
         ((cx <= X + 2) and (cy <= Y + 2) and
          (cx + cw >= Min(Canvas.Width, Round(X + Width)) - 2) and
          (cy + ch >= Min(Canvas.Height, Round(Y + Height)) - 2)) then
      begin
        if FtIsWindowResizing() then
          Canvas.BlurRoundedRect(X, Y, Width, Height, rad, 6.0)
        else
          Canvas.BlurRoundedRect(X, Y, Width, Height, rad, effBlur);
      end;
    end;

    // Background
    if st.HasBgColor then
      Canvas.DrawRoundedRect(X, Y, Width, Height, rad, st.BgColor.R, st.BgColor.G, st.BgColor.B, st.BgColor.A)
    else if FDrawFrame and not ((FBackdropBlur > 0.5) or st.HasBackdropBlur) then
    begin
      bg := FtGetTheme().GetInputBackground();
      Canvas.DrawRoundedRect(X, Y, Width, Height, rad, bg.R, bg.G, bg.B, 1.0);
    end;

    // Border
    bw := 1.0;
    if st.HasBorderWidth then bw := st.BorderWidth;
    if (bw > 0.0) and st.HasBorderColor then
      Canvas.DrawRoundedRectOutline(X, Y, Width, Height, rad, bw, st.BorderColor.R, st.BorderColor.G, st.BorderColor.B, st.BorderColor.A);

    // Focus ring
    if IsFocusedForDrawing() and FDrawFocusRing then
      FtGetTheme().DrawFocusRing(Canvas, X, Y, Width, Height, rad);

    if (effBlur > 0.5) and not FtIsWindowResizing() then
      CaptureBackdropCache(Canvas);
  end
  else if FDrawFrame then
    FtGetTheme().DrawInputPlate(Canvas, X, Y, Width, Height, IsFocusedForDrawing() and FDrawFocusRing, GetEffectiveCornerRadius());
end;

procedure TFtContainer.DrawContent(Canvas: TFtCanvas);
begin
  // Base container does nothing here; descendants like TFtTextArea override this
end;

procedure TFtContainer.DrawChildren(Canvas: TFtCanvas);
var
  i: Integer;
  child: TFtWidget;
  chOpac: Double;
begin
  for i := 0 to Children.Count - 1 do
  begin
    child := TFtWidget(Children[i]);
    if (child <> FVScrollBar) and (child <> FHScrollBar) and child.Visible then
      if Canvas.IntersectsClip(child.X - 4, child.Y - 4, child.Width + 8, child.Height + 8) then
      begin
        chOpac := child.Opacity;
        if chOpac <= 0.0 then Continue;
        if chOpac < 0.999 then
        begin
          Canvas.PushAlpha(chOpac);
          try
            child.Draw(Canvas);
          finally
            Canvas.PopAlpha();
          end;
        end
        else
          child.Draw(Canvas);
      end;
  end;
end;

procedure TFtContainer.Draw(Canvas: TFtCanvas);
var
  clipX, clipY, clipW, clipH, innerRad: Double;
  st: TFtWidgetStyle;
  rad, bw: Double;
  bd: TFtRgbColor;
  borderR, borderG, borderB, borderAlpha: Double;
  hasBorder: Boolean;
begin
  if not Visible then Exit;
  if not Canvas.IntersectsClip(X - 4, Y - 4, Width + 8, Height + 8) then Exit;

  UpdateScrollBars();

  DrawBackground(Canvas);

  GetRenderArea(clipX, clipY, clipW, clipH, innerRad);

  // Dynamic container clipping: all content & children automatically conform to the container's render area
  Canvas.PushClipRoundedRect(clipX, clipY, clipW, clipH, innerRad);
  try
    DrawContent(Canvas);
    DrawChildren(Canvas);
  finally
    Canvas.PopClipRoundedRect();
  end;

  if Assigned(FVScrollBar) and FVScrollBar.Visible and Canvas.IntersectsClip(FVScrollBar.X - 4, FVScrollBar.Y - 4, FVScrollBar.Width + 8, FVScrollBar.Height + 8) then
    FVScrollBar.Draw(Canvas);
  if Assigned(FHScrollBar) and FHScrollBar.Visible and Canvas.IntersectsClip(FHScrollBar.X - 4, FHScrollBar.Y - 4, FHScrollBar.Width + 8, FHScrollBar.Height + 8) then
    FHScrollBar.Draw(Canvas);

  // Re-stroke container border outline over children/scrollbars to guarantee a clean, unbroken frame
  if FDrawFrame then
  begin
    st := GetResolvedStyle();
    rad := GetEffectiveCornerRadius();
    bw := 1.0;
    if st.HasBorderWidth then bw := st.BorderWidth;

    hasBorder := False;
    borderAlpha := 1.0;
    if st.HasBorderColor then
    begin
      borderR := st.BorderColor.R;
      borderG := st.BorderColor.G;
      borderB := st.BorderColor.B;
      borderAlpha := st.BorderColor.A;
      hasBorder := (bw > 0.0);
    end
    else
    begin
      bd := FtGetTheme().GetInputBorder();
      borderR := bd.R;
      borderG := bd.G;
      borderB := bd.B;
      borderAlpha := 1.0;
      hasBorder := True;
    end;

    if IsFocusedForDrawing() and FDrawFocusRing then
    begin
      if not st.HasBorderColor then
      begin
        bd := FtGetTheme().GetAccentColor();
        borderR := bd.R;
        borderG := bd.G;
        borderB := bd.B;
        borderAlpha := 1.0;
      end;
      hasBorder := True;
    end;

    if hasBorder and (bw > 0.0) then
      Canvas.DrawRoundedRectOutline(X, Y, Width, Height, rad, bw, borderR, borderG, borderB, borderAlpha);

    if IsFocusedForDrawing() and FDrawFocusRing then
      FtGetTheme().DrawFocusRing(Canvas, X, Y, Width, Height, rad);
  end;
end;

procedure TFtContainer.InvalidateRect(AX, AY, AW, AH: Integer);
var
  ix1, iy1, ix2, iy2: Integer;
begin
  if not Visible then Exit;

  if HasBackdropBlur() and not IsBackdropCacheValid() then
  begin
    // Frosted glass / backdrop blur requires repainting the entire container
    // when the cache is not yet valid so the underlying scene is cleanly blurred and cached.
    if Assigned(Parent) then
      Parent.InvalidateRect(X - 6, Y - 6, Width + 12, Height + 12);
    Exit;
  end;

  ix1 := AX;
  iy1 := AY;
  ix2 := AX + AW;
  iy2 := AY + AH;
  if ix1 < X - 4 then ix1 := X - 4;
  if iy1 < Y - 4 then iy1 := Y - 4;
  if ix2 > X + Width + 4 then ix2 := X + Width + 4;
  if iy2 > Y + Height + 4 then iy2 := Y + Height + 4;

  if (ix2 > ix1) and (iy2 > iy1) then
  begin
    if Assigned(Parent) then
      Parent.InvalidateRect(ix1, iy1, ix2 - ix1, iy2 - iy1);
  end;
end;

function TFtContainer.HitTest(AX, AY: Integer): TFtWidget;
var
  i: Integer;
  child, target: TFtWidget;
  cx, cy, cw, ch, innerRad: Double;
  dx, dy: Double;
  arcX, arcY: Double;
  inCorner: Boolean;
begin
  Result := nil;
  if not Visible then Exit;

  UpdateScrollBars();

  // Test scrollbars first
  if Assigned(FVScrollBar) and FVScrollBar.Visible then
  begin
    target := FVScrollBar.HitTest(AX, AY);
    if Assigned(target) then Exit(target);
  end;
  if Assigned(FHScrollBar) and FHScrollBar.Visible then
  begin
    target := FHScrollBar.HitTest(AX, AY);
    if Assigned(target) then Exit(target);
  end;

  // Test children within dynamic render area
  GetRenderArea(cx, cy, cw, ch, innerRad);
  if (AX >= cx) and (AX <= cx + cw) and (AY >= cy) and (AY <= cy + ch) then
  begin
    inCorner := False;
    if innerRad > 0.5 then
    begin
      if (AX < cx + innerRad) and (AY < cy + innerRad) then
      begin
        arcX := cx + innerRad; arcY := cy + innerRad;
        dx := (AX + 0.5) - arcX; dy := (AY + 0.5) - arcY;
        if dx * dx + dy * dy > innerRad * innerRad then inCorner := True;
      end
      else if (AX > cx + cw - innerRad) and (AY < cy + innerRad) then
      begin
        arcX := cx + cw - innerRad; arcY := cy + innerRad;
        dx := (AX + 0.5) - arcX; dy := (AY + 0.5) - arcY;
        if dx * dx + dy * dy > innerRad * innerRad then inCorner := True;
      end
      else if (AX < cx + innerRad) and (AY > cy + ch - innerRad) then
      begin
        arcX := cx + innerRad; arcY := cy + ch - innerRad;
        dx := (AX + 0.5) - arcX; dy := (AY + 0.5) - arcY;
        if dx * dx + dy * dy > innerRad * innerRad then inCorner := True;
      end
      else if (AX > cx + cw - innerRad) and (AY > cy + ch - innerRad) then
      begin
        arcX := cx + cw - innerRad; arcY := cy + ch - innerRad;
        dx := (AX + 0.5) - arcX; dy := (AY + 0.5) - arcY;
        if dx * dx + dy * dy > innerRad * innerRad then inCorner := True;
      end;
    end;

    if not inCorner then
    begin
      for i := Children.Count - 1 downto 0 do
      begin
        child := TFtWidget(Children[i]);
        if (child <> FVScrollBar) and (child <> FHScrollBar) and child.Visible then
        begin
          if Width < 400 then
          begin
          end;
          target := child.HitTest(AX, AY);
          if Assigned(target) then
            Exit(target);
        end;
      end;
    end;
  end;

  // Otherwise check container bounds
  if (AX >= X) and (AX <= X + Width) and (AY >= Y) and (AY <= Y + Height) then
    Result := Self;
end;

procedure TFtContainer.MouseDown(AX, AY: Integer; AButton: Integer);
begin
  // Mouse wheel
  if (AButton in [4, 5]) and Assigned(FVScrollBar) and FVScrollBar.Visible then
  begin
    if AButton = 4 then
      SetScrollY(FScrollY - 30.0)
    else
      SetScrollY(FScrollY + 30.0);
    Exit;
  end;
  if (AButton in [6, 7]) and Assigned(FHScrollBar) and FHScrollBar.Visible then
  begin
    if AButton = 6 then
      SetScrollX(FScrollX - 30.0)
    else
      SetScrollX(FScrollX + 30.0);
    Exit;
  end;

  inherited MouseDown(AX, AY, AButton);

  if FFocusable and (AButton = 1) then
    SetFocus();
end;

end.
