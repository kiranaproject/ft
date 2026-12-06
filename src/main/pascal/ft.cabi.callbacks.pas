unit Ft.Cabi.Callbacks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ctypes,
  Floria.XCB,
  Floria.Toolkit.Types,
  Floria.Toolkit.Canvas,
  Floria.Toolkit.Widget,
  Floria.Toolkit.Window,
  Floria.Toolkit.Widget.Menus,
  Floria.Toolkit.Widget.TreeViews,
  Floria.Toolkit.Widget.UrlBars;

type
  { C-ABI function pointer types matching include/ft.h }
  TFtClickCallback = procedure(Sender: Pointer; UserData: Pointer); cdecl;
  TFtHoverCallback = procedure(Sender: Pointer; Hovered: cint32; UserData: Pointer); cdecl;
  TFtPressCallback = procedure(Sender: Pointer; Pressed: cint32; UserData: Pointer); cdecl;
  TFtToggleCallback = procedure(Sender: Pointer; Toggled: cint32; UserData: Pointer); cdecl;
  TFtButtonPaintCallback = procedure(Sender: Pointer; Canvas: Pointer; X, Y, W, H: Double; State: cint32; UserData: Pointer); cdecl;

  TFtDestroyCallback = procedure(widget: Pointer; user_data: Pointer); cdecl;

  TFtWindowGLDrawCallback = procedure(window: Pointer; width, height: cint32; user_data: Pointer); cdecl;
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
  TFtPopupDismissCallback = procedure(AUserData: Pointer); cdecl;

  TFtSwitchCallback = procedure(Sender: Pointer; Checked: cint32; UserData: Pointer); cdecl;
  TFtSwitchHoverCallback = procedure(Sender: Pointer; Hovered: cint32; UserData: Pointer); cdecl;
  TFtTextInputChangeCallback = procedure(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;
  TFtTextInputSubmitCallback = procedure(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;
  TFtTextAreaChangeCallback = procedure(Sender: Pointer; Text: PChar; UserData: Pointer); cdecl;
  TFtPathBarNavigateCallback = procedure(Sender: Pointer; const APath: PChar; UserData: Pointer); cdecl;
  TFtPathBarModeChangeCallback = procedure(Sender: Pointer; AMode: cint32; UserData: Pointer); cdecl;
  TFtUrlBarSubmitCallback = procedure(Sender: Pointer; const AUrl: PChar; UserData: Pointer); cdecl;
  TFtUrlBarSecurityClickCallback = procedure(Sender: Pointer; ASecurityState: cint32; UserData: Pointer); cdecl;
  TFtUrlBarBookmarkClickCallback = procedure(Sender: Pointer; ABookmarked: cint32; UserData: Pointer); cdecl;
  TFtUrlBarActionClickCallback = procedure(Sender: Pointer; AActionId: cint32; UserData: Pointer); cdecl;
  TFtScrollCallback = procedure(Sender: Pointer; Value: Double; UserData: Pointer); cdecl;

  TFtCheckCallback = procedure(Sender: Pointer; Checked: cint32; UserData: Pointer); cdecl;
  TFtRadioCallback = procedure(Sender: Pointer; Checked: cint32; UserData: Pointer); cdecl;
  TFtComboChangeCallback = procedure(Sender: Pointer; SelectedIndex: cint32; Text: PChar; UserData: Pointer); cdecl;
  TFtSegmentSelectCallback = procedure(Sender: Pointer; SelectedIndex: cint32; Text: PChar; UserData: Pointer); cdecl;
  TFtSliderChangeCallback = procedure(Sender: Pointer; Value: Double; UserData: Pointer); cdecl;
  TFtMenuCallback = procedure(MenuItem: Pointer; UserData: Pointer); cdecl;

  TFtTabClickCallback = procedure(Sender: Pointer; NewIndex, OldIndex: Integer; UserData: Pointer); cdecl;
  TFtTabCloseCallback = procedure(Sender: Pointer; TabIndex: Integer; CanClose: PInteger; UserData: Pointer); cdecl;
  TFtSplitterPositionCallback = procedure(Sender: Pointer; Position: Double; UserData: Pointer); cdecl;
  TFtNodeSelectCallback = procedure(Sender: Pointer; Node: Pointer; UserData: Pointer); cdecl;

  TFtTableColumnClickCallback = procedure(Sender: Pointer; ColumnIndex: Integer; UserData: Pointer); cdecl;
  TFtTableSelectCallback = procedure(Sender: Pointer; RowIndex: Integer; UserData: Pointer); cdecl;
  TFtTableColumnResizeCallback = procedure(Sender: Pointer; ColumnIndex: Integer; NewWidth: Double; UserData: Pointer); cdecl;
  TFtTableActivateCallback = procedure(Sender: Pointer; RowIndex: Integer; UserData: Pointer); cdecl;
  TFtTableStartDragCallback = procedure(Sender: Pointer; RowIndex, AX, AY: Integer; UserData: Pointer); cdecl;
  TFtTableDrawHeaderCallback = function(Sender: Pointer; Canvas: Pointer; ColumnIndex: Integer;
    AX, AY, AW, AH: Double; ASortOrder: Integer; UserData: Pointer): Integer; cdecl;
  TFtTableDrawCellCallback = function(Sender: Pointer; Canvas: Pointer; RowIndex, ColumnIndex: Integer;
    AX, AY, AW, AH: Double; ASelected, AHovered: Integer; UserData: Pointer): Integer; cdecl;

  TFtIconSelectCallback = procedure(Sender: Pointer; ItemIndex: Integer; UserData: Pointer); cdecl;
  TFtIconActivateCallback = procedure(Sender: Pointer; ItemIndex: Integer; UserData: Pointer); cdecl;
  TFtIconContextMenuCallback = procedure(Sender: Pointer; ItemIndex: Integer; ScreenX, ScreenY: Integer; UserData: Pointer); cdecl;
  TFtIconStartDragCallback = procedure(Sender: Pointer; ItemIndex, AX, AY: Integer; UserData: Pointer); cdecl;

  TFtDrawingPaintCallback = procedure(Sender: TFtWidget; Canvas: TFtCanvas; UserData: Pointer); cdecl;
  TFtDrawingMouseEvent = procedure(Sender: TFtWidget; X, Y: Integer; Button: Integer; UserData: Pointer); cdecl;
  TFtDrawingMouseMoveEvent = procedure(Sender: TFtWidget; X, Y: Integer; UserData: Pointer); cdecl;
  TFtDrawingWheelEvent = procedure(Sender: TFtWidget; X, Y: Integer; DeltaX, DeltaY: Integer; UserData: Pointer); cdecl;
  TFtDrawingKeyEvent = procedure(Sender: TFtWidget; KeySym: Cardinal; State: Cardinal; UserData: Pointer); cdecl;
  TFtDrawingResizeEvent = procedure(Sender: TFtWidget; NewWidth, NewHeight: Integer; UserData: Pointer); cdecl;
  TFtRulerGuideEvent = procedure(Sender: TFtWidget; WorldPos: Double; UserData: Pointer); cdecl;
  TFtScrubberChangeEvent = procedure(Sender: TFtWidget; NewValue: Double; UserData: Pointer); cdecl;

  TFtEventFilterFunc = function(Event: Pxcb_generic_event_t): cint32; cdecl;
  TFtTickCallback = procedure(UserData: Pointer); cdecl;

  TCabiWidgetRelay = class;

  TCabiMenuItemRelay = class
  public
    Item: TFtMenuItem;
    ClickCb: TFtMenuCallback;
    ClickUd: Pointer;
    procedure HandleClick(Sender: TObject);
  end;

  { Per-widget trampoline storing C callbacks and UserData, freed automatically on widget destroy }
  TCabiWidgetRelay = class
  public
    Widget: TFtWidget;
    MenuRelays: TFPList;

    DestroyCb: TFtDestroyCallback;
    DestroyUd: Pointer;

    ClickCb: TFtClickCallback;
    ClickUd: Pointer;
    HoverCb: TFtHoverCallback;
    HoverUd: Pointer;
    PressCb: TFtPressCallback;
    PressUd: Pointer;
    ToggleCb: TFtToggleCallback;
    ToggleUd: Pointer;
    PaintIconCb: TFtButtonPaintCallback;
    PaintIconUd: Pointer;
    PaintCb: TFtButtonPaintCallback;
    PaintUd: Pointer;

    WinGLDrawCb: TFtWindowGLDrawCallback;
    WinGLDrawUd: Pointer;
    WinMouseDownCb: TFtWindowMouseCallback;
    WinMouseDownUd: Pointer;
    WinMouseUpCb: TFtWindowMouseCallback;
    WinMouseUpUd: Pointer;
    WinMouseMoveCb: TFtWindowMouseMoveCallback;
    WinMouseMoveUd: Pointer;
    WinKeyCb: TFtWindowKeyCallback;
    WinKeyUd: Pointer;
    WinResizeCb: TFtWindowResizeCallback;
    WinResizeUd: Pointer;
    WinCloseCb: TFtWindowCloseCallback;
    WinCloseUd: Pointer;
    WinControlsInsetCb: TFtWindowControlsInsetCallback;
    WinControlsInsetUd: Pointer;
    WinDropEnterCb: TFtWindowDropEnterCallback;
    WinDropEnterUd: Pointer;
    WinDropOverCb: TFtWindowDropOverCallback;
    WinDropOverUd: Pointer;
    WinDropLeaveCb: TFtWindowDropLeaveCallback;
    WinDropLeaveUd: Pointer;
    WinDropDataCb: TFtWindowDropDataCallback;
    WinDropDataUd: Pointer;
    PopupDismissCb: TFtPopupDismissCallback;
    PopupDismissUd: Pointer;

    SwitchChangeCb: TFtSwitchCallback;
    SwitchChangeUd: Pointer;
    SwitchHoverCb: TFtSwitchHoverCallback;
    SwitchHoverUd: Pointer;

    TextChangeCb: TFtTextInputChangeCallback;
    TextChangeUd: Pointer;
    TextSubmitCb: TFtTextInputSubmitCallback;
    TextSubmitUd: Pointer;
    TextAreaChangeCb: TFtTextAreaChangeCallback;
    TextAreaChangeUd: Pointer;

    PathNavigateCb: TFtPathBarNavigateCallback;
    PathNavigateUd: Pointer;
    PathModeCb: TFtPathBarModeChangeCallback;
    PathModeUd: Pointer;

    UrlSubmitCb: TFtUrlBarSubmitCallback;
    UrlSubmitUd: Pointer;
    UrlSecurityCb: TFtUrlBarSecurityClickCallback;
    UrlSecurityUd: Pointer;
    UrlBookmarkCb: TFtUrlBarBookmarkClickCallback;
    UrlBookmarkUd: Pointer;
    UrlActionCb: TFtUrlBarActionClickCallback;
    UrlActionUd: Pointer;

    ScrollCb: TFtScrollCallback;
    ScrollUd: Pointer;

    CheckCb: TFtCheckCallback;
    CheckUd: Pointer;
    RadioCb: TFtRadioCallback;
    RadioUd: Pointer;
    ComboChangeCb: TFtComboChangeCallback;
    ComboChangeUd: Pointer;
    SegmentSelectCb: TFtSegmentSelectCallback;
    SegmentSelectUd: Pointer;
    SliderChangeCb: TFtSliderChangeCallback;
    SliderChangeUd: Pointer;

    TabChangeCb: TFtTabClickCallback;
    TabChangeUd: Pointer;
    TabCloseCb: TFtTabCloseCallback;
    TabCloseUd: Pointer;
    SplitterPosCb: TFtSplitterPositionCallback;
    SplitterPosUd: Pointer;
    TreeSelectCb: TFtNodeSelectCallback;
    TreeSelectUd: Pointer;

    TableSelectCb: TFtTableSelectCallback;
    TableSelectUd: Pointer;
    TableActivateCb: TFtTableActivateCallback;
    TableActivateUd: Pointer;
    TableColClickCb: TFtTableColumnClickCallback;
    TableColClickUd: Pointer;
    TableColResizeCb: TFtTableColumnResizeCallback;
    TableColResizeUd: Pointer;
    TableDrawHeaderCb: TFtTableDrawHeaderCallback;
    TableDrawHeaderUd: Pointer;
    TableDrawCellCb: TFtTableDrawCellCallback;
    TableDrawCellUd: Pointer;
    TableStartDragCb: TFtTableStartDragCallback;
    TableStartDragUd: Pointer;

    IconSelectCb: TFtIconSelectCallback;
    IconSelectUd: Pointer;
    IconActivateCb: TFtIconActivateCallback;
    IconActivateUd: Pointer;
    IconContextMenuCb: TFtIconContextMenuCallback;
    IconContextMenuUd: Pointer;
    IconStartDragCb: TFtIconStartDragCallback;
    IconStartDragUd: Pointer;

    DrawPaintCb: TFtDrawingPaintCallback;
    DrawPaintUd: Pointer;
    DrawMouseDownCb: TFtDrawingMouseEvent;
    DrawMouseDownUd: Pointer;
    DrawMouseUpCb: TFtDrawingMouseEvent;
    DrawMouseUpUd: Pointer;
    DrawMouseMoveCb: TFtDrawingMouseMoveEvent;
    DrawMouseMoveUd: Pointer;
    DrawWheelCb: TFtDrawingWheelEvent;
    DrawWheelUd: Pointer;
    DrawEnterCb: TFtDrawingMouseMoveEvent;
    DrawEnterUd: Pointer;
    DrawLeaveCb: TFtDrawingMouseMoveEvent;
    DrawLeaveUd: Pointer;
    DrawKeyDownCb: TFtDrawingKeyEvent;
    DrawKeyDownUd: Pointer;
    DrawKeyUpCb: TFtDrawingKeyEvent;
    DrawKeyUpUd: Pointer;
    DrawResizeCb: TFtDrawingResizeEvent;
    DrawResizeUd: Pointer;

    RulerGuideCb: TFtRulerGuideEvent;
    RulerGuideUd: Pointer;
    ScrubberChangeCb: TFtScrubberChangeEvent;
    ScrubberChangeUd: Pointer;

    constructor Create(AWidget: TFtWidget);
    destructor Destroy(); override;

    procedure ClearMenuRelays();
    procedure BindMenuItem(AItem: TFtMenuItem; ACb: TFtMenuCallback; AUd: Pointer);

    procedure HandleWidgetDestroy(Sender: TObject);
    procedure HandleClick(Sender: TObject);
    procedure HandleHover(Sender: TObject; AHovered: Boolean);
    procedure HandlePress(Sender: TObject; APressed: Boolean);
    procedure HandleToggle(Sender: TObject; AToggled: Boolean);
    procedure HandlePaintIcon(Sender: TObject; ACanvas: TFtCanvas; AX, AY, AW, AH: Double; AState: TFtButtonState);
    procedure HandlePaint(Sender: TObject; ACanvas: TFtCanvas; AX, AY, AW, AH: Double; AState: TFtButtonState);

    procedure HandleWinGLDraw(Sender: TObject; AWidth, AHeight: Integer);
    procedure HandleWinMouseDown(Sender: TObject; AX, AY, AButton: Integer);
    procedure HandleWinMouseUp(Sender: TObject; AX, AY, AButton: Integer);
    procedure HandleWinMouseMove(Sender: TObject; AX, AY: Integer);
    procedure HandleWinKey(Sender: TObject; AKeySym: Cardinal; AIsDown: Boolean);
    procedure HandleWinResize(Sender: TObject; ANewWidth, ANewHeight: Integer);
    function  HandleWinClose(Sender: TObject): Boolean;
    procedure HandleWinControlsInset(Sender: TObject; const AInset: TFtWindowControlsInset);
    function  HandleWinDropEnter(Sender: TObject; AX, AY: Integer; const AMimeTypes: string; AActions: Integer): TFtDropAction;
    function  HandleWinDropOver(Sender: TObject; AX, AY: Integer; AState: Cardinal; APreferredAction: TFtDropAction): TFtDropAction;
    procedure HandleWinDropLeave(Sender: TObject);
    function  HandleWinDropData(Sender: TObject; AX, AY: Integer; AAction: TFtDropAction; AState: Cardinal; const AMimeType, AData: string): Boolean;
    procedure HandlePopupDismiss(Sender: TObject);

    procedure HandleSwitchChange(Sender: TObject; AChecked: Boolean);
    procedure HandleSwitchHover(Sender: TObject; AHovered: Boolean);
    procedure HandleTextChange(Sender: TObject; const AText: string);
    procedure HandleTextSubmit(Sender: TObject; const AText: string);
    procedure HandleTextAreaChange(Sender: TObject; const AText: string);
    procedure HandlePathNavigate(Sender: TObject; const APath: string);
    procedure HandlePathModeChange(Sender: TObject; AMode: TFtPathBarMode);
    procedure HandleUrlSubmit(Sender: TObject; const AUrl: string);
    procedure HandleUrlSecurityClick(Sender: TObject; ASecurityState: TFtUrlSecurityState);
    procedure HandleUrlBookmarkClick(Sender: TObject; ABookmarked: Boolean);
    procedure HandleUrlActionClick(Sender: TObject; AActionId: TFtUrlActionId);
    procedure HandleScroll(Sender: TObject; AValue: Double);

    procedure HandleCheckChange(Sender: TObject; AChecked: Boolean);
    procedure HandleRadioChange(Sender: TObject; AChecked: Boolean);
    procedure HandleComboChange(Sender: TObject; ASelectedIndex: Integer; const AText: string);
    procedure HandleSegmentSelect(Sender: TObject; ASelectedIndex: Integer; const AText: string);
    procedure HandleSliderChange(Sender: TObject; AValue: Double);

    procedure HandleTabChange(Sender: TObject; ANewIndex, AOldIndex: Integer);
    procedure HandleTabClose(Sender: TObject; ATabIndex: Integer; var ACanClose: Boolean);
    procedure HandleSplitterPos(Sender: TObject; APosition: Double);
    procedure HandleTreeSelect(Sender: TObject; ANode: TFtTreeNode);

    procedure HandleTableSelect(Sender: TObject; ARowIndex: Integer);
    procedure HandleTableActivate(Sender: TObject; ARowIndex: Integer);
    procedure HandleTableColClick(Sender: TObject; AColumnIndex: Integer);
    procedure HandleTableColResize(Sender: TObject; AColumnIndex: Integer; ANewWidth: Double);
    function  HandleTableDrawHeader(Sender: TObject; ACanvas: TFtCanvas; AColumnIndex: Integer; AX, AY, AW, AH: Double; ASortOrder: TFtSortOrder): Boolean;
    function  HandleTableDrawCell(Sender: TObject; ACanvas: TFtCanvas; ARowIndex, AColumnIndex: Integer; AX, AY, AW, AH: Double; ASelected, AHovered: Boolean): Boolean;
    procedure HandleTableStartDrag(Sender: TObject; ARowIndex, AX, AY: Integer);

    procedure HandleIconSelect(Sender: TObject; AItemIndex: Integer);
    procedure HandleIconActivate(Sender: TObject; AItemIndex: Integer);
    procedure HandleIconContextMenu(Sender: TObject; AItemIndex, AScreenX, AScreenY: Integer);
    procedure HandleIconStartDrag(Sender: TObject; AItemIndex, AX, AY: Integer);

    procedure HandleDrawPaint(Sender: TObject; ACanvas: TFtCanvas);
    procedure HandleDrawMouseDown(Sender: TObject; AX, AY, AButton: Integer);
    procedure HandleDrawMouseUp(Sender: TObject; AX, AY, AButton: Integer);
    procedure HandleDrawMouseMove(Sender: TObject; AX, AY: Integer);
    procedure HandleDrawWheel(Sender: TObject; AX, AY, ADeltaX, ADeltaY: Integer);
    procedure HandleDrawEnter(Sender: TObject; AX, AY: Integer);
    procedure HandleDrawLeave(Sender: TObject; AX, AY: Integer);
    procedure HandleDrawKeyDown(Sender: TObject; AKeySym, AState: Cardinal);
    procedure HandleDrawKeyUp(Sender: TObject; AKeySym, AState: Cardinal);
    procedure HandleDrawResize(Sender: TObject; ANewWidth, ANewHeight: Integer);

    procedure HandleRulerGuide(Sender: TObject; AWorldPos: Double);
    procedure HandleScrubberChange(Sender: TObject; ANewValue: Double);
  end;

function CabiRelayFor(AWidget: TFtWidget): TCabiWidgetRelay;
procedure CabiBindMenuItem(AMenuItem: TFtMenuItem; ACb: TFtMenuCallback; AUd: Pointer);

procedure CabiSetTickCallback(ACb: TFtTickCallback; AUd: Pointer);
procedure CabiSetTimer(AIntervalMs: Integer; ACb: TFtTickCallback; AUd: Pointer);
procedure CabiRegisterEventFilter(AFilter: TFtEventFilterFunc);

implementation

uses
  Contnrs,
  Floria.Toolkit.Backend.X11;

type
  TCabiGlobalTimerRelay = class
  public
    Cb: TFtTickCallback;
    Ud: Pointer;
    procedure HandleTick(Sender: TObject);
  end;

  TCabiEventFilterRelay = class
  public
    Cb: TFtEventFilterFunc;
    function HandleFilter(AEvent: Pxcb_generic_event_t): Boolean;
  end;

var
  GRelayMap: TFPObjectHashTable = nil;
  GStandaloneMenuRelays: TFPList = nil;
  GTickRelay: TCabiGlobalTimerRelay = nil;
  GTimerRelay: TCabiGlobalTimerRelay = nil;
  GEventFilterRelay: TCabiEventFilterRelay = nil;

function PtrKey(P: Pointer): string; inline;
begin
  Result := IntToHex(PtrUInt(P), SizeOf(Pointer) * 2);
end;

function EnsureRelayMap(): TFPObjectHashTable;
begin
  if not Assigned(GRelayMap) then
    GRelayMap := TFPObjectHashTable.Create(False);
  Result := GRelayMap;
end;

function CabiRelayFor(AWidget: TFtWidget): TCabiWidgetRelay;
var
  k: string;
  map: TFPObjectHashTable;
begin
  if not Assigned(AWidget) then
  begin
    Result := nil;
    Exit;
  end;
  map := EnsureRelayMap();
  k := PtrKey(Pointer(AWidget));
  Result := TCabiWidgetRelay(map.Items[k]);
  if not Assigned(Result) then
  begin
    Result := TCabiWidgetRelay.Create(AWidget);
    map.Add(k, Result);
    AWidget.OnDestroy := @Result.HandleWidgetDestroy;
  end;
end;

procedure CabiBindMenuItem(AMenuItem: TFtMenuItem; ACb: TFtMenuCallback; AUd: Pointer);
var
  relay: TCabiWidgetRelay;
  mrelay: TCabiMenuItemRelay;
  i: Integer;
begin
  if not Assigned(AMenuItem) then Exit;
  if Assigned(AMenuItem.ParentMenu) then
  begin
    relay := CabiRelayFor(AMenuItem.ParentMenu);
    relay.BindMenuItem(AMenuItem, ACb, AUd);
    Exit;
  end;
  if not Assigned(GStandaloneMenuRelays) then
    GStandaloneMenuRelays := TFPList.Create();
  mrelay := nil;
  for i := 0 to GStandaloneMenuRelays.Count - 1 do
    if TCabiMenuItemRelay(GStandaloneMenuRelays[i]).Item = AMenuItem then
    begin
      mrelay := TCabiMenuItemRelay(GStandaloneMenuRelays[i]);
      Break;
    end;
  if not Assigned(mrelay) then
  begin
    mrelay := TCabiMenuItemRelay.Create();
    mrelay.Item := AMenuItem;
    GStandaloneMenuRelays.Add(mrelay);
  end;
  mrelay.ClickCb := ACb;
  mrelay.ClickUd := AUd;
  if Assigned(ACb) then
    AMenuItem.OnClick := @mrelay.HandleClick
  else
    AMenuItem.OnClick := nil;
end;

function TCabiEventFilterRelay.HandleFilter(AEvent: Pxcb_generic_event_t): Boolean;
begin
  if Assigned(Cb) then
    Result := (Cb(AEvent) <> 0)
  else
    Result := False;
end;

procedure CabiSetTickCallback(ACb: TFtTickCallback; AUd: Pointer);
begin
  if not Assigned(GTickRelay) then
    GTickRelay := TCabiGlobalTimerRelay.Create();
  GTickRelay.Cb := ACb;
  GTickRelay.Ud := AUd;
  if Assigned(ACb) then
    FtSetTickCallback(@GTickRelay.HandleTick)
  else
    FtSetTickCallback(TFtTickEvent(nil));
end;

procedure CabiSetTimer(AIntervalMs: Integer; ACb: TFtTickCallback; AUd: Pointer);
begin
  if not Assigned(GTimerRelay) then
    GTimerRelay := TCabiGlobalTimerRelay.Create();
  GTimerRelay.Cb := ACb;
  GTimerRelay.Ud := AUd;
  if Assigned(ACb) then
    FtSetTimer(AIntervalMs, @GTimerRelay.HandleTick)
  else
    FtSetTimer(AIntervalMs, TFtTickEvent(nil));
end;

procedure CabiRegisterEventFilter(AFilter: TFtEventFilterFunc);
begin
  if not Assigned(GEventFilterRelay) then
    GEventFilterRelay := TCabiEventFilterRelay.Create();
  GEventFilterRelay.Cb := AFilter;
  if Assigned(AFilter) then
    FtRegisterEventFilter(@GEventFilterRelay.HandleFilter)
  else
    FtRegisterEventFilter(TFtEventFilterEvent(nil));
end;

procedure TCabiGlobalTimerRelay.HandleTick(Sender: TObject);
begin
  if Assigned(Cb) then
    Cb(Ud);
end;

procedure TCabiMenuItemRelay.HandleClick(Sender: TObject);
begin
  if Assigned(ClickCb) then
    ClickCb(Pointer(Item), ClickUd);
end;

constructor TCabiWidgetRelay.Create(AWidget: TFtWidget);
begin
  inherited Create();
  Widget := AWidget;
  MenuRelays := nil;
end;

destructor TCabiWidgetRelay.Destroy();
begin
  ClearMenuRelays();
  FreeAndNil(MenuRelays);
  inherited Destroy();
end;

procedure TCabiWidgetRelay.ClearMenuRelays();
var
  i: Integer;
begin
  if not Assigned(MenuRelays) then Exit;
  for i := 0 to MenuRelays.Count - 1 do
    TObject(MenuRelays[i]).Free();
  MenuRelays.Clear();
end;

procedure TCabiWidgetRelay.BindMenuItem(AItem: TFtMenuItem; ACb: TFtMenuCallback; AUd: Pointer);
var
  i: Integer;
  r: TCabiMenuItemRelay;
begin
  if not Assigned(AItem) then Exit;
  if not Assigned(MenuRelays) then
    MenuRelays := TFPList.Create();
  r := nil;
  for i := 0 to MenuRelays.Count - 1 do
    if TCabiMenuItemRelay(MenuRelays[i]).Item = AItem then
    begin
      r := TCabiMenuItemRelay(MenuRelays[i]);
      Break;
    end;
  if not Assigned(r) then
  begin
    r := TCabiMenuItemRelay.Create();
    r.Item := AItem;
    MenuRelays.Add(r);
  end;
  r.ClickCb := ACb;
  r.ClickUd := AUd;
  if Assigned(ACb) then
    AItem.OnClick := @r.HandleClick
  else
    AItem.OnClick := nil;
end;

procedure TCabiWidgetRelay.HandleWidgetDestroy(Sender: TObject);
var
  cb: TFtDestroyCallback;
  ud: Pointer;
begin
  cb := DestroyCb;
  ud := DestroyUd;
  if Assigned(GRelayMap) then
    GRelayMap.Delete(PtrKey(Pointer(Widget)));
  if Assigned(cb) then
    cb(Pointer(Widget), ud);
  Free();
end;

procedure TCabiWidgetRelay.HandleClick(Sender: TObject);
begin
  if Assigned(ClickCb) then
    ClickCb(Pointer(Widget), ClickUd);
end;

procedure TCabiWidgetRelay.HandleHover(Sender: TObject; AHovered: Boolean);
begin
  if Assigned(HoverCb) then
    HoverCb(Pointer(Widget), Ord(AHovered), HoverUd);
end;

procedure TCabiWidgetRelay.HandlePress(Sender: TObject; APressed: Boolean);
begin
  if Assigned(PressCb) then
    PressCb(Pointer(Widget), Ord(APressed), PressUd);
end;

procedure TCabiWidgetRelay.HandleToggle(Sender: TObject; AToggled: Boolean);
begin
  if Assigned(ToggleCb) then
    ToggleCb(Pointer(Widget), Ord(AToggled), ToggleUd);
end;

procedure TCabiWidgetRelay.HandlePaintIcon(Sender: TObject; ACanvas: TFtCanvas; AX, AY, AW, AH: Double; AState: TFtButtonState);
begin
  if Assigned(PaintIconCb) then
    PaintIconCb(Pointer(Widget), Pointer(ACanvas), AX, AY, AW, AH, cint32(Ord(AState)), PaintIconUd);
end;

procedure TCabiWidgetRelay.HandlePaint(Sender: TObject; ACanvas: TFtCanvas; AX, AY, AW, AH: Double; AState: TFtButtonState);
begin
  if Assigned(PaintCb) then
    PaintCb(Pointer(Widget), Pointer(ACanvas), AX, AY, AW, AH, cint32(Ord(AState)), PaintUd);
end;

procedure TCabiWidgetRelay.HandleWinGLDraw(Sender: TObject; AWidth, AHeight: Integer);
begin
  if Assigned(WinGLDrawCb) then
    WinGLDrawCb(Pointer(Widget), cint32(AWidth), cint32(AHeight), WinGLDrawUd);
end;

procedure TCabiWidgetRelay.HandleWinMouseDown(Sender: TObject; AX, AY, AButton: Integer);
begin
  if Assigned(WinMouseDownCb) then
    WinMouseDownCb(Pointer(Widget), AX, AY, AButton, WinMouseDownUd);
end;

procedure TCabiWidgetRelay.HandleWinMouseUp(Sender: TObject; AX, AY, AButton: Integer);
begin
  if Assigned(WinMouseUpCb) then
    WinMouseUpCb(Pointer(Widget), AX, AY, AButton, WinMouseUpUd);
end;

procedure TCabiWidgetRelay.HandleWinMouseMove(Sender: TObject; AX, AY: Integer);
begin
  if Assigned(WinMouseMoveCb) then
    WinMouseMoveCb(Pointer(Widget), AX, AY, WinMouseMoveUd);
end;

procedure TCabiWidgetRelay.HandleWinKey(Sender: TObject; AKeySym: Cardinal; AIsDown: Boolean);
begin
  if Assigned(WinKeyCb) then
    WinKeyCb(Pointer(Widget), AKeySym, Ord(AIsDown), WinKeyUd);
end;

procedure TCabiWidgetRelay.HandleWinResize(Sender: TObject; ANewWidth, ANewHeight: Integer);
begin
  if Assigned(WinResizeCb) then
    WinResizeCb(Pointer(Widget), ANewWidth, ANewHeight, WinResizeUd);
end;

function TCabiWidgetRelay.HandleWinClose(Sender: TObject): Boolean;
begin
  if Assigned(WinCloseCb) then
    Result := (WinCloseCb(Pointer(Widget), WinCloseUd) <> 0)
  else
    Result := True;
end;

procedure TCabiWidgetRelay.HandleWinControlsInset(Sender: TObject; const AInset: TFtWindowControlsInset);
begin
  if Assigned(WinControlsInsetCb) then
    WinControlsInsetCb(Pointer(Widget), AInset.Left, AInset.Right, AInset.Top, AInset.Bottom, WinControlsInsetUd);
end;

function TCabiWidgetRelay.HandleWinDropEnter(Sender: TObject; AX, AY: Integer; const AMimeTypes: string; AActions: Integer): TFtDropAction;
begin
  if Assigned(WinDropEnterCb) then
    Result := TFtDropAction(WinDropEnterCb(Pointer(Widget), AX, AY, PChar(AMimeTypes), AActions, WinDropEnterUd))
  else
    Result := ftdaNone;
end;

function TCabiWidgetRelay.HandleWinDropOver(Sender: TObject; AX, AY: Integer; AState: Cardinal; APreferredAction: TFtDropAction): TFtDropAction;
begin
  if Assigned(WinDropOverCb) then
    Result := TFtDropAction(WinDropOverCb(Pointer(Widget), AX, AY, AState, Ord(APreferredAction), WinDropOverUd))
  else
    Result := ftdaNone;
end;

procedure TCabiWidgetRelay.HandleWinDropLeave(Sender: TObject);
begin
  if Assigned(WinDropLeaveCb) then
    WinDropLeaveCb(Pointer(Widget), WinDropLeaveUd);
end;

function TCabiWidgetRelay.HandleWinDropData(Sender: TObject; AX, AY: Integer; AAction: TFtDropAction; AState: Cardinal; const AMimeType, AData: string): Boolean;
begin
  if Assigned(WinDropDataCb) then
    Result := (WinDropDataCb(Pointer(Widget), AX, AY, Ord(AAction), AState, PChar(AMimeType), PChar(AData), Length(AData), WinDropDataUd) <> 0)
  else
    Result := False;
end;

procedure TCabiWidgetRelay.HandlePopupDismiss(Sender: TObject);
begin
  if Assigned(PopupDismissCb) then
    PopupDismissCb(PopupDismissUd);
end;

procedure TCabiWidgetRelay.HandleSwitchChange(Sender: TObject; AChecked: Boolean);
begin
  if Assigned(SwitchChangeCb) then
    SwitchChangeCb(Pointer(Widget), Ord(AChecked), SwitchChangeUd);
end;

procedure TCabiWidgetRelay.HandleSwitchHover(Sender: TObject; AHovered: Boolean);
begin
  if Assigned(SwitchHoverCb) then
    SwitchHoverCb(Pointer(Widget), Ord(AHovered), SwitchHoverUd);
end;

procedure TCabiWidgetRelay.HandleTextChange(Sender: TObject; const AText: string);
begin
  if Assigned(TextChangeCb) then
    TextChangeCb(Pointer(Widget), PChar(AText), TextChangeUd);
end;

procedure TCabiWidgetRelay.HandleTextSubmit(Sender: TObject; const AText: string);
begin
  if Assigned(TextSubmitCb) then
    TextSubmitCb(Pointer(Widget), PChar(AText), TextSubmitUd);
end;

procedure TCabiWidgetRelay.HandleTextAreaChange(Sender: TObject; const AText: string);
begin
  if Assigned(TextAreaChangeCb) then
    TextAreaChangeCb(Pointer(Widget), PChar(AText), TextAreaChangeUd);
end;

procedure TCabiWidgetRelay.HandlePathNavigate(Sender: TObject; const APath: string);
begin
  if Assigned(PathNavigateCb) then
    PathNavigateCb(Pointer(Widget), PChar(APath), PathNavigateUd);
end;

procedure TCabiWidgetRelay.HandlePathModeChange(Sender: TObject; AMode: TFtPathBarMode);
begin
  if Assigned(PathModeCb) then
    PathModeCb(Pointer(Widget), Ord(AMode), PathModeUd);
end;

procedure TCabiWidgetRelay.HandleUrlSubmit(Sender: TObject; const AUrl: string);
begin
  if Assigned(UrlSubmitCb) then
    UrlSubmitCb(Pointer(Widget), PChar(AUrl), UrlSubmitUd);
end;

procedure TCabiWidgetRelay.HandleUrlSecurityClick(Sender: TObject; ASecurityState: TFtUrlSecurityState);
begin
  if Assigned(UrlSecurityCb) then
    UrlSecurityCb(Pointer(Widget), Ord(ASecurityState), UrlSecurityUd);
end;

procedure TCabiWidgetRelay.HandleUrlBookmarkClick(Sender: TObject; ABookmarked: Boolean);
begin
  if Assigned(UrlBookmarkCb) then
    UrlBookmarkCb(Pointer(Widget), Ord(ABookmarked), UrlBookmarkUd);
end;

procedure TCabiWidgetRelay.HandleUrlActionClick(Sender: TObject; AActionId: TFtUrlActionId);
begin
  if Assigned(UrlActionCb) then
    UrlActionCb(Pointer(Widget), Ord(AActionId), UrlActionUd);
end;

procedure TCabiWidgetRelay.HandleScroll(Sender: TObject; AValue: Double);
begin
  if Assigned(ScrollCb) then
    ScrollCb(Pointer(Widget), AValue, ScrollUd);
end;

procedure TCabiWidgetRelay.HandleCheckChange(Sender: TObject; AChecked: Boolean);
begin
  if Assigned(CheckCb) then
    CheckCb(Pointer(Widget), Ord(AChecked), CheckUd);
end;

procedure TCabiWidgetRelay.HandleRadioChange(Sender: TObject; AChecked: Boolean);
begin
  if Assigned(RadioCb) then
    RadioCb(Pointer(Widget), Ord(AChecked), RadioUd);
end;

procedure TCabiWidgetRelay.HandleComboChange(Sender: TObject; ASelectedIndex: Integer; const AText: string);
begin
  if Assigned(ComboChangeCb) then
    ComboChangeCb(Pointer(Widget), ASelectedIndex, PChar(AText), ComboChangeUd);
end;

procedure TCabiWidgetRelay.HandleSegmentSelect(Sender: TObject; ASelectedIndex: Integer; const AText: string);
begin
  if Assigned(SegmentSelectCb) then
    SegmentSelectCb(Pointer(Widget), ASelectedIndex, PChar(AText), SegmentSelectUd);
end;

procedure TCabiWidgetRelay.HandleSliderChange(Sender: TObject; AValue: Double);
begin
  if Assigned(SliderChangeCb) then
    SliderChangeCb(Pointer(Widget), AValue, SliderChangeUd);
end;

procedure TCabiWidgetRelay.HandleTabChange(Sender: TObject; ANewIndex, AOldIndex: Integer);
begin
  if Assigned(TabChangeCb) then
    TabChangeCb(Pointer(Widget), ANewIndex, AOldIndex, TabChangeUd);
end;

procedure TCabiWidgetRelay.HandleTabClose(Sender: TObject; ATabIndex: Integer; var ACanClose: Boolean);
var
  flag: Integer;
begin
  if Assigned(TabCloseCb) then
  begin
    flag := Ord(ACanClose);
    TabCloseCb(Pointer(Widget), ATabIndex, @flag, TabCloseUd);
    ACanClose := (flag <> 0);
  end;
end;

procedure TCabiWidgetRelay.HandleSplitterPos(Sender: TObject; APosition: Double);
begin
  if Assigned(SplitterPosCb) then
    SplitterPosCb(Pointer(Widget), APosition, SplitterPosUd);
end;

procedure TCabiWidgetRelay.HandleTreeSelect(Sender: TObject; ANode: TFtTreeNode);
begin
  if Assigned(TreeSelectCb) then
    TreeSelectCb(Pointer(Widget), Pointer(ANode), TreeSelectUd);
end;

procedure TCabiWidgetRelay.HandleTableSelect(Sender: TObject; ARowIndex: Integer);
begin
  if Assigned(TableSelectCb) then
    TableSelectCb(Pointer(Widget), ARowIndex, TableSelectUd);
end;

procedure TCabiWidgetRelay.HandleTableActivate(Sender: TObject; ARowIndex: Integer);
begin
  if Assigned(TableActivateCb) then
    TableActivateCb(Pointer(Widget), ARowIndex, TableActivateUd);
end;

procedure TCabiWidgetRelay.HandleTableColClick(Sender: TObject; AColumnIndex: Integer);
begin
  if Assigned(TableColClickCb) then
    TableColClickCb(Pointer(Widget), AColumnIndex, TableColClickUd);
end;

procedure TCabiWidgetRelay.HandleTableColResize(Sender: TObject; AColumnIndex: Integer; ANewWidth: Double);
begin
  if Assigned(TableColResizeCb) then
    TableColResizeCb(Pointer(Widget), AColumnIndex, ANewWidth, TableColResizeUd);
end;

function TCabiWidgetRelay.HandleTableDrawHeader(Sender: TObject; ACanvas: TFtCanvas; AColumnIndex: Integer; AX, AY, AW, AH: Double; ASortOrder: TFtSortOrder): Boolean;
begin
  if Assigned(TableDrawHeaderCb) then
    Result := (TableDrawHeaderCb(Pointer(Widget), Pointer(ACanvas), AColumnIndex, AX, AY, AW, AH, Ord(ASortOrder), TableDrawHeaderUd) <> 0)
  else
    Result := False;
end;

function TCabiWidgetRelay.HandleTableDrawCell(Sender: TObject; ACanvas: TFtCanvas; ARowIndex, AColumnIndex: Integer; AX, AY, AW, AH: Double; ASelected, AHovered: Boolean): Boolean;
begin
  if Assigned(TableDrawCellCb) then
    Result := (TableDrawCellCb(Pointer(Widget), Pointer(ACanvas), ARowIndex, AColumnIndex, AX, AY, AW, AH, Ord(ASelected), Ord(AHovered), TableDrawCellUd) <> 0)
  else
    Result := False;
end;

procedure TCabiWidgetRelay.HandleTableStartDrag(Sender: TObject; ARowIndex, AX, AY: Integer);
begin
  if Assigned(TableStartDragCb) then
    TableStartDragCb(Pointer(Widget), ARowIndex, AX, AY, TableStartDragUd);
end;

procedure TCabiWidgetRelay.HandleIconSelect(Sender: TObject; AItemIndex: Integer);
begin
  if Assigned(IconSelectCb) then
    IconSelectCb(Pointer(Widget), AItemIndex, IconSelectUd);
end;

procedure TCabiWidgetRelay.HandleIconActivate(Sender: TObject; AItemIndex: Integer);
begin
  if Assigned(IconActivateCb) then
    IconActivateCb(Pointer(Widget), AItemIndex, IconActivateUd);
end;

procedure TCabiWidgetRelay.HandleIconContextMenu(Sender: TObject; AItemIndex, AScreenX, AScreenY: Integer);
begin
  if Assigned(IconContextMenuCb) then
    IconContextMenuCb(Pointer(Widget), AItemIndex, AScreenX, AScreenY, IconContextMenuUd);
end;

procedure TCabiWidgetRelay.HandleIconStartDrag(Sender: TObject; AItemIndex, AX, AY: Integer);
begin
  if Assigned(IconStartDragCb) then
    IconStartDragCb(Pointer(Widget), AItemIndex, AX, AY, IconStartDragUd);
end;

procedure TCabiWidgetRelay.HandleDrawPaint(Sender: TObject; ACanvas: TFtCanvas);
begin
  if Assigned(DrawPaintCb) then
    DrawPaintCb(Widget, ACanvas, DrawPaintUd);
end;

procedure TCabiWidgetRelay.HandleDrawMouseDown(Sender: TObject; AX, AY, AButton: Integer);
begin
  if Assigned(DrawMouseDownCb) then
    DrawMouseDownCb(Widget, AX, AY, AButton, DrawMouseDownUd);
end;

procedure TCabiWidgetRelay.HandleDrawMouseUp(Sender: TObject; AX, AY, AButton: Integer);
begin
  if Assigned(DrawMouseUpCb) then
    DrawMouseUpCb(Widget, AX, AY, AButton, DrawMouseUpUd);
end;

procedure TCabiWidgetRelay.HandleDrawMouseMove(Sender: TObject; AX, AY: Integer);
begin
  if Assigned(DrawMouseMoveCb) then
    DrawMouseMoveCb(Widget, AX, AY, DrawMouseMoveUd);
end;

procedure TCabiWidgetRelay.HandleDrawWheel(Sender: TObject; AX, AY, ADeltaX, ADeltaY: Integer);
begin
  if Assigned(DrawWheelCb) then
    DrawWheelCb(Widget, AX, AY, ADeltaX, ADeltaY, DrawWheelUd);
end;

procedure TCabiWidgetRelay.HandleDrawEnter(Sender: TObject; AX, AY: Integer);
begin
  if Assigned(DrawEnterCb) then
    DrawEnterCb(Widget, AX, AY, DrawEnterUd);
end;

procedure TCabiWidgetRelay.HandleDrawLeave(Sender: TObject; AX, AY: Integer);
begin
  if Assigned(DrawLeaveCb) then
    DrawLeaveCb(Widget, AX, AY, DrawLeaveUd);
end;

procedure TCabiWidgetRelay.HandleDrawKeyDown(Sender: TObject; AKeySym, AState: Cardinal);
begin
  if Assigned(DrawKeyDownCb) then
    DrawKeyDownCb(Widget, AKeySym, AState, DrawKeyDownUd);
end;

procedure TCabiWidgetRelay.HandleDrawKeyUp(Sender: TObject; AKeySym, AState: Cardinal);
begin
  if Assigned(DrawKeyUpCb) then
    DrawKeyUpCb(Widget, AKeySym, AState, DrawKeyUpUd);
end;

procedure TCabiWidgetRelay.HandleDrawResize(Sender: TObject; ANewWidth, ANewHeight: Integer);
begin
  if Assigned(DrawResizeCb) then
    DrawResizeCb(Widget, ANewWidth, ANewHeight, DrawResizeUd);
end;

procedure TCabiWidgetRelay.HandleRulerGuide(Sender: TObject; AWorldPos: Double);
begin
  if Assigned(RulerGuideCb) then
    RulerGuideCb(Widget, AWorldPos, RulerGuideUd);
end;

procedure TCabiWidgetRelay.HandleScrubberChange(Sender: TObject; ANewValue: Double);
begin
  if Assigned(ScrubberChangeCb) then
    ScrubberChangeCb(Widget, ANewValue, ScrubberChangeUd);
end;

finalization
  FreeAndNil(GRelayMap);
  FreeAndNil(GStandaloneMenuRelays);
  FreeAndNil(GTickRelay);
  FreeAndNil(GTimerRelay);
  FreeAndNil(GEventFilterRelay);
end.
