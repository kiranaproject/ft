unit Ft.Window;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, Types, ctypes,
  Floria.Canvas.Agg, Ft.Canvas, Ft.Widget, Ft.Theme, Ft.Css;

type
  TFtWindowType = (
    ftwtNormal = 0,
    ftwtDialog = 1,
    ftwtPopupMenu = 2,
    ftwtDropdownMenu = 3,
    ftwtTooltip = 4,
    ftwtUtility = 5,
    ftwtDock = 6,
    ftwtDesktop = 7
  );

const
  mrNone = 0;
  mrOk = 1;
  mrCancel = 2;
  mrYes = 3;
  mrNo = 4;
  mrAbort = 5;
  mrRetry = 6;
  mrIgnore = 7;
  mrClose = 8;

type
  TFtWindowResizeEvent = procedure(Sender: TObject; NewWidth, NewHeight: Integer) of object;
  TFtSelectionLostHandler = procedure();
  TFtWindowMouseCallback = procedure(AWindow: Pointer; AX, AY: Integer; AButton: Integer; AUserData: Pointer); cdecl;
  TFtWindowMouseMoveCallback = procedure(AWindow: Pointer; AX, AY: Integer; AUserData: Pointer); cdecl;
  TFtWindowKeyCallback = procedure(AWindow: Pointer; AKeySym: Cardinal; AIsDown: Integer; AUserData: Pointer); cdecl;
  TFtWindowResizeCallback = procedure(AWindow: Pointer; AWidth, AHeight: Integer; AUserData: Pointer); cdecl;
  TFtWindowCloseCallback = function(AWindow: Pointer; AUserData: Pointer): cint32; cdecl;
  TFtWindowControlsInsetCallback = procedure(AWindow: Pointer; ALeft, ARight, ATop, ABottom: cint32; AUserData: Pointer); cdecl;
  TFtWindowDropEnterCallback = function(AWindow: Pointer; AX, AY: cint32; AMimeTypes: PChar; AActions: cint32; AUserData: Pointer): cint32; cdecl;
  TFtWindowDropOverCallback = function(AWindow: Pointer; AX, AY: cint32; AState: cuint32; APreferredAction: cint32; AUserData: Pointer): cint32; cdecl;
  TFtWindowDropLeaveCallback = procedure(AWindow: Pointer; AUserData: Pointer); cdecl;
  TFtWindowDropDataCallback = function(AWindow: Pointer; AX, AY: cint32; AAction: cint32; AState: cuint32;
                                       AMimeType, AData: PChar; ADataLen: cint32; AUserData: Pointer): cint32; cdecl;
  // Called when a popup holding a popup grab has to close: the user pressed outside it,
  // or pressed Escape. The grab is released before this runs, so a handler only has to
  // hide or free the window.
  TFtPopupDismissCallback = procedure(AUserData: Pointer); cdecl;

  TFtWindowControlsInset = record
    Left   : Integer;
    Right  : Integer;
    Top    : Integer;
    Bottom : Integer;
  end;

  TFtWindowControlsInsetChangedEvent = procedure(Sender: TObject; const AInset: TFtWindowControlsInset) of object;

  TFtWindow = class(TFtWidget)
  protected
    FTitle: string;
    FWindowClass: string;
    FBorderless: Boolean;
    FSkipTaskbar: Boolean;
    FWindowType: TFtWindowType;
    FWindowOpacity: Double;
    FBackgroundOpacity: Double;
    FBackgroundBlur: Boolean;
    FHoverWidget: TFtWidget;
    FPressedWidget: TFtWidget;
    FFocusedWidget: TFtWidget;
    FMainMenu: TFtWidget;
    FActivePopup: TFtWidget;
    FRootLayout: TFtWidget;
    FNeedsRepaint: Boolean;
    FDirtyLeft: Integer;
    FDirtyTop: Integer;
    FDirtyRight: Integer;
    FDirtyBottom: Integer;
    FHasDirtyRect: Boolean;
    FFullRepaint: Boolean;
    FPixelBuffer: PByte;
    FCanvas: TFtCanvas;
    FModalResult: Integer;
    FIsModal: Boolean;
    FOnResize: TFtWindowResizeEvent;
    FOnMouseDown: TFtWindowMouseCallback;
    FOnMouseUp: TFtWindowMouseCallback;
    FOnMouseMove: TFtWindowMouseMoveCallback;
    FOnKey: TFtWindowKeyCallback;
    FOnWindowResize: TFtWindowResizeCallback;
    FWindowUserData: Pointer;
    FOnCloseCallback: TFtWindowCloseCallback;
    FOnCloseUserData: Pointer;
    FOnDropEnterCb: TFtWindowDropEnterCallback;
    FOnDropOverCb: TFtWindowDropOverCallback;
    FOnDropLeaveCb: TFtWindowDropLeaveCallback;
    FOnDropDataCb: TFtWindowDropDataCallback;
    FDropUserData: Pointer;
    FExtendedClientArea: Boolean;
    FWindowControlsInset: TFtWindowControlsInset;
    FOnControlsInsetChanged: TFtWindowControlsInsetChangedEvent;
    FOnControlsInsetCallback: TFtWindowControlsInsetCallback;
    FOnControlsInsetUserData: Pointer;
    FOnPopupDismiss: TFtPopupDismissCallback;
    FPopupDismissUserData: Pointer;

    procedure OnThemeChanged(); virtual;
    procedure OnStyleSheetChanged(); virtual;
    procedure SetVisible(AValue: Boolean); override;
  public
    constructor Create(W, H: Integer; const ATitle: string = ''); reintroduce; virtual;
    destructor Destroy(); override;

    function GetElementType(): string; override;
    function GetScreenWidth(): Integer; virtual;
    function GetScreenHeight(): Integer; virtual;
    function GetWindowOpacity(): Double; virtual;
    function GetBackgroundOpacity(): Double; virtual;
    function GetBackgroundBlur(): Boolean; virtual;

    // Platform-dependent virtual hook methods
    procedure Show(); virtual;
    procedure Hide(); virtual;
    procedure Repaint(); virtual;
    procedure Resize(NewW, NewH: Integer; AApplyToBackend: Boolean = True); virtual;
    procedure SetPosition(NewX, NewY: Integer); virtual;
    procedure GetPosition(out OutX, OutY: Integer); virtual;
    function ClientToScreen(AX, AY: Integer): TPoint; virtual;
    function ScreenToClient(AX, AY: Integer): TPoint; virtual;
    procedure SetTitle(const ATitle: string); virtual;
    procedure SetWindowClass(const AValue: string); virtual;
    procedure SetBorderless(ABorderless: Boolean); virtual;
    procedure SetSkipTaskbar(ASkip: Boolean); virtual;
    procedure SetWindowType(AType: TFtWindowType); virtual;
    procedure SetStrutPartial(ALeft, ARight, ATop, ABottom: Cardinal;
                              ALeftStartY, ALeftEndY, ARightStartY, ARightEndY,
                              ATopStartX, ATopEndX, ABottomStartX, ABottomEndX: Cardinal); virtual;
    procedure SetIsModal(AValue: Boolean); virtual;
    procedure SetWindowOpacity(AOpacity: Double); virtual;
    procedure SetOpacity(AValue: Double); override;
    procedure SetBackgroundOpacity(AValue: Double); virtual;
    procedure SetBackgroundBlur(AValue: Boolean); virtual;
    procedure SetExtendedClientArea(AValue: Boolean); virtual;
    procedure BeginWindowMove(const ARootX, ARootY: Integer); virtual;
    procedure BeginWindowResize(const ARootX, ARootY: Integer; const ADirection: Integer); virtual;
    procedure OnWindowControlsInsetChanged(); virtual;
    procedure BringToFront(); virtual;
    procedure UpdateCursor(); virtual;
    procedure ClaimClipboard(); virtual;
    procedure ClaimPrimarySelection(const AText: string); virtual;
    procedure ClearPrimarySelection(); virtual;
    function FetchClipboardText(): string; virtual;
    function FetchPrimarySelectionText(): string; virtual;
    procedure GrabInput(); virtual;
    // A grab that routes every pointer event to this window, including events that
    // would otherwise go to another window of the same client. An outside click then
    // arrives here with coordinates outside the window, which is what makes
    // OnPopupDismiss possible. Menus use GrabInput instead: they need clicks inside
    // their own application to keep flowing normally, so clicking another menu title
    // switches menus rather than closing them.
    procedure GrabPopupInput(); virtual;
    // Releases the popup grab and calls OnPopupDismiss. Public so a caller can close a
    // popup for its own reasons (the icon being clicked again, for instance) without
    // duplicating the ungrab-then-notify order.
    procedure DismissPopup(); virtual;
    procedure UngrabInput(); virtual;
    function GetNativeHandle(): Pointer; virtual;
    function BeginDragUris(const AUris: string; AAllowedActions: Integer = $07): Integer; virtual;

    // Platform-independent widget, focus & dirty rect logic
    procedure Invalidate(); override;
    procedure InvalidateRect(AX, AY, AW, AH: Integer); override;
    procedure WidgetDestroyed(AWidget: TFtWidget); override;
    procedure RequestFocus(AWidget: TFtWidget); override;
    procedure SetFocusedWidget(AWidget: TFtWidget); virtual;
    procedure FocusNext(ABackward: Boolean = False); virtual;
    procedure SetActivePopup(APopup: TFtWidget); virtual;
    procedure ClearActivePopup(); virtual;
    procedure Close(); virtual;
    function ShowModal(): Integer; virtual;
    procedure SetRootLayout(ALayout: TFtWidget); virtual;
    // Event overrides
    procedure MouseDown(AX, AY: Integer; AButton: Integer); override;
    procedure MouseUp(AX, AY: Integer; AButton: Integer); override;
    procedure MouseMove(AX, AY: Integer); override;
    procedure KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string); override;
    procedure KeyUp(AKeySym: Cardinal; AState: Cardinal); override;

    property Canvas: TFtCanvas read FCanvas;
    property PixelBuffer: PByte read FPixelBuffer;
    property Title: string read FTitle write SetTitle;
    property WindowClass: string read FWindowClass write SetWindowClass;
    property Borderless: Boolean read FBorderless write SetBorderless;
    property ExtendedClientArea: Boolean read FExtendedClientArea write SetExtendedClientArea;
    property WindowControlsInset: TFtWindowControlsInset read FWindowControlsInset write FWindowControlsInset;
    property OnControlsInsetChanged: TFtWindowControlsInsetChangedEvent read FOnControlsInsetChanged write FOnControlsInsetChanged;
    property OnControlsInsetCallback: TFtWindowControlsInsetCallback read FOnControlsInsetCallback write FOnControlsInsetCallback;
    property OnControlsInsetUserData: Pointer read FOnControlsInsetUserData write FOnControlsInsetUserData;
    property SkipTaskbar: Boolean read FSkipTaskbar write SetSkipTaskbar;
    property WindowType: TFtWindowType read FWindowType write SetWindowType;
    property WindowOpacity: Double read GetWindowOpacity write SetWindowOpacity;
    property BackgroundOpacity: Double read GetBackgroundOpacity write SetBackgroundOpacity;
    property BackgroundBlur: Boolean read GetBackgroundBlur write SetBackgroundBlur;
    property RootLayout: TFtWidget read FRootLayout write SetRootLayout;
    property FocusedWidget: TFtWidget read FFocusedWidget;
    property HoverWidget: TFtWidget read FHoverWidget;
    property PressedWidget: TFtWidget read FPressedWidget;
    property MainMenu: TFtWidget read FMainMenu write FMainMenu;
    property ActivePopup: TFtWidget read FActivePopup write SetActivePopup;
    property ScreenWidth: Integer read GetScreenWidth;
    property ScreenHeight: Integer read GetScreenHeight;
    property NeedsRepaint: Boolean read FNeedsRepaint write FNeedsRepaint;
    property HasDirtyRect: Boolean read FHasDirtyRect write FHasDirtyRect;
    property FullRepaint: Boolean read FFullRepaint write FFullRepaint;
    property DirtyLeft: Integer read FDirtyLeft write FDirtyLeft;
    property DirtyTop: Integer read FDirtyTop write FDirtyTop;
    property DirtyRight: Integer read FDirtyRight write FDirtyRight;
    property DirtyBottom: Integer read FDirtyBottom write FDirtyBottom;
    property ModalResult: Integer read FModalResult write FModalResult;
    property IsModal: Boolean read FIsModal write SetIsModal;
    property OnResize: TFtWindowResizeEvent read FOnResize write FOnResize;
    property OnWindowMouseDown: TFtWindowMouseCallback read FOnMouseDown write FOnMouseDown;
    property OnWindowMouseUp: TFtWindowMouseCallback read FOnMouseUp write FOnMouseUp;
    property OnWindowMouseMove: TFtWindowMouseMoveCallback read FOnMouseMove write FOnMouseMove;
    property OnWindowKey: TFtWindowKeyCallback read FOnKey write FOnKey;
    property OnWindowResize: TFtWindowResizeCallback read FOnWindowResize write FOnWindowResize;
    property WindowUserData: Pointer read FWindowUserData write FWindowUserData;
    property OnPopupDismiss: TFtPopupDismissCallback read FOnPopupDismiss write FOnPopupDismiss;
    property PopupDismissUserData: Pointer read FPopupDismissUserData write FPopupDismissUserData;
    property OnCloseCallback: TFtWindowCloseCallback read FOnCloseCallback write FOnCloseCallback;
    property OnCloseUserData: Pointer read FOnCloseUserData write FOnCloseUserData;
    property OnDropEnterCb: TFtWindowDropEnterCallback read FOnDropEnterCb write FOnDropEnterCb;
    property OnDropOverCb: TFtWindowDropOverCallback read FOnDropOverCb write FOnDropOverCb;
    property OnDropLeaveCb: TFtWindowDropLeaveCallback read FOnDropLeaveCb write FOnDropLeaveCb;
    property OnDropDataCb: TFtWindowDropDataCallback read FOnDropDataCb write FOnDropDataCb;
    property DropUserData: Pointer read FDropUserData write FDropUserData;
  end;

  TFtWindowClass = class of TFtWindow;

