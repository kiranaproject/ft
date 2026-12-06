program TestRunner;

{$mode objfpc}{$H+}

uses
  ctypes, dynlibs, SysUtils, fpcunit, testregistry, consoletestrunner;

type
  TFtDestroyCb = procedure(widget: Pointer; user_data: Pointer); cdecl;
  TFtClickCb = procedure(widget: Pointer; user_data: Pointer); cdecl;
  TFtToggleCb = procedure(widget: Pointer; toggled: cint32; user_data: Pointer); cdecl;
  TFtMenuCb = procedure(item: Pointer; user_data: Pointer); cdecl;
  TFtPoint2D = record
    X, Y: cfloat;
  end;

  TFtInitFn = procedure(); cdecl;
  TFtQuitFn = procedure(); cdecl;
  TFtIconHasFn = function(name: PChar): cint32; cdecl;
  TFtIconGetSvgFn = function(name: PChar; dark_mode: cint32): PChar; cdecl;
  TFtThemeGetNameFn = function(): PChar; cdecl;
  TFtThemeSetDarkModeFn = procedure(dark: cint32); cdecl;
  TFtThemeGetDarkModeFn = function(): cint32; cdecl;
  TFtWindowCreateFn = function(w, h: cint32; title: PChar): Pointer; cdecl;
  TFtWidgetDestroyFn = procedure(widget: Pointer); cdecl;
  TFtWidgetIsValidFn = function(widget: Pointer): cint32; cdecl;
  TFtWidgetOnDestroyFn = procedure(widget: Pointer; cb: TFtDestroyCb; ud: Pointer); cdecl;
  TFtButtonCreateFn = function(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl;
  TFtButtonGetTextFn = function(btn: Pointer): PChar; cdecl;
  TFtButtonSetToggleFn = procedure(btn: Pointer; can_toggle: cint32); cdecl;
  TFtButtonSetToggledFn = procedure(btn: Pointer; toggled: cint32); cdecl;
  TFtButtonGetToggledFn = function(btn: Pointer): cint32; cdecl;
  TFtButtonOnClickFn = procedure(btn: Pointer; cb: TFtClickCb; ud: Pointer); cdecl;
  TFtButtonOnToggleFn = procedure(btn: Pointer; cb: TFtToggleCb; ud: Pointer); cdecl;
  TFtContextMenuCreateFn = function(parent: Pointer): Pointer; cdecl;
  TFtContextMenuAddItemFn = function(menu: Pointer; caption: PChar; cb: TFtMenuCb; ud: Pointer): Pointer; cdecl;
  TFtContextMenuClearFn = procedure(menu: Pointer); cdecl;
  TFtCameraCreateFn = function(min_z, max_z: cdouble): Pointer; cdecl;
  TFtCameraDestroyFn = procedure(cam: Pointer); cdecl;
  TFtCameraSetZoomFn = procedure(cam: Pointer; z: cdouble); cdecl;
  TFtCameraGetZoomFn = function(cam: Pointer): cdouble; cdecl;
  TFtTessMeshCreateFn = function(): Pointer; cdecl;
  TFtTessMeshDestroyFn = procedure(mesh: Pointer); cdecl;
  TFtTessMeshCountsFn = procedure(mesh: Pointer; vc, ic: Pcint32); cdecl;
  TFtTessellatorCreateFn = function(): Pointer; cdecl;
  TFtTessellatorDestroyFn = procedure(tess: Pointer); cdecl;
  TFtTessFillPolygonFn = procedure(tess, mesh: Pointer; pts: Pointer; count, aa: cint32); cdecl;

var
  GDestroyCalls: Integer = 0;
  GDestroyLastUd: Pointer = nil;
  GToggleCalls: Integer = 0;
  GLastToggled: cint32 = -1;

procedure OnTestDestroy(widget: Pointer; user_data: Pointer); cdecl;
begin
  Inc(GDestroyCalls);
  GDestroyLastUd := user_data;
end;

procedure OnTestClick(widget: Pointer; user_data: Pointer); cdecl;
begin
end;

procedure OnTestToggle(widget: Pointer; toggled: cint32; user_data: Pointer); cdecl;
begin
  Inc(GToggleCalls);
  GLastToggled := toggled;
end;

procedure OnTestMenu(item: Pointer; user_data: Pointer); cdecl;
begin
end;

type
  TCabiSharedLibraryTest = class(TTestCase)
  private
    FLib: TLibHandle;
    function Sym(const AName: string): Pointer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestLibraryLoadsAndIconsWork();
    procedure TestWidgetsCallbacksAndDestroyRelay();
    procedure TestCamera2DAndTessellatorCabi();
  end;

function TCabiSharedLibraryTest.Sym(const AName: string): Pointer;
begin
  Result := GetProcedureAddress(FLib, AName);
  AssertNotNull('Symbol exported: ' + AName, Result);
end;

procedure TCabiSharedLibraryTest.SetUp;
var
  libPath: string;
begin
  libPath := ExpandFileName('target/libft.so');
  if not FileExists(libPath) then
    libPath := ExpandFileName('libft.so');
  AssertTrue('libft.so exists at ' + libPath, FileExists(libPath));
  FLib := LoadLibrary(libPath);
  AssertTrue('LoadLibrary(libft.so) succeeded', FLib <> NilHandle);
end;

procedure TCabiSharedLibraryTest.TearDown;
begin
  if FLib <> NilHandle then
  begin
    UnloadLibrary(FLib);
    FLib := NilHandle;
  end;
end;

procedure TCabiSharedLibraryTest.TestLibraryLoadsAndIconsWork();
var
  iconHas: TFtIconHasFn;
  iconSvg: TFtIconGetSvgFn;
  themeName: TFtThemeGetNameFn;
  setDark: TFtThemeSetDarkModeFn;
  getDark: TFtThemeGetDarkModeFn;
  prevDark: cint32;
  svg: string;
begin
  iconHas := TFtIconHasFn(Sym('ft_icon_has'));
  iconSvg := TFtIconGetSvgFn(Sym('ft_icon_get_svg'));
  themeName := TFtThemeGetNameFn(Sym('ft_theme_get'));
  setDark := TFtThemeSetDarkModeFn(Sym('ft_theme_set_dark_mode'));
  getDark := TFtThemeGetDarkModeFn(Sym('ft_theme_get_dark_mode'));

  AssertEquals('Embedded icon folder present', 1, iconHas('folder'));
  svg := StrPas(iconSvg('folder', 0));
  AssertTrue('Embedded SVG folder non-empty', Pos('<svg', svg) > 0);
  AssertTrue('Theme name non-empty', StrPas(themeName()) <> '');

  prevDark := getDark();
  setDark(1);
  AssertEquals('Dark mode set to 1', 1, getDark());
  setDark(prevDark);
end;

procedure TCabiSharedLibraryTest.TestWidgetsCallbacksAndDestroyRelay();
var
  winCreate: TFtWindowCreateFn;
  wDestroy: TFtWidgetDestroyFn;
  wValid: TFtWidgetIsValidFn;
  wOnDestroy: TFtWidgetOnDestroyFn;
  btnCreate: TFtButtonCreateFn;
  btnGetText: TFtButtonGetTextFn;
  btnSetToggle: TFtButtonSetToggleFn;
  btnSetToggled: TFtButtonSetToggledFn;
  btnGetToggled: TFtButtonGetToggledFn;
  btnOnClick: TFtButtonOnClickFn;
  btnOnToggle: TFtButtonOnToggleFn;
  menuCreate: TFtContextMenuCreateFn;
  menuAddItem: TFtContextMenuAddItemFn;
  menuClear: TFtContextMenuClearFn;
  win, btn, menu, item: Pointer;
  tagPtr: Pointer;
begin
  if GetEnvironmentVariable('DISPLAY') = '' then
    Exit;

  TFtInitFn(Sym('ft_init'))();
  winCreate := TFtWindowCreateFn(Sym('ft_window_create'));
  wDestroy := TFtWidgetDestroyFn(Sym('ft_widget_destroy'));
  wValid := TFtWidgetIsValidFn(Sym('ft_widget_is_valid'));
  wOnDestroy := TFtWidgetOnDestroyFn(Sym('ft_widget_on_destroy'));
  btnCreate := TFtButtonCreateFn(Sym('ft_button_create'));
  btnGetText := TFtButtonGetTextFn(Sym('ft_button_get_text'));
  btnSetToggle := TFtButtonSetToggleFn(Sym('ft_button_set_toggle'));
  btnSetToggled := TFtButtonSetToggledFn(Sym('ft_button_set_toggled'));
  btnGetToggled := TFtButtonGetToggledFn(Sym('ft_button_get_toggled'));
  btnOnClick := TFtButtonOnClickFn(Sym('ft_button_on_click'));
  btnOnToggle := TFtButtonOnToggleFn(Sym('ft_button_on_toggle'));
  menuCreate := TFtContextMenuCreateFn(Sym('ft_context_menu_create'));
  menuAddItem := TFtContextMenuAddItemFn(Sym('ft_context_menu_add_item'));
  menuClear := TFtContextMenuClearFn(Sym('ft_context_menu_clear'));

  win := winCreate(320, 200, 'C-ABI Test');
  AssertNotNull('Window created', win);
  AssertEquals('Window is valid', 1, wValid(win));

  btn := btnCreate(win, 10, 10, 120, 32, 'Action');
  AssertNotNull('Button created', btn);
  AssertEquals('Button text', 'Action', StrPas(btnGetText(btn)));

  GDestroyCalls := 0;
  GDestroyLastUd := nil;
  GToggleCalls := 0;
  GLastToggled := -1;
  tagPtr := Pointer(PtrUInt($123456));

  btnOnClick(btn, @OnTestClick, tagPtr);
  btnOnToggle(btn, @OnTestToggle, tagPtr);
  wOnDestroy(btn, @OnTestDestroy, tagPtr);

  btnSetToggle(btn, 1);
  btnSetToggled(btn, 1);
  AssertEquals('Toggle button state', 1, btnGetToggled(btn));
  AssertEquals('Toggle callback fired', 1, GToggleCalls);
  AssertEquals('Toggle callback value', 1, GLastToggled);

  menu := menuCreate(win);
  AssertNotNull('ContextMenu created', menu);
  item := menuAddItem(menu, 'Test Item', @OnTestMenu, tagPtr);
  AssertNotNull('MenuItem created', item);
  menuClear(menu);

  wDestroy(win);
  AssertEquals('Destroy trampoline fired for child button', 1, GDestroyCalls);
  AssertTrue('Destroy trampoline passed user_data', GDestroyLastUd = tagPtr);
end;

procedure TCabiSharedLibraryTest.TestCamera2DAndTessellatorCabi();
var
  camCreate: TFtCameraCreateFn;
  camDestroy: TFtCameraDestroyFn;
  camSetZoom: TFtCameraSetZoomFn;
  camGetZoom: TFtCameraGetZoomFn;
  meshCreate: TFtTessMeshCreateFn;
  meshDestroy: TFtTessMeshDestroyFn;
  meshCounts: TFtTessMeshCountsFn;
  tessCreate: TFtTessellatorCreateFn;
  tessDestroy: TFtTessellatorDestroyFn;
  tessFill: TFtTessFillPolygonFn;
  cam, mesh, tess: Pointer;
  pts: array[0..3] of TFtPoint2D;
  vc, ic: cint32;
begin
  camCreate := TFtCameraCreateFn(Sym('ft_camera2d_create'));
  camDestroy := TFtCameraDestroyFn(Sym('ft_camera2d_destroy'));
  camSetZoom := TFtCameraSetZoomFn(Sym('ft_camera2d_set_zoom'));
  camGetZoom := TFtCameraGetZoomFn(Sym('ft_camera2d_get_zoom'));
  meshCreate := TFtTessMeshCreateFn(Sym('ft_tessmesh_create'));
  meshDestroy := TFtTessMeshDestroyFn(Sym('ft_tessmesh_destroy'));
  meshCounts := TFtTessMeshCountsFn(Sym('ft_tessmesh_get_counts'));
  tessCreate := TFtTessellatorCreateFn(Sym('ft_tessellator_create'));
  tessDestroy := TFtTessellatorDestroyFn(Sym('ft_tessellator_destroy'));
  tessFill := TFtTessFillPolygonFn(Sym('ft_tessellator_fill_polygon'));

  cam := camCreate(0.1, 10.0);
  AssertNotNull('Camera created', cam);
  camSetZoom(cam, 2.5);
  AssertEquals('Camera zoom updated', 2.5, camGetZoom(cam), 0.001);
  camDestroy(cam);

  mesh := meshCreate();
  tess := tessCreate();
  pts[0].X := 0;   pts[0].Y := 0;
  pts[1].X := 100; pts[1].Y := 0;
  pts[2].X := 100; pts[2].Y := 100;
  pts[3].X := 0;   pts[3].Y := 100;
  tessFill(tess, mesh, @pts[0], 4, 1);
  vc := 0; ic := 0;
  meshCounts(mesh, @vc, @ic);
  AssertTrue('Tessellated vertices > 0', vc > 0);
  AssertTrue('Tessellated indices > 0', ic > 0);
  tessDestroy(tess);
  meshDestroy(mesh);
end;

var
  Application: TTestRunner;

begin
  RegisterTest(TCabiSharedLibraryTest);
  Application := TTestRunner.Create(nil);
  try
    Application.Initialize();
    Application.Run();
  finally
    Application.Free();
  end;
end.