var
  GWindows: TFPList = nil;
  GActiveWindow: TFtWindow = nil;
  GDefaultWindowClass: TFtWindowClass = nil;
  GGrabbedPopup: TFtWidget = nil;
  // The window holding a popup grab, when it is not a menu. Menus are tracked by
  // GGrabbedPopup instead, because keyboard navigation needs the menu object itself.
  GGrabbedPopupWindow: TFtWindow = nil;
  GModalWindow: TFtWindow = nil;
  gClipboardText: string = '';
  gPrimarySelectionText: string = '';
  gOnPrimarySelectionLost: TFtSelectionLostHandler = nil;

function FtCreateWindow(W, H: Integer; const Title: string = ''; AType: TFtWindowType = ftwtNormal): TFtWindow;
procedure FtRegisterWindowClass(AClass: TFtWindowClass);
function FtGetActiveWindow(): TFtWindow;
procedure FtSetActiveWindow(AWindow: TFtWindow);

procedure FtSetClipboardText(const AText: string);
function FtGetClipboardText(): string;
procedure FtClaimPrimarySelection(const AText: string);
procedure FtClearPrimarySelection();
procedure FtSetSelectionLostHandler(AHandler: TFtSelectionLostHandler);

procedure FtGrabMenuInput(AWindow: TFtWindow);
procedure FtUngrabMenuInput(AWindow: TFtWindow);

function FindFocusableWidget(AWidget: TFtWidget): TFtWidget;

{ Backend hook: the X11 backend registers FtBackendProcessEvents here so
  TFtWindow.ShowModal can call it without a circular unit dependency. }
type
  TFtProcessEventsProc = procedure();
  TFtIsWindowResizingFunc = function(): Boolean;

procedure FtRegisterProcessEventsProc(AProc: TFtProcessEventsProc);
function FtIsWindowResizing(): Boolean;

var
  GProcessEventsProc: TFtProcessEventsProc = nil;
  GIsWindowResizingFunc: TFtIsWindowResizingFunc = nil;

implementation

function FtIsWindowResizing(): Boolean;
begin
  if Assigned(GIsWindowResizingFunc) then
    Result := GIsWindowResizingFunc()
  else
    Result := False;
end;

type
  TFtWindowBroadcaster = class
    procedure HandleThemeChanged();
    procedure HandleStyleSheetChanged();
  end;

var
  GBroadcaster: TFtWindowBroadcaster = nil;

procedure TFtWindowBroadcaster.HandleThemeChanged();
var
  i: Integer;
begin
  if Assigned(GWindows) then
  begin
    for i := 0 to GWindows.Count - 1 do
      TFtWindow(GWindows[i]).OnThemeChanged();
  end;
end;

procedure TFtWindowBroadcaster.HandleStyleSheetChanged();
var
  i: Integer;
begin
  if Assigned(FtGetTheme()) then
    FtGetTheme().InvalidateColorCache();
  if Assigned(GWindows) then
  begin
    for i := 0 to GWindows.Count - 1 do
      TFtWindow(GWindows[i]).OnStyleSheetChanged();
  end;
end;

function FindFocusableWidget(AWidget: TFtWidget): TFtWidget;
var
  w: TFtWidget;
begin
  w := AWidget;
  while Assigned(w) do
  begin
    if w.CanFocus() then
      Exit(w);
    w := w.Parent;
  end;
  Result := nil;
end;

procedure FtRegisterProcessEventsProc(AProc: TFtProcessEventsProc);
begin
  GProcessEventsProc := AProc;
end;

{ TFtWindow }

constructor TFtWindow.Create(W, H: Integer; const ATitle: string);
begin
  inherited Create(nil);
  FTitle := ATitle;
  FWindowClass := '';
  X := 0;
  Y := 0;
  Width := W;
  Height := H;
  Visible := False;
  FTitle := Title;
  FBorderless := False;
  FSkipTaskbar := False;
  FWindowType := ftwtNormal;
  FWindowOpacity := 1.0;
  FBackgroundOpacity := 1.0;
  FBackgroundBlur := False;
  FHoverWidget := nil;
  FPressedWidget := nil;
  FFocusedWidget := nil;
  FMainMenu := nil;
  FActivePopup := nil;
  FNeedsRepaint := True;
  FFullRepaint := True;
  FHasDirtyRect := False;
  FModalResult := mrNone;
  FIsModal := False;
  FOnResize := nil;
  FOnMouseDown := nil;
  FOnMouseUp := nil;
  FOnMouseMove := nil;
  FOnKey := nil;
  FOnWindowResize := nil;
  FWindowUserData := nil;
  FOnCloseCallback := nil;
  FOnCloseUserData := nil;
  FOnDropEnterCb := nil;
  FOnDropOverCb := nil;
  FOnDropLeaveCb := nil;
  FOnDropDataCb := nil;
  FDropUserData := nil;
  FExtendedClientArea := False;
  FillChar(FWindowControlsInset, SizeOf(FWindowControlsInset), 0);
  FOnControlsInsetChanged := nil;
  FOnControlsInsetCallback := nil;
  FOnControlsInsetUserData := nil;

  if (Width > 0) and (Height > 0) then
  begin
    GetMem(FPixelBuffer, Width * Height * 4);
    FillChar(FPixelBuffer^, Width * Height * 4, 0);
    FCanvas := TFtCanvasAgg.Create(FPixelBuffer, Width, Height);
  end
  else
  begin
    FPixelBuffer := nil;
    FCanvas := nil;
  end;

  if not Assigned(GWindows) then
    GWindows := TFPList.Create();
  GWindows.Add(Self);
  GActiveWindow := Self;
end;

destructor TFtWindow.Destroy();
begin
  if Assigned(GWindows) then
  begin
    GWindows.Remove(Self);
    if GActiveWindow = Self then
    begin
      if GWindows.Count > 0 then
        GActiveWindow := TFtWindow(GWindows[GWindows.Count - 1])
      else
        GActiveWindow := nil;
    end;
  end;

  if GGrabbedPopup = Self then
    GGrabbedPopup := nil;
  if GGrabbedPopupWindow = Self then
    GGrabbedPopupWindow := nil;

  if Assigned(FCanvas) then
    FreeAndNil(FCanvas);
  if Assigned(FPixelBuffer) then
  begin
    FreeMem(FPixelBuffer);
    FPixelBuffer := nil;
  end;

  inherited Destroy();
end;

function TFtWindow.GetElementType(): string;
begin
  Result := 'window';
end;

procedure TFtWindow.OnThemeChanged();
begin
  InvalidateStyle();
  Invalidate();
end;

procedure TFtWindow.OnStyleSheetChanged();
begin
  InvalidateStyle();
  Invalidate();
end;

function TFtWindow.GetScreenWidth(): Integer;
begin
  Result := 1920;
end;

function TFtWindow.GetScreenHeight(): Integer;
begin
  Result := 1080;
end;

function TFtWindow.GetWindowOpacity(): Double;
begin
  Result := FWindowOpacity;
end;

function TFtWindow.GetBackgroundOpacity(): Double;
begin
  Result := FBackgroundOpacity;
end;

function TFtWindow.GetBackgroundBlur(): Boolean;
begin
  Result := FBackgroundBlur;
end;

procedure TFtWindow.Show();
var
  i: Integer;
begin
  if Assigned(FRootLayout) then
    FRootLayout.UpdateLayout();
  if Assigned(Children) then
    for i := 0 to Children.Count - 1 do
      if TFtWidget(Children[i]) <> FRootLayout then
        TFtWidget(Children[i]).UpdateLayout();
  FVisible := True;
  Invalidate();
end;

procedure TFtWindow.Hide();
begin
  FVisible := False;
end;

procedure TFtWindow.SetVisible(AValue: Boolean);
begin
  if FVisible = AValue then Exit;
  if AValue then
    Show()
  else
    Hide();
end;

procedure TFtWindow.Repaint();
var
  st: TFtWidgetStyle;
  isPartial: Boolean;
  dirtyX, dirtyY, dirtyW, dirtyH: Integer;
  isTranslucent: Boolean;
  effBgA: Double;
  bgRadius: Double;
  rowY: Integer;
begin
  if (Width <= 0) or (Height <= 0) or not Assigned(FCanvas) then Exit;

  FNeedsRepaint := False;
  isPartial := FHasDirtyRect and not FFullRepaint;
  if FHasDirtyRect then
  begin
    dirtyX := FDirtyLeft;
    dirtyY := FDirtyTop;
    dirtyW := FDirtyRight - FDirtyLeft;
    dirtyH := FDirtyBottom - FDirtyTop;
  end
  else
  begin
    dirtyX := 0; dirtyY := 0; dirtyW := Width; dirtyH := Height;
  end;

  st := GetResolvedStyle();
  bgRadius := 0.0;
  if st.HasBorderRadius and (st.BorderRadius > 0.0) then
    bgRadius := st.BorderRadius;

  // A rounded background leaves its corners unpainted, which only works if the
  // surface starts transparent, so a radius makes the window translucent too.
  isTranslucent := ((FBackgroundOpacity < 0.999) or (st.HasBgColor and (st.BgColor.A < 0.999)) or
                    (bgRadius > 0.0) or
                    (FWindowType in [ftwtPopupMenu, ftwtDropdownMenu, ftwtTooltip]));

  if isPartial then
  begin
    FHasDirtyRect := False;
    FFullRepaint := False;

    if (dirtyW <= 0) or (dirtyH <= 0) then Exit;

    if isTranslucent and Assigned(FPixelBuffer) then
    begin
      for rowY := dirtyY to dirtyY + dirtyH - 1 do
        FillChar(PByte(FPixelBuffer)[(rowY * Width + dirtyX) * 4], dirtyW * 4, 0);
    end;

    FCanvas.ResetAllClipping();
    FCanvas.PushClipRect(dirtyX, dirtyY, dirtyW, dirtyH);
    try
      if not (FWindowType in [ftwtPopupMenu, ftwtDropdownMenu, ftwtTooltip]) then
      begin
        if st.HasBgColor then
        begin
          effBgA := st.BgColor.A * FBackgroundOpacity;
          if bgRadius > 0.0 then
            FCanvas.DrawRoundedRect(0, 0, Width, Height, bgRadius,
                                    st.BgColor.R, st.BgColor.G, st.BgColor.B, effBgA)
          else
            FCanvas.DrawRect(0, 0, Width, Height, st.BgColor.R, st.BgColor.G, st.BgColor.B, effBgA);
        end
        else
          FtGetTheme().DrawWindowBackground(FCanvas, Width, Height, FBackgroundOpacity, bgRadius);
      end;
      Self.Draw(FCanvas);
    finally
      FCanvas.ResetAllClipping();
    end;
  end
  else
  begin
    FHasDirtyRect := False;
    FFullRepaint := False;

    if isTranslucent and Assigned(FPixelBuffer) then
      FillChar(FPixelBuffer^, Width * Height * 4, 0);

    FCanvas.ResetAllClipping();
    if not (FWindowType in [ftwtPopupMenu, ftwtDropdownMenu, ftwtTooltip]) then
    begin
      if st.HasBgColor then
      begin
        effBgA := st.BgColor.A * FBackgroundOpacity;
        if bgRadius > 0.0 then
          FCanvas.DrawRoundedRect(0, 0, Width, Height, bgRadius,
                                  st.BgColor.R, st.BgColor.G, st.BgColor.B, effBgA)
        else
          FCanvas.DrawRect(0, 0, Width, Height, st.BgColor.R, st.BgColor.G, st.BgColor.B, effBgA);
      end
      else
        FtGetTheme().DrawWindowBackground(FCanvas, Width, Height, FBackgroundOpacity, bgRadius);
    end;
    Self.Draw(FCanvas);
  end;
end;

procedure TFtWindow.Resize(NewW, NewH: Integer; AApplyToBackend: Boolean = True);
var
  i: Integer;
begin
  if (NewW <= 0) or (NewH <= 0) then Exit;
  if (Width = NewW) and (Height = NewH) then Exit;

  Width := NewW;
  Height := NewH;
  if Assigned(FMainMenu) then
    FMainMenu.Width := Width;

  if Assigned(FCanvas) then
    FreeAndNil(FCanvas);
  if Assigned(FPixelBuffer) then
  begin
    FreeMem(FPixelBuffer);
    FPixelBuffer := nil;
  end;

  GetMem(FPixelBuffer, Width * Height * 4);
  FillChar(FPixelBuffer^, Width * Height * 4, 0);
  FCanvas := TFtCanvasAgg.Create(FPixelBuffer, Width, Height);

  if Assigned(FRootLayout) then
  begin
    FRootLayout.SetBounds(0, 0, Width, Height);
    FRootLayout.UpdateLayout();
  end;

  if Assigned(Children) then
    for i := 0 to Children.Count - 1 do
      if TFtWidget(Children[i]) <> FRootLayout then
        TFtWidget(Children[i]).UpdateLayout();

  if Assigned(FOnResize) then
    FOnResize(Self, Width, Height);
  if Assigned(FOnWindowResize) then
    FOnWindowResize(Pointer(Self), Width, Height, FWindowUserData);

  Invalidate();
end;

procedure TFtWindow.SetRootLayout(ALayout: TFtWidget);
begin
  FRootLayout := ALayout;
  if Assigned(FRootLayout) then
  begin
    FRootLayout.SetBounds(0, 0, Width, Height);
    FRootLayout.UpdateLayout();
  end;
  Invalidate();
end;

procedure TFtWindow.Close();
begin
  Hide();
  if FIsModal then
  begin
    FModalResult := mrCancel;
    if GModalWindow = Self then
      GModalWindow := nil;
  end;
end;

function TFtWindow.ShowModal(): Integer;
var
  prevModal: TFtWindow;
begin
  prevModal := GModalWindow;
  FModalResult := mrNone;
  SetIsModal(True);
  GModalWindow := Self;
  Show();
  BringToFront();
  while (FModalResult = mrNone) and Visible do
  begin
    if Assigned(GProcessEventsProc) then
      GProcessEventsProc();
    CheckSynchronize(0);
    Sleep(5);
  end;
  SetIsModal(False);
  GModalWindow := prevModal;
  if Assigned(prevModal) then
    prevModal.BringToFront()
  else if Assigned(GActiveWindow) and (GActiveWindow <> Self) then
    GActiveWindow.BringToFront();
  Result := FModalResult;
end;

procedure TFtWindow.MouseDown(AX, AY: Integer; AButton: Integer);
begin
  inherited MouseDown(AX, AY, AButton);
  if Assigned(FOnMouseDown) then
    FOnMouseDown(Pointer(Self), AX, AY, AButton, FWindowUserData);
end;

procedure TFtWindow.MouseUp(AX, AY: Integer; AButton: Integer);
begin
  inherited MouseUp(AX, AY, AButton);
  if Assigned(FOnMouseUp) then
    FOnMouseUp(Pointer(Self), AX, AY, AButton, FWindowUserData);
end;

procedure TFtWindow.MouseMove(AX, AY: Integer);
begin
  inherited MouseMove(AX, AY);
  if Assigned(FOnMouseMove) then
    FOnMouseMove(Pointer(Self), AX, AY, FWindowUserData);
end;

procedure TFtWindow.KeyDown(AKeySym: Cardinal; AState: Cardinal; const AChar: string);
begin
  inherited KeyDown(AKeySym, AState, AChar);
  if Assigned(FOnKey) then
    FOnKey(Pointer(Self), AKeySym, 1, FWindowUserData);
end;

procedure TFtWindow.KeyUp(AKeySym: Cardinal; AState: Cardinal);
begin
  inherited KeyUp(AKeySym, AState);
  if Assigned(FOnKey) then
    FOnKey(Pointer(Self), AKeySym, 0, FWindowUserData);
end;

procedure TFtWindow.SetPosition(NewX, NewY: Integer);
begin
  X := NewX;
  Y := NewY;
end;

procedure TFtWindow.GetPosition(out OutX, OutY: Integer);
begin
  OutX := X;
  OutY := Y;
end;

function TFtWindow.ClientToScreen(AX, AY: Integer): TPoint;
begin
  Result.X := X + AX;
  Result.Y := Y + AY;
end;

function TFtWindow.ScreenToClient(AX, AY: Integer): TPoint;
begin
  Result.X := AX - X;
  Result.Y := AY - Y;
end;

procedure TFtWindow.SetTitle(const ATitle: string);
begin
  FTitle := ATitle;
end;

procedure TFtWindow.SetWindowClass(const AValue: string);
begin
  FWindowClass := AValue;
end;

procedure TFtWindow.SetBorderless(ABorderless: Boolean);
begin
  FBorderless := ABorderless;
end;

procedure TFtWindow.SetSkipTaskbar(ASkip: Boolean);
begin
  FSkipTaskbar := ASkip;
end;

procedure TFtWindow.SetWindowType(AType: TFtWindowType);
begin
  FWindowType := AType;
end;

procedure TFtWindow.SetStrutPartial(ALeft, ARight, ATop, ABottom: Cardinal;
                                    ALeftStartY, ALeftEndY, ARightStartY, ARightEndY,
                                    ATopStartX, ATopEndX, ABottomStartX, ABottomEndX: Cardinal);
begin
  // Platform backend overrides this
end;

procedure TFtWindow.SetIsModal(AValue: Boolean);
begin
  FIsModal := AValue;
end;

procedure TFtWindow.SetWindowOpacity(AOpacity: Double);
begin
  if AOpacity < 0.0 then AOpacity := 0.0;
  if AOpacity > 1.0 then AOpacity := 1.0;
  if FWindowOpacity <> AOpacity then
  begin
    FWindowOpacity := AOpacity;
    Invalidate();
  end;
end;

procedure TFtWindow.SetOpacity(AValue: Double);
begin
  inherited SetOpacity(AValue);
  SetWindowOpacity(AValue);
end;

procedure TFtWindow.SetBackgroundOpacity(AValue: Double);
begin
  if AValue < 0.0 then AValue := 0.0;
  if AValue > 1.0 then AValue := 1.0;
  if FBackgroundOpacity <> AValue then
  begin
    FBackgroundOpacity := AValue;
    Invalidate();
  end;
end;

procedure TFtWindow.SetBackgroundBlur(AValue: Boolean);
begin
  if FBackgroundBlur <> AValue then
  begin
    FBackgroundBlur := AValue;
    Invalidate();
  end;
end;

procedure TFtWindow.SetExtendedClientArea(AValue: Boolean);
begin
  FExtendedClientArea := AValue;
end;

procedure TFtWindow.BeginWindowMove(const ARootX, ARootY: Integer);
begin
  // Handled by platform backend
end;

procedure TFtWindow.BeginWindowResize(const ARootX, ARootY: Integer; const ADirection: Integer);
begin
  // Handled by platform backend
end;

function TFtWindow.BeginDragUris(const AUris: string; AAllowedActions: Integer): Integer;
begin
  Result := 0;
end;

procedure TFtWindow.OnWindowControlsInsetChanged();
begin
  if Assigned(FOnControlsInsetChanged) then
    FOnControlsInsetChanged(Self, FWindowControlsInset);
  if Assigned(FOnControlsInsetCallback) then
    FOnControlsInsetCallback(Self, FWindowControlsInset.Left, FWindowControlsInset.Right,
                             FWindowControlsInset.Top, FWindowControlsInset.Bottom,
                             FOnControlsInsetUserData);
  Invalidate();
end;

procedure TFtWindow.BringToFront();
begin
  GActiveWindow := Self;
end;

procedure TFtWindow.UpdateCursor();
begin
end;

procedure TFtWindow.ClaimClipboard();
begin
end;

procedure TFtWindow.ClaimPrimarySelection(const AText: string);
begin
end;

procedure TFtWindow.ClearPrimarySelection();
begin
end;

function TFtWindow.FetchClipboardText(): string;
begin
  Result := gClipboardText;
end;

function TFtWindow.FetchPrimarySelectionText(): string;
begin
  Result := gPrimarySelectionText;
end;

procedure TFtWindow.GrabInput();
begin
end;

procedure TFtWindow.GrabPopupInput();
begin
  GGrabbedPopupWindow := Self;
end;

procedure TFtWindow.DismissPopup();
var
  handler: TFtPopupDismissCallback;
  data: Pointer;
begin
  // Copy first: the handler is allowed to free this window, and reading the fields
  // after that would be a use-after-free.
  handler := FOnPopupDismiss;
  data := FPopupDismissUserData;
  UngrabInput();
  if Assigned(handler) then
    handler(data);
end;

procedure TFtWindow.UngrabInput();
begin
  if GGrabbedPopupWindow = Self then
    GGrabbedPopupWindow := nil;
end;

function TFtWindow.GetNativeHandle(): Pointer;
begin
  Result := nil;
end;

procedure TFtWindow.Invalidate();

  procedure InvalidateAllCaches(AWidget: TFtWidget);
  var
    i: Integer;
  begin
    if not Assigned(AWidget) then Exit;
    AWidget.InvalidateBackdropCache();
    for i := 0 to AWidget.Children.Count - 1 do
      InvalidateAllCaches(TFtWidget(AWidget.Children[i]));
  end;

begin
  FFullRepaint := True;
  FNeedsRepaint := True;
  InvalidateAllCaches(Self);
end;

procedure TFtWindow.InvalidateRect(AX, AY, AW, AH: Integer);

  procedure CheckBlurredContainers(AWidget: TFtWidget; var x1, y1, x2, y2: Integer; var expanded: Boolean);
  var
    i: Integer;
    w: TFtWidget;
    bx1, by1, bx2, by2: Integer;
    intersects, strictlyInside: Boolean;
  begin
    if not Assigned(AWidget) or not AWidget.Visible then Exit;
    if AWidget.HasBackdropBlur() then
    begin
      bx1 := AWidget.X - 6;
      by1 := AWidget.Y - 6;
      bx2 := AWidget.X + AWidget.Width + 6;
      by2 := AWidget.Y + AWidget.Height + 6;
      intersects := (x1 < bx2) and (x2 > bx1) and (y1 < by2) and (y2 > by1);
      if intersects then
      begin
        strictlyInside := (x1 >= AWidget.X - 6) and (y1 >= AWidget.Y - 6) and
                          (x2 <= AWidget.X + AWidget.Width + 6) and (y2 <= AWidget.Y + AWidget.Height + 6);
        if not strictlyInside or not AWidget.IsBackdropCacheValid() then
        begin
          AWidget.InvalidateBackdropCache();
          if bx1 < x1 then begin x1 := bx1; expanded := True; end;
          if by1 < y1 then begin y1 := by1; expanded := True; end;
          if bx2 > x2 then begin x2 := bx2; expanded := True; end;
          if by2 > y2 then begin y2 := by2; expanded := True; end;
        end;
      end;
    end;
    for i := 0 to AWidget.Children.Count - 1 do
    begin
      w := TFtWidget(AWidget.Children[i]);
      CheckBlurredContainers(w, x1, y1, x2, y2, expanded);
    end;
  end;

var
  cx1, cy1, cx2, cy2: Integer;
  expanded: Boolean;
begin
  if not Visible or (Width <= 0) or (Height <= 0) then Exit;
  if (AW <= 0) or (AH <= 0) then Exit;

  cx1 := AX;
  cy1 := AY;
  cx2 := AX + AW;
  cy2 := AY + AH;
  if cx1 < 0 then cx1 := 0;
  if cy1 < 0 then cy1 := 0;
  if cx2 > Width then cx2 := Width;
  if cy2 > Height then cy2 := Height;
  if (cx2 <= cx1) or (cy2 <= cy1) then Exit;

  if FFullRepaint then
  begin
    FNeedsRepaint := True;
    Exit;
  end;

  if not FHasDirtyRect then
  begin
    FDirtyLeft := cx1;
    FDirtyTop := cy1;
    FDirtyRight := cx2;
    FDirtyBottom := cy2;
    FHasDirtyRect := True;
  end
  else
  begin
    if cx1 < FDirtyLeft then FDirtyLeft := cx1;
    if cy1 < FDirtyTop then FDirtyTop := cy1;
    if cx2 > FDirtyRight then FDirtyRight := cx2;
    if cy2 > FDirtyBottom then FDirtyBottom := cy2;
  end;

  repeat
    expanded := False;
    CheckBlurredContainers(Self, FDirtyLeft, FDirtyTop, FDirtyRight, FDirtyBottom, expanded);
  until not expanded;

  if FDirtyLeft < 0 then FDirtyLeft := 0;
  if FDirtyTop < 0 then FDirtyTop := 0;
  if FDirtyRight > Width then FDirtyRight := Width;
  if FDirtyBottom > Height then FDirtyBottom := Height;

  FNeedsRepaint := True;
end;

procedure TFtWindow.WidgetDestroyed(AWidget: TFtWidget);
begin
  if FHoverWidget = AWidget then
    FHoverWidget := nil;
  if FPressedWidget = AWidget then
    FPressedWidget := nil;
  if FFocusedWidget = AWidget then
    FFocusedWidget := nil;
  if FMainMenu = AWidget then
    FMainMenu := nil;
  if FActivePopup = AWidget then
    FActivePopup := nil;
  if FRootLayout = AWidget then
    FRootLayout := nil;
  UpdateCursor();
  inherited WidgetDestroyed(AWidget);
end;

procedure TFtWindow.RequestFocus(AWidget: TFtWidget);
begin
  SetFocusedWidget(AWidget);
end;

procedure TFtWindow.SetFocusedWidget(AWidget: TFtWidget);
begin
  if AWidget = FFocusedWidget then Exit;
  if Assigned(FFocusedWidget) then
    FFocusedWidget.LostFocus();
  if Assigned(AWidget) and AWidget.CanFocus() then
  begin
    FFocusedWidget := AWidget;
    FFocusedWidget.GotFocus();
  end
  else
    FFocusedWidget := nil;
end;

procedure TFtWindow.FocusNext(ABackward: Boolean = False);

  procedure CollectFocusable(AWidget: TFtWidget; AList: TFPList);
  var
    i: Integer;
    child: TFtWidget;
  begin
    if not AWidget.Visible then Exit;
    if AWidget.CanFocus() then
      AList.Add(AWidget);
    for i := 0 to AWidget.Children.Count - 1 do
    begin
      child := TFtWidget(AWidget.Children[i]);
      CollectFocusable(child, AList);
    end;
  end;

var
  list: TFPList;
  idx, nextIdx, cnt: Integer;
begin
  list := TFPList.Create();
  try
    CollectFocusable(Self, list);
    cnt := list.Count;
    if cnt = 0 then
    begin
      SetFocusedWidget(nil);
      Exit;
    end;

    idx := list.IndexOf(FFocusedWidget);
    if idx < 0 then
    begin
      if ABackward then
        nextIdx := cnt - 1
      else
        nextIdx := 0;
    end
    else
    begin
      if ABackward then
        nextIdx := (idx - 1 + cnt) mod cnt
      else
        nextIdx := (idx + 1) mod cnt;
    end;

    SetFocusedWidget(TFtWidget(list[nextIdx]));
  finally
    list.Free();
  end;
end;

procedure TFtWindow.SetActivePopup(APopup: TFtWidget);
begin
  FActivePopup := APopup;
end;

procedure TFtWindow.ClearActivePopup();
begin
  FActivePopup := nil;
end;

function FtCreateWindow(W, H: Integer; const Title: string = ''; AType: TFtWindowType = ftwtNormal): TFtWindow;
begin
  if Assigned(GDefaultWindowClass) then
    Result := GDefaultWindowClass.Create(W, H, Title)
  else
    Result := TFtWindow.Create(W, H, Title);
  if AType <> ftwtNormal then
    Result.WindowType := AType;
end;

procedure FtRegisterWindowClass(AClass: TFtWindowClass);
begin
  GDefaultWindowClass := AClass;
end;

function FtGetActiveWindow(): TFtWindow;
begin
  Result := GActiveWindow;
end;

procedure FtSetActiveWindow(AWindow: TFtWindow);
begin
  GActiveWindow := AWindow;
end;

procedure FtSetClipboardText(const AText: string);
begin
  gClipboardText := AText;
  if Assigned(GActiveWindow) then
    GActiveWindow.ClaimClipboard();
end;

function FtGetClipboardText(): string;
begin
  if Assigned(GActiveWindow) then
    Result := GActiveWindow.FetchClipboardText()
  else
    Result := gClipboardText;
end;

procedure FtClaimPrimarySelection(const AText: string);
begin
  gPrimarySelectionText := AText;
  if Assigned(GActiveWindow) then
    GActiveWindow.ClaimPrimarySelection(AText);
end;

procedure FtClearPrimarySelection();
begin
  gPrimarySelectionText := '';
  if Assigned(GActiveWindow) then
    GActiveWindow.ClearPrimarySelection();
end;

procedure FtSetSelectionLostHandler(AHandler: TFtSelectionLostHandler);
begin
  gOnPrimarySelectionLost := AHandler;
end;

procedure FtGrabMenuInput(AWindow: TFtWindow);
begin
  if Assigned(AWindow) then
    AWindow.GrabInput();
end;

procedure FtUngrabMenuInput(AWindow: TFtWindow);
begin
  if Assigned(AWindow) then
    AWindow.UngrabInput();
end;

initialization
  GBroadcaster := TFtWindowBroadcaster.Create();
  FtThemeManager().OnThemeChange := @GBroadcaster.HandleThemeChanged;
  FtGetStyleSheet().OnChange := @GBroadcaster.HandleStyleSheetChanged;

finalization
  if Assigned(GBroadcaster) then
    FreeAndNil(GBroadcaster);
  if Assigned(GWindows) then
    FreeAndNil(GWindows);

end.
