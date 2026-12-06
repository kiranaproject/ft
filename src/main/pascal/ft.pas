library ft;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  ctypes, SysUtils, Types, Math,
  Floria.Toolkit.Types,
  Floria.Toolkit.Window,
  Floria.Toolkit.Backend.X11,
  Floria.Toolkit.Backend.EGL,
  Floria.Font,
  Floria.Toolkit.Widget,
  Floria.Toolkit.Widget.Buttons,
  Floria.Toolkit.Widget.Switches,
  Floria.Toolkit.Widget.Texts,
  Floria.Toolkit.Widget.TextInputs,
  Floria.Toolkit.Widget.TextAreas,
  Floria.Toolkit.Widget.ScrollBars,
  Floria.Toolkit.Widget.Containers,
  Floria.Toolkit.Widget.Menus,
  Floria.Toolkit.Widget.Selectors,
  Floria.Toolkit.Widget.Meters,
  Floria.Toolkit.Theme,
  Floria.Toolkit.Css,
  Floria.Toolkit.Animation,
  Floria.Toolkit.Canvas,
  Floria.Canvas.CPU,
  Floria.Image.Core,
  Floria.Image.BMP,
  Floria.Image.PNG,
  Floria.Image.JPEG,
  Floria.Image.WebP,
  Floria.Toolkit.Widget.Images,
  Floria.SVG.Rasterizer,
  Floria.SVG.DOM,
  Floria.SVG.Parser,
  Floria.Toolkit.Widget.Tabs,
  Floria.Toolkit.Widget.Splitters,
  Floria.Toolkit.Widget.TreeViews,
  Floria.Toolkit.Widget.Tables,
  Floria.Toolkit.Widget.IconViews,
  Floria.Toolkit.Widget.PathBars,
  Floria.Toolkit.Widget.UrlBars,
  Floria.Toolkit.Dialogs,
  Floria.Toolkit.Icons,
  Floria.Toolkit.Gpu,
  Floria.Toolkit.Widget.Layouts,
  Floria.Toolkit.Widget.DrawingAreas,
  Floria.Toolkit.Widget.Rulers,
  Floria.Toolkit.Widget.Scrubbers,
  Floria.Toolkit.Camera,
  Floria.Toolkit.Xdnd,
  Ft.Cabi.Callbacks;

var
  gLastPathBarSegPath: AnsiString;
  gLastIconSvg: AnsiString;
  gLastSystemFontDesc: AnsiString;
  gLastWidgetFontDesc: AnsiString;
  gLastThemeName: AnsiString;
  gLastAvailableThemes: AnsiString;
  gLastSwitchCaption: AnsiString;
  gLastTextValue: AnsiString;
  gLastHintValue: AnsiString;
  gLastEffectiveHintValue: AnsiString;
  gLastSelectedText: AnsiString;
  gLastClipboardText: AnsiString;
  gLastEntryText: AnsiString;
  gLastEntryPlaceholder: AnsiString;
  gLastPathBarPath: AnsiString;
  gLastPathBarRootName: AnsiString;
  gLastUrlEntryUrl: AnsiString;
  gLastTextAreaText: AnsiString;
  gLastTextAreaPlaceholder: AnsiString;
  gLastMenuCaption: AnsiString;
  gLastMenuShortcut: AnsiString;
  gLastCheckBoxCaption: AnsiString;
  gLastRadioCaption: AnsiString;
  gLastComboItem: AnsiString;
  gLastComboText: AnsiString;
  gLastComboPlaceholder: AnsiString;
  gLastSegmentText: AnsiString;
  gLastProgressFormat: AnsiString;
  gLastStyleClass: AnsiString;
  gLastStyleId: AnsiString;
  gLastInlineStyle: AnsiString;
  gLastTabTitle: AnsiString;
  gLastTreeNodeText: AnsiString;
  gLastTableCellText: AnsiString;
  gLastIconItemCaption: AnsiString;
  gLastIconItemSubText: AnsiString;
  gLastTableColTitle: AnsiString;

procedure ft_init(); cdecl; export;
var
  env: string;
begin
  SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
  FtBackendInit();
  // Renderer choice, in order of authority:
  //
  //   FT_RENDERER=software  always the CPU canvas
  //   FT_RENDERER=gpu       always EGL, even if the hardware probe disagrees
  //   unset                 EGL only when the server can actually accelerate
  //
  // The third case used to be "whenever Mesa loads", which enabled EGL on servers with
  // no DRI3 device where Mesa silently falls back to llvmpipe. That path is slower than
  // the toolkit's own canvas and grows without bound under continuous repaint.
  env := LowerCase(GetEnvironmentVariable('FT_RENDERER'));
  if env = 'software' then
    FtEnableEGLBackend(False)
  else if env = 'gpu' then
    FtEnableEGLBackend(True, True)
  else
    FtEnableEGLBackend(True);
end;

procedure ft_main_loop(); cdecl; export;
begin
  FtBackendMainLoop();
end;

procedure ft_quit(); cdecl; export;
begin
  FtBackendQuit();
end;

function ft_window_create(width, height: cint32; title: PChar): Pointer; cdecl; export;
begin
  Result := Pointer(FtCreateWindow(width, height, StrPas(title)));
end;

function ft_egl_is_available(): cint32; cdecl; export;
begin
  if FtEGLIsAvailable() then
    Result := 1
  else
    Result := 0;
end;

function ft_backend_enable_egl(enable: cint32): cint32; cdecl; export;
begin
  if FtEnableEGLBackend(enable <> 0) then
    Result := 1
  else
    Result := 0;
end;

function ft_backend_is_egl_enabled(): cint32; cdecl; export;
begin
  if FtIsEGLEnabled() then
    Result := 1
  else
    Result := 0;
end;

function ft_egl_window_create(width, height: cint32; title: PChar): Pointer; cdecl; export;
begin
  Result := Pointer(TFtEGLWindow.Create(width, height, StrPas(title)));
end;

function ft_window_is_hardware_accelerated(window: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
  begin
    if TFtEGLWindow(window).IsHardwareAccelerated then
      Result := 1;
  end;
end;

procedure ft_window_set_hardware_accelerated(window: Pointer; accelerated: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
    TFtEGLWindow(window).IsHardwareAccelerated := (accelerated <> 0);
end;

procedure ft_window_set_swap_interval(window: Pointer; interval: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
    TFtEGLWindow(window).SwapInterval := interval;
end;

function ft_window_make_current(window: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
  begin
    if TFtEGLWindow(window).MakeCurrent() then
      Result := 1;
  end;
end;

procedure ft_window_release_current(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
    TFtEGLWindow(window).ReleaseCurrent();
end;

procedure ft_window_on_gl_draw(window: Pointer; callback: TFtWindowGLDrawCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinGLDrawCb := callback;
    CabiRelayFor(TFtWidget(window)).WinGLDrawUd := user_data;
    if Assigned(callback) then
      TFtEGLWindow(window).OnGLDraw := @CabiRelayFor(TFtWidget(window)).HandleWinGLDraw
    else
      TFtEGLWindow(window).OnGLDraw := nil;
  end;
end;

procedure ft_window_set_direct_gpu_mode(window: Pointer; direct_gpu: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtEGLWindow) then
    TFtEGLWindow(window).DirectGPUMode := (direct_gpu <> 0);
end;

procedure ft_window_on_mouse_down(window: Pointer; callback: TFtWindowMouseCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinMouseDownCb := callback;
    CabiRelayFor(TFtWidget(window)).WinMouseDownUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnMouseDown := @CabiRelayFor(TFtWidget(window)).HandleWinMouseDown
    else
      TFtCustomWindow(window).OnMouseDown := nil;
  end;
end;

procedure ft_window_on_mouse_up(window: Pointer; callback: TFtWindowMouseCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinMouseUpCb := callback;
    CabiRelayFor(TFtWidget(window)).WinMouseUpUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnMouseUp := @CabiRelayFor(TFtWidget(window)).HandleWinMouseUp
    else
      TFtCustomWindow(window).OnMouseUp := nil;
  end;
end;

procedure ft_window_on_mouse_move(window: Pointer; callback: TFtWindowMouseMoveCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinMouseMoveCb := callback;
    CabiRelayFor(TFtWidget(window)).WinMouseMoveUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnMouseMove := @CabiRelayFor(TFtWidget(window)).HandleWinMouseMove
    else
      TFtCustomWindow(window).OnMouseMove := nil;
  end;
end;

procedure ft_window_on_key(window: Pointer; callback: TFtWindowKeyCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinKeyCb := callback;
    CabiRelayFor(TFtWidget(window)).WinKeyUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnWindowKey := @CabiRelayFor(TFtWidget(window)).HandleWinKey
    else
      TFtCustomWindow(window).OnWindowKey := nil;
  end;
end;

function ft_get_keyboard_modifiers(): cuint32; cdecl; export;
begin
  Result := cuint32(FtGetKeyboardModifiers());
end;

procedure ft_window_on_resize(window: Pointer; callback: TFtWindowResizeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinResizeCb := callback;
    CabiRelayFor(TFtWidget(window)).WinResizeUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnResize := @CabiRelayFor(TFtWidget(window)).HandleWinResize
    else
      TFtCustomWindow(window).OnResize := nil;
  end;
end;

procedure ft_window_on_close(window: Pointer; callback: TFtWindowCloseCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinCloseCb := callback;
    CabiRelayFor(TFtWidget(window)).WinCloseUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnClose := @CabiRelayFor(TFtWidget(window)).HandleWinClose
    else
      TFtCustomWindow(window).OnClose := nil;
  end;
end;

procedure ft_window_on_drop_enter(window: Pointer; callback: TFtWindowDropEnterCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinDropEnterCb := callback;
    CabiRelayFor(TFtWidget(window)).WinDropEnterUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnDropEnter := @CabiRelayFor(TFtWidget(window)).HandleWinDropEnter
    else
      TFtCustomWindow(window).OnDropEnter := nil;
  end;
end;

procedure ft_window_on_drop_over(window: Pointer; callback: TFtWindowDropOverCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinDropOverCb := callback;
    CabiRelayFor(TFtWidget(window)).WinDropOverUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnDropOver := @CabiRelayFor(TFtWidget(window)).HandleWinDropOver
    else
      TFtCustomWindow(window).OnDropOver := nil;
  end;
end;

procedure ft_window_on_drop_leave(window: Pointer; callback: TFtWindowDropLeaveCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinDropLeaveCb := callback;
    CabiRelayFor(TFtWidget(window)).WinDropLeaveUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnDropLeave := @CabiRelayFor(TFtWidget(window)).HandleWinDropLeave
    else
      TFtCustomWindow(window).OnDropLeave := nil;
  end;
end;

procedure ft_window_on_drop_data(window: Pointer; callback: TFtWindowDropDataCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinDropDataCb := callback;
    CabiRelayFor(TFtWidget(window)).WinDropDataUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnDropData := @CabiRelayFor(TFtWidget(window)).HandleWinDropData
    else
      TFtCustomWindow(window).OnDropData := nil;
  end;
end;

function ft_window_begin_drag_uris(window: Pointer; uris: PAnsiChar; allowed_actions: cint32): cint32; cdecl; export;
begin
  Result := 0;
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) and Assigned(uris) then
    Result := cint32(TFtCustomWindow(window).BeginDragUris(StrPas(uris), allowed_actions));
end;

procedure ft_widget_invalidate(widget: Pointer); cdecl; export;
begin
  if Assigned(widget) then
  begin
    if TObject(widget) is TFtCustomWindow then
      TFtCustomWindow(widget).Invalidate()
    else if TObject(widget) is TFtWidget then
      TFtWidget(widget).Invalidate();
  end;
end;

procedure ft_window_repaint(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).Repaint();
end;

procedure ft_widget_show(widget: Pointer); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Visible := True;
end;

procedure ft_widget_hide(widget: Pointer); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Visible := False;
end;

function ft_widget_get_visible(widget: Pointer): Integer; cdecl; export;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := Ord(TFtWidget(widget).Visible);
end;

procedure ft_widget_set_visible(widget: Pointer; visible: Integer); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Visible := (visible <> 0);
end;

function ft_widget_is_showing(widget: Pointer): Integer; cdecl; export;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := Ord(TFtWidget(widget).IsShowing());
end;

procedure ft_window_set_title(window: Pointer; title: PChar); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetTitle(StrPas(title));
end;

procedure ft_window_set_window_class(window: Pointer; class_name: PChar); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).WindowClass := StrPas(class_name);
end;

procedure ft_window_set_borderless(window: Pointer; borderless: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetBorderless(borderless <> 0);
end;

function ft_window_get_borderless(window: Pointer): cint32; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) and TFtCustomWindow(window).Borderless then
    Result := 1
  else
    Result := 0;
end;

procedure ft_window_set_skip_taskbar(window: Pointer; skip_taskbar: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetSkipTaskbar(skip_taskbar <> 0);
end;

function ft_window_get_skip_taskbar(window: Pointer): cint32; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) and TFtCustomWindow(window).SkipTaskbar then
    Result := 1
  else
    Result := 0;
end;

procedure ft_window_set_window_type(window: Pointer; window_type: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    if (window_type >= Ord(Low(TFtWindowType))) and (window_type <= Ord(High(TFtWindowType))) then
      TFtCustomWindow(window).SetWindowType(TFtWindowType(window_type));
  end;
end;

function ft_window_get_window_type(window: Pointer): cint32; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := Ord(TFtCustomWindow(window).WindowType)
  else
    Result := Ord(ftwtNormal);
end;

procedure ft_window_set_position(window: Pointer; x, y: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetPosition(x, y);
end;

// Resize a window in place. Deliberately not a create/destroy pair: destroying the
// window drops its strut, which makes every maximized window on the desktop expand
// into the space and snap back when the new window maps. A dock whose width follows
// its contents needs this.
procedure ft_window_set_size(window: Pointer; w, h: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).Resize(w, h);
end;

procedure ft_window_get_position(window: Pointer; out_x, out_y: pcint32); cdecl; export;
var
  wx, wy: Integer;
begin
  wx := 0;
  wy := 0;
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).GetPosition(wx, wy);
  if Assigned(out_x) then
    out_x^ := wx;
  if Assigned(out_y) then
    out_y^ := wy;
end;

procedure ft_window_set_opacity(window: Pointer; opacity: cdouble); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetWindowOpacity(opacity);
end;

function ft_window_get_opacity(window: Pointer): cdouble; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := TFtCustomWindow(window).GetWindowOpacity()
  else
    Result := 1.0;
end;

procedure ft_window_set_background_opacity(window: Pointer; opacity: cdouble); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetBackgroundOpacity(opacity);
end;

function ft_window_get_background_opacity(window: Pointer): cdouble; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := TFtCustomWindow(window).GetBackgroundOpacity()
  else
    Result := 1.0;
end;

procedure ft_window_set_background_blur(window: Pointer; blur: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetBackgroundBlur(blur <> 0);
end;

function ft_window_get_background_blur(window: Pointer): cint32; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) and TFtCustomWindow(window).GetBackgroundBlur() then
    Result := 1
  else
    Result := 0;
end;

procedure ft_window_set_extended_client_area(window: Pointer; eca: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetExtendedClientArea(eca <> 0);
end;

function ft_window_get_extended_client_area(window: Pointer): cint32; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) and TFtCustomWindow(window).ExtendedClientArea then
    Result := 1
  else
    Result := 0;
end;

procedure ft_window_get_controls_inset(window: Pointer; left, right, top, bottom: pcint32); cdecl; export;
var
  ins: TFtWindowControlsInset;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    ins := TFtCustomWindow(window).WindowControlsInset
  else
    FillChar(ins, SizeOf(ins), 0);
  if Assigned(left) then left^ := ins.Left;
  if Assigned(right) then right^ := ins.Right;
  if Assigned(top) then top^ := ins.Top;
  if Assigned(bottom) then bottom^ := ins.Bottom;
end;

procedure ft_window_on_controls_inset_changed(window: Pointer; callback: TFtWindowControlsInsetCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).WinControlsInsetCb := callback;
    CabiRelayFor(TFtWidget(window)).WinControlsInsetUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnControlsInsetChanged := @CabiRelayFor(TFtWidget(window)).HandleWinControlsInset
    else
      TFtCustomWindow(window).OnControlsInsetChanged := nil;
  end;
end;

procedure ft_window_begin_move(window: Pointer; root_x, root_y: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).BeginWindowMove(root_x, root_y);
end;

procedure ft_window_begin_resize(window: Pointer; root_x, root_y, direction: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).BeginWindowResize(root_x, root_y, direction);
end;

function ft_window_show_modal(window: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := cint32(TFtCustomWindow(window).ShowModal());
end;

procedure ft_window_set_modal_result(window: Pointer; modal_result: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).ModalResult := modal_result;
end;

function ft_window_get_modal_result(window: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := cint32(TFtCustomWindow(window).ModalResult);
end;

procedure ft_window_bring_to_front(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).BringToFront();
end;

procedure ft_window_grab_input(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).GrabInput();
end;

procedure ft_window_ungrab_input(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).UngrabInput();
end;

procedure ft_window_grab_popup_input(window: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).GrabPopupInput();
end;

procedure ft_window_on_popup_dismiss(window: Pointer; callback: TFtPopupDismissCallback;
  user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(window) and (TObject(window) is TFtCustomWindow) then
  begin
    CabiRelayFor(TFtWidget(window)).PopupDismissCb := callback;
    CabiRelayFor(TFtWidget(window)).PopupDismissUd := user_data;
    if Assigned(callback) then
      TFtCustomWindow(window).OnPopupDismiss := @CabiRelayFor(TFtWidget(window)).HandlePopupDismiss
    else
      TFtCustomWindow(window).OnPopupDismiss := nil;
  end;
end;

function ft_window_get_native_handle(window: Pointer): Pointer; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := TFtCustomWindow(window).GetNativeHandle()
  else
    Result := nil;
end;

procedure ft_window_set_strut_partial(window: Pointer;
  left, right, top, bottom: cint32;
  left_start_y, left_end_y: cint32;
  right_start_y, right_end_y: cint32;
  top_start_x, top_end_x: cint32;
  bottom_start_x, bottom_end_x: cint32); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).SetStrutPartial(
      Cardinal(Max(0, left)), Cardinal(Max(0, right)),
      Cardinal(Max(0, top)), Cardinal(Max(0, bottom)),
      Cardinal(Max(0, left_start_y)), Cardinal(Max(0, left_end_y)),
      Cardinal(Max(0, right_start_y)), Cardinal(Max(0, right_end_y)),
      Cardinal(Max(0, top_start_x)), Cardinal(Max(0, top_end_x)),
      Cardinal(Max(0, bottom_start_x)), Cardinal(Max(0, bottom_end_x))
    );
end;

procedure ft_widget_set_bounds(widget: Pointer; x, y, w, h: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).SetBounds(x, y, w, h);
end;

procedure ft_widget_get_bounds(widget: Pointer; x, y, w, h: Pcint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    if Assigned(x) then x^ := TFtWidget(widget).X;
    if Assigned(y) then y^ := TFtWidget(widget).Y;
    if Assigned(w) then w^ := TFtWidget(widget).Width;
    if Assigned(h) then h^ := TFtWidget(widget).Height;
  end;
end;

function ft_widget_get_x(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).X
  else
    Result := 0;
end;

function ft_widget_get_y(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).Y
  else
    Result := 0;
end;

function ft_widget_get_width(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).Width
  else
    Result := 0;
end;

function ft_widget_get_height(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).Height
  else
    Result := 0;
end;

procedure ft_widget_destroy(widget: Pointer); cdecl; export;
begin
  if FtIsValidWidget(widget) then
  begin
    TFtWidget(widget).Invalidate();
    TFtWidget(widget).Free();
  end;
end;

function ft_widget_is_valid(widget: Pointer): cint32; cdecl; export;
begin
  if FtIsValidWidget(widget) then
    Result := 1
  else
    Result := 0;
end;

procedure ft_widget_on_destroy(widget: Pointer; callback: TFtDestroyCallback; user_data: Pointer); cdecl; export;
begin
  if FtIsValidWidget(widget) then
  begin
    CabiRelayFor(TFtWidget(widget)).DestroyCb := callback;
    CabiRelayFor(TFtWidget(widget)).DestroyUd := user_data;
  end;
end;

procedure ft_widget_set_focus(widget: Pointer); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).SetFocus();
end;

function ft_widget_has_focus(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) and TFtWidget(widget).Focused then
    Result := 1
  else
    Result := 0;
end;

procedure ft_widget_set_focusable(widget: Pointer; focusable: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Focusable := (focusable <> 0);
end;

function ft_widget_get_focusable(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) and TFtWidget(widget).Focusable then
    Result := 1
  else
    Result := 0;
end;

procedure ft_widget_set_accepts_tab(widget: Pointer; accepts: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).AcceptsTab := (accepts <> 0);
end;

function ft_widget_get_accepts_tab(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) and TFtWidget(widget).AcceptsTab then
    Result := 1
  else
    Result := 0;
end;

procedure ft_widget_set_enabled(widget: Pointer; enabled: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Enabled := (enabled <> 0);
end;

function ft_widget_get_enabled(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) and TFtWidget(widget).Enabled then
    Result := 1
  else
    Result := 0;
end;

procedure ft_widget_set_hint(widget: Pointer; hint: PChar); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    if hint <> nil then
      TFtWidget(widget).Hint := StrPas(hint)
    else
      TFtWidget(widget).Hint := '';
  end;
end;

function ft_widget_get_hint(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastHintValue := TFtWidget(widget).Hint;
    Result := PChar(gLastHintValue);
  end
  else
    Result := nil;
end;

function ft_widget_get_effective_hint(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastEffectiveHintValue := TFtWidget(widget).GetEffectiveHint();
    Result := PChar(gLastEffectiveHintValue);
  end
  else
    Result := nil;
end;

procedure ft_widget_set_show_hint(widget: Pointer; show_hint: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).ShowHint := (show_hint <> 0);
end;

function ft_widget_get_show_hint(widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) and TFtWidget(widget).ShowHint then
    Result := 1
  else
    Result := 0;
end;

procedure ft_set_hint_delay(delay_ms: cint32); cdecl; export;
begin
  FtSetHintDelay(delay_ms);
end;

function ft_get_hint_delay(): cint32; cdecl; export;
begin
  Result := FtGetHintDelay();
end;

procedure AdjustChildCoordinates(AParent: Pointer; var AX, AY: cint32);
var
  cont: TFtContainer;
begin
  if Assigned(AParent) and (TObject(AParent) is TFtContainer) then
  begin
    cont := TFtContainer(AParent);
    AX := Round(cont.X + cont.PaddingX - cont.ScrollX) + AX;
    AY := Round(cont.Y + cont.PaddingY - cont.ScrollY) + AY;
  end;
end;

function ft_button_create(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl; export;
var
  Btn: TFtButton;
begin
  AdjustChildCoordinates(parent, x, y);
  Btn := TFtButton.Create(TFtWidget(parent));
  Btn.SetBounds(x, y, w, h);
  if w > 0 then Btn.PreferredWidth := w;
  if h > 0 then Btn.PreferredHeight := h;
  Btn.Text := StrPas(caption);
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(Btn);
end;

procedure ft_button_on_click(button: Pointer; callback: TFtClickCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).ClickCb := callback;
    CabiRelayFor(TFtWidget(button)).ClickUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnClick := @CabiRelayFor(TFtWidget(button)).HandleClick
    else
      TFtButton(button).OnClick := nil;
  end;
end;

function ft_toggle_button_create(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl; export;
var
  Btn: TFtToggleButton;
begin
  AdjustChildCoordinates(parent, x, y);
  Btn := TFtToggleButton.Create(TFtWidget(parent));
  Btn.SetBounds(x, y, w, h);
  if w > 0 then Btn.PreferredWidth := w;
  if h > 0 then Btn.PreferredHeight := h;
  Btn.Text := StrPas(caption);
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(Btn);
end;

procedure ft_button_set_toggle(button: Pointer; can_toggle: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).CanToggle := (can_toggle <> 0);
end;

function ft_button_get_toggle(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) and TFtButton(button).CanToggle then
    Result := 1
  else
    Result := 0;
end;

procedure ft_button_set_toggled(button: Pointer; toggled: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).Toggled := (toggled <> 0);
end;

function ft_button_get_toggled(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) and TFtButton(button).Toggled then
    Result := 1
  else
    Result := 0;
end;

function ft_button_get_state(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := Ord(TFtButton(button).State)
  else
    Result := 0;
end;

procedure ft_button_on_hover(button: Pointer; callback: TFtHoverCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).HoverCb := callback;
    CabiRelayFor(TFtWidget(button)).HoverUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnHover := @CabiRelayFor(TFtWidget(button)).HandleHover
    else
      TFtButton(button).OnHover := nil;
  end;
end;

procedure ft_button_on_press(button: Pointer; callback: TFtPressCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).PressCb := callback;
    CabiRelayFor(TFtWidget(button)).PressUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnPress := @CabiRelayFor(TFtWidget(button)).HandlePress
    else
      TFtButton(button).OnPress := nil;
  end;
end;

procedure ft_button_on_toggle(button: Pointer; callback: TFtToggleCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).ToggleCb := callback;
    CabiRelayFor(TFtWidget(button)).ToggleUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnToggle := @CabiRelayFor(TFtWidget(button)).HandleToggle
    else
      TFtButton(button).OnToggle := nil;
  end;
end;

procedure ft_button_set_corner_radius(button: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).CornerRadius := radius;
end;

function ft_button_get_corner_radius(button: Pointer): Double; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := TFtButton(button).CornerRadius
  else
    Result := -1.0;
end;

procedure ft_button_set_shadow(button: Pointer; enabled: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).EnableShadow := enabled;
end;

function ft_button_get_shadow(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := TFtButton(button).EnableShadow
  else
    Result := -1;
end;

procedure ft_button_set_flat(button: Pointer; flat: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).Flat := (flat <> 0);
end;

function ft_button_get_flat(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) and TFtButton(button).Flat then
    Result := 1
  else
    Result := 0;
end;

procedure ft_button_set_text(button: Pointer; caption: PChar); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    if Assigned(caption) then
      TFtButton(button).Text := StrPas(caption)
    else
      TFtButton(button).Text := '';
    TFtButton(button).Invalidate();
  end;
end;

function ft_button_get_text(button: Pointer): PChar; cdecl; export;
begin
  Result := nil;
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := PChar(TFtButton(button).Text);
end;

procedure ft_button_set_icon_file(button: Pointer; filepath: PChar); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) and Assigned(filepath) then
    TFtButton(button).LoadIconFromFile(StrPas(filepath));
end;

procedure ft_button_set_icon_svg(button: Pointer; svg_content: PChar); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) and Assigned(svg_content) then
    TFtButton(button).LoadIconFromSVG(StrPas(svg_content));
end;

procedure ft_button_set_icon_bitmap(button: Pointer; bmp: Pointer; owns_bitmap: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).SetIconBitmap(TFloriaImage(bmp), owns_bitmap <> 0);
end;

function ft_button_get_icon_bitmap(button: Pointer): Pointer; cdecl; export;
begin
  Result := nil;
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := Pointer(TFtButton(button).Icon);
end;

procedure ft_button_clear_icon(button: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).ClearIcon();
end;

procedure ft_button_set_icon_position(button: Pointer; position: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    if (position >= 0) and (position <= Ord(High(TFtButtonIconPosition))) then
      TFtButton(button).IconPosition := TFtButtonIconPosition(position);
end;

function ft_button_get_icon_position(button: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := Ord(TFtButton(button).IconPosition);
end;

procedure ft_button_set_icon_size(button: Pointer; width, height: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).SetIconSize(width, height);
end;

procedure ft_button_get_icon_size(button: Pointer; width, height: Pcint32); cdecl; export;
var
  w, h: Integer;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    TFtButton(button).GetIconSize(w, h);
    if Assigned(width) then width^ := w;
    if Assigned(height) then height^ := h;
  end;
end;

procedure ft_button_set_icon_gap(button: Pointer; gap: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
    TFtButton(button).IconGap := gap;
end;

function ft_button_get_icon_gap(button: Pointer): cint32; cdecl; export;
begin
  Result := 6;
  if Assigned(button) and (TObject(button) is TFtButton) then
    Result := TFtButton(button).IconGap;
end;

procedure ft_button_on_paint_icon(button: Pointer; callback: TFtButtonPaintCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).PaintIconCb := callback;
    CabiRelayFor(TFtWidget(button)).PaintIconUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnPaintIcon := @CabiRelayFor(TFtWidget(button)).HandlePaintIcon
    else
      TFtButton(button).OnPaintIcon := nil;
    TFtButton(button).Invalidate();
  end;
end;

procedure ft_button_on_paint(button: Pointer; callback: TFtButtonPaintCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtButton) then
  begin
    CabiRelayFor(TFtWidget(button)).PaintCb := callback;
    CabiRelayFor(TFtWidget(button)).PaintUd := user_data;
    if Assigned(callback) then
      TFtButton(button).OnPaint := @CabiRelayFor(TFtWidget(button)).HandlePaint
    else
      TFtButton(button).OnPaint := nil;
    TFtButton(button).Invalidate();
  end;
end;

procedure ft_button_set_alignment(button: Pointer; alignment: cint32); cdecl; export;
var
  btn: TFtButton;
begin
  if not Assigned(button) or not (TObject(button) is TFtButton) then Exit;
  btn := TFtButton(button);
  case alignment of
    0: btn.Alignment := fttaLeft;
    1: btn.Alignment := fttaCenter;
    2: btn.Alignment := fttaRight;
  else
    btn.Alignment := fttaCenter;
  end;
end;

function ft_button_get_alignment(button: Pointer): cint32; cdecl; export;
var
  btn: TFtButton;
begin
  Result := 1;
  if not Assigned(button) or not (TObject(button) is TFtButton) then Exit;
  btn := TFtButton(button);
  case btn.GetEffectiveAlignment() of
    fttaLeft: Result := 0;
    fttaCenter: Result := 1;
    fttaRight: Result := 2;
  end;
end;

procedure ft_button_set_padding_x(button: Pointer; padding_x: Double); cdecl; export;
var
  btn: TFtButton;
begin
  if not Assigned(button) or not (TObject(button) is TFtButton) then Exit;
  btn := TFtButton(button);
  btn.PaddingX := padding_x;
end;

function ft_button_get_padding_x(button: Pointer): Double; cdecl; export;
var
  btn: TFtButton;
begin
  Result := 8.0;
  if not Assigned(button) or not (TObject(button) is TFtButton) then Exit;
  btn := TFtButton(button);
  if btn.PaddingX >= 0.0 then Result := btn.PaddingX;
end;

function ft_window_button_create(parent: Pointer; x, y, w, h: cint32; kind: cint32; style: cint32): Pointer; cdecl; export;
var
  Btn: TFtWindowButton;
begin
  AdjustChildCoordinates(parent, x, y);
  Btn := TFtWindowButton.Create(TFtWidget(parent));
  Btn.X := x;
  Btn.Y := y;
  Btn.Width := w;
  Btn.Height := h;
  if (kind >= 0) and (kind <= Ord(High(TFtWindowButtonKind))) then
    Btn.Kind := TFtWindowButtonKind(kind);
  if (style >= 0) and (style <= Ord(High(TFtWindowButtonStyle))) then
    Btn.Style := TFtWindowButtonStyle(style);
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(Btn);
end;

procedure ft_window_button_set_kind(button: Pointer; kind: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    if (kind >= 0) and (kind <= Ord(High(TFtWindowButtonKind))) then
      TFtWindowButton(button).Kind := TFtWindowButtonKind(kind);
end;

function ft_window_button_get_kind(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    Result := Ord(TFtWindowButton(button).Kind)
  else
    Result := 0;
end;

procedure ft_window_button_set_style(button: Pointer; style: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    if (style >= 0) and (style <= Ord(High(TFtWindowButtonStyle))) then
      TFtWindowButton(button).Style := TFtWindowButtonStyle(style);
end;

function ft_window_button_get_style(button: Pointer): cint32; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    Result := Ord(TFtWindowButton(button).Style)
  else
    Result := 0;
end;

procedure ft_window_button_set_glyph_arm(button: Pointer; arm: Double); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    TFtWindowButton(button).GlyphArm := arm;
end;

function ft_window_button_get_glyph_arm(button: Pointer): Double; cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    Result := TFtWindowButton(button).GlyphArm
  else
    Result := 0.0;
end;

procedure ft_window_button_on_click(button: Pointer; callback: TFtClickCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
  begin
    CabiRelayFor(TFtWidget(button)).ClickCb := callback;
    CabiRelayFor(TFtWidget(button)).ClickUd := user_data;
    if Assigned(callback) then
      TFtWindowButton(button).OnClick := @CabiRelayFor(TFtWidget(button)).HandleClick
    else
      TFtWindowButton(button).OnClick := nil;
  end;
end;

procedure ft_window_button_on_hover(button: Pointer; callback: TFtHoverCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
  begin
    CabiRelayFor(TFtWidget(button)).HoverCb := callback;
    CabiRelayFor(TFtWidget(button)).HoverUd := user_data;
    if Assigned(callback) then
      TFtWindowButton(button).OnHover := @CabiRelayFor(TFtWidget(button)).HandleHover
    else
      TFtWindowButton(button).OnHover := nil;
  end;
end;

procedure ft_window_button_on_press(button: Pointer; callback: TFtPressCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
  begin
    CabiRelayFor(TFtWidget(button)).PressCb := callback;
    CabiRelayFor(TFtWidget(button)).PressUd := user_data;
    if Assigned(callback) then
      TFtWindowButton(button).OnPress := @CabiRelayFor(TFtWidget(button)).HandlePress
    else
      TFtWindowButton(button).OnPress := nil;
  end;
end;

procedure ft_window_button_set_transition_duration(button: Pointer; duration_ms: cint32); cdecl; export;
begin
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    TFtWindowButton(button).TransitionDuration := duration_ms;
end;

function ft_window_button_get_transition_duration(button: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    Result := TFtWindowButton(button).TransitionDuration;
end;

function ft_window_button_get_hover_progress(button: Pointer): Double; cdecl; export;
begin
  Result := 0.0;
  if Assigned(button) and (TObject(button) is TFtWindowButton) then
    Result := TFtWindowButton(button).HoverProgress;
end;

procedure ft_window_button_draw(canvas: Pointer; bx, by, bw, bh: Double;
                                kind: cint32; style: cint32; state: cint32;
                                dark_mode: cint32; glyph_arm: Double;
                                hover_progress: Double); cdecl; export;
var
  k: TFtWindowButtonKind;
  st: TFtWindowButtonStyle;
  btnSt: TFtButtonState;
begin
  if canvas = nil then Exit;

  if (kind >= 0) and (kind <= Ord(High(TFtWindowButtonKind))) then
    k := TFtWindowButtonKind(kind)
  else
    k := ftwbClose;

  if (style >= 0) and (style <= Ord(High(TFtWindowButtonStyle))) then
    st := TFtWindowButtonStyle(style)
  else
    st := ftwsCircle;

  if (state >= 0) and (state <= Ord(High(TFtButtonState))) then
    btnSt := TFtButtonState(state)
  else
    btnSt := ftbsNormal;

  TFtWindowButton.DrawWindowButton(
    TFtCanvas(canvas),
    bx, by, bw, bh,
    k, st, btnSt,
    dark_mode <> 0,
    glyph_arm,
    hover_progress
  );
end;

function ft_switch_create(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl; export;
var
  Sw: TFtSwitch;
begin
  AdjustChildCoordinates(parent, x, y);
  Sw := TFtSwitch.Create(TFtWidget(parent));
  Sw.SetBounds(x, y, w, h);
  if w > 0 then Sw.PreferredWidth := w;
  if h > 0 then Sw.PreferredHeight := h;
  if Assigned(caption) then
    Sw.Text := StrPas(caption)
  else
    Sw.Text := '';
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(Sw);
end;

procedure ft_switch_set_checked(switch_widget: Pointer; checked: cint32); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    TFtSwitch(switch_widget).Checked := (checked <> 0);
end;

function ft_switch_get_checked(switch_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) and TFtSwitch(switch_widget).Checked then
    Result := 1
  else
    Result := 0;
end;

procedure ft_switch_toggle(switch_widget: Pointer); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    TFtSwitch(switch_widget).Toggle();
end;

procedure ft_switch_set_toggled(switch_widget: Pointer; toggled: cint32); cdecl; export;
begin
  ft_switch_set_checked(switch_widget, toggled);
end;

function ft_switch_get_toggled(switch_widget: Pointer): cint32; cdecl; export;
begin
  Result := ft_switch_get_checked(switch_widget);
end;

function ft_switch_get_state(switch_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    Result := Ord(TFtSwitch(switch_widget).State)
  else
    Result := 0;
end;

procedure ft_switch_on_change(switch_widget: Pointer; callback: TFtSwitchCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
  begin
    CabiRelayFor(TFtWidget(switch_widget)).SwitchChangeCb := callback;
    CabiRelayFor(TFtWidget(switch_widget)).SwitchChangeUd := user_data;
    if Assigned(callback) then
      TFtSwitch(switch_widget).OnChange := @CabiRelayFor(TFtWidget(switch_widget)).HandleSwitchChange
    else
      TFtSwitch(switch_widget).OnChange := nil;
  end;
end;

procedure ft_switch_on_hover(switch_widget: Pointer; callback: TFtSwitchHoverCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
  begin
    CabiRelayFor(TFtWidget(switch_widget)).SwitchHoverCb := callback;
    CabiRelayFor(TFtWidget(switch_widget)).SwitchHoverUd := user_data;
    if Assigned(callback) then
      TFtSwitch(switch_widget).OnHover := @CabiRelayFor(TFtWidget(switch_widget)).HandleSwitchHover
    else
      TFtSwitch(switch_widget).OnHover := nil;
  end;
end;

procedure ft_switch_set_corner_radius(switch_widget: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    TFtSwitch(switch_widget).CornerRadius := radius;
end;

function ft_switch_get_corner_radius(switch_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    Result := TFtSwitch(switch_widget).CornerRadius
  else
    Result := -1.0;
end;

procedure ft_switch_set_shadow(switch_widget: Pointer; enabled: cint32); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    TFtSwitch(switch_widget).EnableShadow := enabled;
end;

function ft_switch_get_shadow(switch_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    Result := TFtSwitch(switch_widget).EnableShadow
  else
    Result := -1;
end;

procedure ft_switch_set_text(switch_widget: Pointer; caption: PChar); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
  begin
    if Assigned(caption) then
      TFtSwitch(switch_widget).Text := StrPas(caption)
    else
      TFtSwitch(switch_widget).Text := '';
    TFtSwitch(switch_widget).Invalidate();
  end;
end;

function ft_switch_get_text(switch_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
  begin
    gLastSwitchCaption := TFtSwitch(switch_widget).Text;
    Result := PChar(gLastSwitchCaption);
  end
  else
    Result := nil;
end;

procedure ft_switch_set_transition_duration(switch_widget: Pointer; duration_ms: cint32); cdecl; export;
begin
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    TFtSwitch(switch_widget).TransitionDuration := duration_ms;
end;

function ft_switch_get_transition_duration(switch_widget: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(switch_widget) and (TObject(switch_widget) is TFtSwitch) then
    Result := TFtSwitch(switch_widget).TransitionDuration;
end;

function ft_label_create(parent: Pointer; x, y, w, h: cint32; text: PChar): Pointer; cdecl; export;
var
  strText: string;
begin
  if Assigned(text) then
    strText := StrPas(text)
  else
    strText := '';
  AdjustChildCoordinates(parent, x, y);
  Result := Pointer(TFtLabel.Create(TFtWidget(parent), strText));
  if (w <= 0) and Assigned(Result) then
    w := TFtLabel(Result).GetPreferredWidth();
  if (h <= 0) and Assigned(Result) then
    h := TFtLabel(Result).GetPreferredHeight();
  TFtWidget(Result).SetBounds(x, y, w, h);
  if w > 0 then TFtWidget(Result).PreferredWidth := w;
  if h > 0 then TFtWidget(Result).PreferredHeight := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
end;

procedure ft_label_set_text(text_widget: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
  begin
    if Assigned(text) then
      TFtLabel(text_widget).Text := StrPas(text)
    else
      TFtLabel(text_widget).Text := '';
  end;
end;

function ft_label_get_text(text_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
  begin
    gLastTextValue := TFtLabel(text_widget).Text;
    Result := PChar(gLastTextValue);
  end
  else
    Result := nil;
end;

procedure ft_label_set_selectable(text_widget: Pointer; selectable: cint32); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).Selectable := (selectable <> 0);
end;

function ft_label_get_selectable(text_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) and TFtLabel(text_widget).Selectable then
    Result := 1
  else
    Result := 0;
end;

function ft_label_get_selected_text(text_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
  begin
    gLastSelectedText := TFtLabel(text_widget).SelectedText;
    Result := PChar(gLastSelectedText);
  end
  else
    Result := nil;
end;

procedure ft_label_select_all(text_widget: Pointer); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).SelectAll();
end;

procedure ft_label_clear_selection(text_widget: Pointer); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).ClearSelection();
end;

procedure ft_label_copy(text_widget: Pointer); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).CopyToClipboard();
end;

procedure ft_label_set_alignment(text_widget: Pointer; alignment: cint32); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
  begin
    case alignment of
      1: TFtLabel(text_widget).Alignment := fttaCenter;
      2: TFtLabel(text_widget).Alignment := fttaRight;
      else TFtLabel(text_widget).Alignment := fttaLeft;
    end;
  end;
end;

function ft_label_get_alignment(text_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
  begin
    case TFtLabel(text_widget).Alignment of
      fttaCenter: Result := 1;
      fttaRight:  Result := 2;
      else      Result := 0;
    end;
  end
  else
    Result := 0;
end;

procedure ft_label_set_color(text_widget: Pointer; r, g, b: Double); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).SetColor(r, g, b);
end;

procedure ft_label_reset_color(text_widget: Pointer); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).ResetColor();
end;

procedure ft_label_set_word_wrap(text_widget: Pointer; word_wrap: cint32); cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    TFtLabel(text_widget).WordWrap := (word_wrap <> 0);
end;

function ft_label_get_word_wrap(text_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(text_widget) and (TObject(text_widget) is TFtLabel) then
    Result := Ord(TFtLabel(text_widget).WordWrap)
  else
    Result := 0;
end;

procedure ft_label_set_wrap(text_widget: Pointer; wrap: cint32); cdecl; export;
begin
  ft_label_set_word_wrap(text_widget, wrap);
end;

function ft_label_get_wrap(text_widget: Pointer): cint32; cdecl; export;
begin
  Result := ft_label_get_word_wrap(text_widget);
end;

procedure ft_clipboard_set_text(text: PChar); cdecl; export;
begin
  if Assigned(text) then
    FtSetClipboardText(StrPas(text))
  else
    FtSetClipboardText('');
end;

function ft_clipboard_get_text(): PChar; cdecl; export;
begin
  gLastClipboardText := FtGetClipboardText();
  Result := PChar(gLastClipboardText);
end;

{ Entry Widgets (Single-line) }

function ft_text_input_create(parent: Pointer; x, y, w, h: cint32; text: PChar): Pointer; cdecl; export;
var
  strText: string;
  entry: TFtTextInput;
begin
  if Assigned(text) then
    strText := StrPas(text)
  else
    strText := '';
  AdjustChildCoordinates(parent, x, y);
  entry := TFtTextInput.Create(TFtWidget(parent), strText);
  entry.SetBounds(x, y, w, h);
  if w > 0 then entry.PreferredWidth := w;
  if h > 0 then entry.PreferredHeight := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(entry);
end;

procedure ft_text_input_set_text(entry_widget: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    if Assigned(text) then
      TFtTextInput(entry_widget).Text := StrPas(text)
    else
      TFtTextInput(entry_widget).Text := '';
  end;
end;

function ft_text_input_get_text(entry_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    gLastEntryText := TFtTextInput(entry_widget).Text;
    Result := PChar(gLastEntryText);
  end
  else
    Result := nil;
end;

procedure ft_text_input_set_placeholder(entry_widget: Pointer; placeholder: PChar); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    if Assigned(placeholder) then
      TFtTextInput(entry_widget).Placeholder := StrPas(placeholder)
    else
      TFtTextInput(entry_widget).Placeholder := '';
  end;
end;

function ft_text_input_get_placeholder(entry_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    gLastEntryPlaceholder := TFtTextInput(entry_widget).Placeholder;
    Result := PChar(gLastEntryPlaceholder);
  end
  else
    Result := nil;
end;

procedure ft_text_input_set_readonly(entry_widget: Pointer; readonly_mode: cint32); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).ReadOnly := (readonly_mode <> 0);
end;

function ft_text_input_get_readonly(entry_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) and TFtTextInput(entry_widget).ReadOnly then
    Result := 1
  else
    Result := 0;
end;

procedure ft_text_input_on_change(entry_widget: Pointer; callback: TFtTextInputChangeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    CabiRelayFor(TFtWidget(entry_widget)).TextChangeCb := callback;
    CabiRelayFor(TFtWidget(entry_widget)).TextChangeUd := user_data;
    if Assigned(callback) then
      TFtTextInput(entry_widget).OnChange := @CabiRelayFor(TFtWidget(entry_widget)).HandleTextChange
    else
      TFtTextInput(entry_widget).OnChange := nil;
  end;
end;

procedure ft_text_input_on_submit(entry_widget: Pointer; callback: TFtTextInputSubmitCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
  begin
    CabiRelayFor(TFtWidget(entry_widget)).TextSubmitCb := callback;
    CabiRelayFor(TFtWidget(entry_widget)).TextSubmitUd := user_data;
    if Assigned(callback) then
      TFtTextInput(entry_widget).OnSubmit := @CabiRelayFor(TFtWidget(entry_widget)).HandleTextSubmit
    else
      TFtTextInput(entry_widget).OnSubmit := nil;
  end;
end;

procedure ft_text_input_set_corner_radius(entry_widget: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).CornerRadius := radius;
end;

function ft_text_input_get_corner_radius(entry_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    Result := TFtTextInput(entry_widget).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_text_input_select_all(entry_widget: Pointer); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).SelectAll();
end;

procedure ft_text_input_clear_selection(entry_widget: Pointer); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).ClearSelection();
end;

function ft_text_input_get_cursor_pos(entry_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    Result := TFtTextInput(entry_widget).CursorPos
  else
    Result := 0;
end;

procedure ft_text_input_set_cursor_pos(entry_widget: Pointer; pos: cint32); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).CursorPos := pos;
end;

procedure ft_text_input_set_is_password(entry_widget: Pointer; is_password: cint32); cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) then
    TFtTextInput(entry_widget).IsPassword := (is_password <> 0);
end;

function ft_text_input_get_is_password(entry_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(entry_widget) and (TObject(entry_widget) is TFtTextInput) and TFtTextInput(entry_widget).IsPassword then
    Result := 1
  else
    Result := 0;
end;

{ PathBar Widgets (Nautilus-Style Breadcrumb Path Entry) }

function ft_path_bar_create(parent: Pointer; x, y, w, h: cint32; initial_path: PChar): Pointer; cdecl; export;
var
  strPath: string;
  pb: TFtPathBar;
begin
  if Assigned(initial_path) then
    strPath := StrPas(initial_path)
  else
    strPath := '';
  AdjustChildCoordinates(parent, x, y);
  pb := TFtPathBar.Create(TFtWidget(parent), strPath);
  pb.X := x;
  pb.Y := y;
  pb.Width := w;
  pb.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(pb);
end;

procedure ft_path_bar_set_path(pathbar: Pointer; path: PChar); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    if Assigned(path) then
      TFtPathBar(pathbar).Path := StrPas(path)
    else
      TFtPathBar(pathbar).Path := '';
  end;
end;

function ft_path_bar_get_path(pathbar: Pointer): PChar; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    gLastPathBarPath := TFtPathBar(pathbar).Path;
    Result := PChar(gLastPathBarPath);
  end
  else
    Result := nil;
end;

procedure ft_path_bar_set_mode(pathbar: Pointer; mode: cint32); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    if (mode >= 0) and (mode <= Ord(High(TFtPathBarMode))) then
      TFtPathBar(pathbar).Mode := TFtPathBarMode(mode);
  end;
end;

function ft_path_bar_get_mode(pathbar: Pointer): cint32; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    Result := Ord(TFtPathBar(pathbar).Mode)
  else
    Result := 0;
end;

procedure ft_path_bar_on_navigate(pathbar: Pointer; callback: TFtPathBarNavigateCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    CabiRelayFor(TFtWidget(pathbar)).PathNavigateCb := callback;
    CabiRelayFor(TFtWidget(pathbar)).PathNavigateUd := user_data;
    if Assigned(callback) then
      TFtPathBar(pathbar).OnNavigate := @CabiRelayFor(TFtWidget(pathbar)).HandlePathNavigate
    else
      TFtPathBar(pathbar).OnNavigate := nil;
  end;
end;

procedure ft_path_bar_on_mode_change(pathbar: Pointer; callback: TFtPathBarModeChangeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    CabiRelayFor(TFtWidget(pathbar)).PathModeCb := callback;
    CabiRelayFor(TFtWidget(pathbar)).PathModeUd := user_data;
    if Assigned(callback) then
      TFtPathBar(pathbar).OnModeChange := @CabiRelayFor(TFtWidget(pathbar)).HandlePathModeChange
    else
      TFtPathBar(pathbar).OnModeChange := nil;
  end;
end;

function ft_path_bar_get_input(pathbar: Pointer): Pointer; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    Result := Pointer(TFtPathBar(pathbar).Input)
  else
    Result := nil;
end;

procedure ft_path_bar_set_show_edit_button(pathbar: Pointer; show_button: cint32); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    TFtPathBar(pathbar).ShowEditButton := (show_button <> 0);
end;

function ft_path_bar_get_show_edit_button(pathbar: Pointer): cint32; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    if TFtPathBar(pathbar).ShowEditButton then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_path_bar_set_root_display_name(pathbar: Pointer; display_name: PChar); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    if Assigned(display_name) then
      TFtPathBar(pathbar).RootDisplayName := StrPas(display_name)
    else
      TFtPathBar(pathbar).RootDisplayName := '';
  end;
end;

function ft_path_bar_get_root_display_name(pathbar: Pointer): PChar; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    gLastPathBarRootName := TFtPathBar(pathbar).RootDisplayName;
    Result := PChar(gLastPathBarRootName);
  end
  else
    Result := nil;
end;

procedure ft_path_bar_set_corner_radius(pathbar: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    TFtPathBar(pathbar).CornerRadius := radius;
end;

function ft_path_bar_get_corner_radius(pathbar: Pointer): Double; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    Result := TFtPathBar(pathbar).CornerRadius
  else
    Result := 0.0;
end;

function ft_path_bar_segment_at(pathbar: Pointer; x, y: cint32): cint32; cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    Result := cint32(TFtPathBar(pathbar).HitTestSegment(x, y))
  else
    Result := -1;
end;

function ft_path_bar_get_segment_path(pathbar: Pointer; index: cint32): PAnsiChar; cdecl; export;
begin
  Result := nil;
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
  begin
    gLastPathBarSegPath := TFtPathBar(pathbar).GetSegmentPath(index);
    if gLastPathBarSegPath <> '' then
      Result := PAnsiChar(gLastPathBarSegPath);
  end;
end;

procedure ft_path_bar_set_drop_highlight(pathbar: Pointer; index: cint32); cdecl; export;
begin
  if Assigned(pathbar) and (TObject(pathbar) is TFtPathBar) then
    TFtPathBar(pathbar).DropHighlightSegment := index;
end;

{ UrlEntry Widgets (Google Chrome-Style Omnibox / URL Bar) }

function ft_url_bar_create(parent: Pointer; x, y, w, h: cint32; initial_url: PChar): Pointer; cdecl; export;
var
  strUrl: string;
  ue: TFtUrlBar;
begin
  if Assigned(initial_url) then
    strUrl := StrPas(initial_url)
  else
    strUrl := '';
  AdjustChildCoordinates(parent, x, y);
  ue := TFtUrlBar.Create(TFtWidget(parent), strUrl);
  ue.X := x;
  ue.Y := y;
  ue.Width := w;
  ue.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(ue);
end;

procedure ft_url_bar_set_url(url_entry: Pointer; url: PChar); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if Assigned(url) then
      TFtUrlBar(url_entry).Url := StrPas(url)
    else
      TFtUrlBar(url_entry).Url := '';
  end;
end;

function ft_url_bar_get_url(url_entry: Pointer): PChar; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    gLastUrlEntryUrl := TFtUrlBar(url_entry).Url;
    Result := PChar(gLastUrlEntryUrl);
  end
  else
    Result := nil;
end;

procedure ft_url_bar_set_security_state(url_entry: Pointer; security_state: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if (security_state >= 0) and (security_state <= Ord(High(TFtUrlSecurityState))) then
      TFtUrlBar(url_entry).SecurityState := TFtUrlSecurityState(security_state);
  end;
end;

function ft_url_bar_get_security_state(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    Result := Ord(TFtUrlBar(url_entry).SecurityState)
  else
    Result := 0;
end;

procedure ft_url_bar_set_bookmarked(url_entry: Pointer; bookmarked: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).Bookmarked := (bookmarked <> 0);
end;

function ft_url_bar_get_bookmarked(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).Bookmarked then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_set_show_security_chip(url_entry: Pointer; show_chip: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).ShowSecurityChip := (show_chip <> 0);
end;

function ft_url_bar_get_show_security_chip(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).ShowSecurityChip then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_set_show_security_badge_text(url_entry: Pointer; show_badge_text: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).ShowSecurityBadgeText := (show_badge_text <> 0);
end;

function ft_url_bar_get_show_security_badge_text(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).ShowSecurityBadgeText then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_set_show_bookmark_button(url_entry: Pointer; show_button: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).ShowBookmarkButton := (show_button <> 0);
end;

function ft_url_bar_get_show_bookmark_button(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).ShowBookmarkButton then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_set_auto_prefix_https(url_entry: Pointer; auto_prefix: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).AutoPrefixHttps := (auto_prefix <> 0);
end;

function ft_url_bar_get_auto_prefix_https(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).AutoPrefixHttps then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_set_corner_radius(url_entry: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).CornerRadius := radius;
end;

function ft_url_bar_get_corner_radius(url_entry: Pointer): Double; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    Result := TFtUrlBar(url_entry).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_url_bar_set_editing(url_entry: Pointer; editing: cint32); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    TFtUrlBar(url_entry).IsEditing := (editing <> 0);
end;

function ft_url_bar_get_editing(url_entry: Pointer): cint32; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    if TFtUrlBar(url_entry).IsEditing then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_url_bar_on_submit(url_entry: Pointer; callback: TFtUrlBarSubmitCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    CabiRelayFor(TFtWidget(url_entry)).UrlSubmitCb := callback;
    CabiRelayFor(TFtWidget(url_entry)).UrlSubmitUd := user_data;
    if Assigned(callback) then
      TFtUrlBar(url_entry).OnSubmit := @CabiRelayFor(TFtWidget(url_entry)).HandleUrlSubmit
    else
      TFtUrlBar(url_entry).OnSubmit := nil;
  end;
end;

procedure ft_url_bar_on_security_click(url_entry: Pointer; callback: TFtUrlBarSecurityClickCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    CabiRelayFor(TFtWidget(url_entry)).UrlSecurityCb := callback;
    CabiRelayFor(TFtWidget(url_entry)).UrlSecurityUd := user_data;
    if Assigned(callback) then
      TFtUrlBar(url_entry).OnSecurityClick := @CabiRelayFor(TFtWidget(url_entry)).HandleUrlSecurityClick
    else
      TFtUrlBar(url_entry).OnSecurityClick := nil;
  end;
end;

procedure ft_url_bar_on_bookmark_click(url_entry: Pointer; callback: TFtUrlBarBookmarkClickCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    CabiRelayFor(TFtWidget(url_entry)).UrlBookmarkCb := callback;
    CabiRelayFor(TFtWidget(url_entry)).UrlBookmarkUd := user_data;
    if Assigned(callback) then
      TFtUrlBar(url_entry).OnBookmarkClick := @CabiRelayFor(TFtWidget(url_entry)).HandleUrlBookmarkClick
    else
      TFtUrlBar(url_entry).OnBookmarkClick := nil;
  end;
end;

procedure ft_url_bar_on_action_click(url_entry: Pointer; callback: TFtUrlBarActionClickCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
  begin
    CabiRelayFor(TFtWidget(url_entry)).UrlActionCb := callback;
    CabiRelayFor(TFtWidget(url_entry)).UrlActionUd := user_data;
    if Assigned(callback) then
      TFtUrlBar(url_entry).OnActionClick := @CabiRelayFor(TFtWidget(url_entry)).HandleUrlActionClick
    else
      TFtUrlBar(url_entry).OnActionClick := nil;
  end;
end;

function ft_url_bar_get_input(url_entry: Pointer): Pointer; cdecl; export;
begin
  if Assigned(url_entry) and (TObject(url_entry) is TFtUrlBar) then
    Result := Pointer(TFtUrlBar(url_entry).Input)
  else
    Result := nil;
end;

{ TextArea Widgets (Multi-line) }

function ft_text_area_create(parent: Pointer; x, y, w, h: cint32; text: PChar): Pointer; cdecl; export;
var
  strText: string;
  ta: TFtTextArea;
begin
  if Assigned(text) then
    strText := StrPas(text)
  else
    strText := '';
  AdjustChildCoordinates(parent, x, y);
  ta := TFtTextArea.Create(TFtWidget(parent), strText);
  ta.X := x;
  ta.Y := y;
  ta.Width := w;
  ta.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(ta);
end;

procedure ft_text_area_set_text(textarea_widget: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    if Assigned(text) then
      TFtTextArea(textarea_widget).Text := StrPas(text)
    else
      TFtTextArea(textarea_widget).Text := '';
  end;
end;

function ft_text_area_get_text(textarea_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    gLastTextAreaText := TFtTextArea(textarea_widget).Text;
    Result := PChar(gLastTextAreaText);
  end
  else
    Result := nil;
end;

procedure ft_text_area_set_placeholder(textarea_widget: Pointer; placeholder: PChar); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    if Assigned(placeholder) then
      TFtTextArea(textarea_widget).Placeholder := StrPas(placeholder)
    else
      TFtTextArea(textarea_widget).Placeholder := '';
  end;
end;

function ft_text_area_get_placeholder(textarea_widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    gLastTextAreaPlaceholder := TFtTextArea(textarea_widget).Placeholder;
    Result := PChar(gLastTextAreaPlaceholder);
  end
  else
    Result := nil;
end;

procedure ft_text_area_set_readonly(textarea_widget: Pointer; readonly_mode: cint32); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    TFtTextArea(textarea_widget).ReadOnly := (readonly_mode <> 0);
end;

function ft_text_area_get_readonly(textarea_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) and TFtTextArea(textarea_widget).ReadOnly then
    Result := 1
  else
    Result := 0;
end;

procedure ft_text_area_on_change(textarea_widget: Pointer; callback: TFtTextAreaChangeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    CabiRelayFor(TFtWidget(textarea_widget)).TextAreaChangeCb := callback;
    CabiRelayFor(TFtWidget(textarea_widget)).TextAreaChangeUd := user_data;
    if Assigned(callback) then
      TFtTextArea(textarea_widget).OnChange := @CabiRelayFor(TFtWidget(textarea_widget)).HandleTextAreaChange
    else
      TFtTextArea(textarea_widget).OnChange := nil;
  end;
end;

procedure ft_text_area_set_corner_radius(textarea_widget: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    TFtTextArea(textarea_widget).CornerRadius := radius;
end;

function ft_text_area_get_corner_radius(textarea_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    Result := TFtTextArea(textarea_widget).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_text_area_set_scrollbar_mode(textarea_widget: Pointer; mode: cint32); cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
  begin
    case mode of
      0: TFtTextArea(textarea_widget).ScrollBarMode := ftsbmNone;
      1: TFtTextArea(textarea_widget).ScrollBarMode := ftsbmHorizontalOnly;
      2: TFtTextArea(textarea_widget).ScrollBarMode := ftsbmVerticalOnly;
      3: TFtTextArea(textarea_widget).ScrollBarMode := ftsbmAutoBoth;
    else
      TFtTextArea(textarea_widget).ScrollBarMode := ftsbmAutoBoth;
    end;
  end;
end;

function ft_text_area_get_scrollbar_mode(textarea_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    Result := Ord(TFtTextArea(textarea_widget).ScrollBarMode)
  else
    Result := 0;
end;

function ft_text_area_get_vscrollbar(textarea_widget: Pointer): Pointer; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    Result := Pointer(TFtTextArea(textarea_widget).VScrollBar)
  else
    Result := nil;
end;

function ft_text_area_get_hscrollbar(textarea_widget: Pointer): Pointer; cdecl; export;
begin
  if Assigned(textarea_widget) and (TObject(textarea_widget) is TFtTextArea) then
    Result := Pointer(TFtTextArea(textarea_widget).HScrollBar)
  else
    Result := nil;
end;

{ ScrollBar Widgets }

function ft_scroll_bar_create(parent: Pointer; x, y, w, h: cint32; orientation: cint32): Pointer; cdecl; export;
var
  orient: TFtOrientation;
  sb: TFtScrollBar;
begin
  if orientation = 0 then
    orient := ftoHorizontal
  else
    orient := ftoVertical;
  AdjustChildCoordinates(parent, x, y);
  sb := TFtScrollBar.Create(TFtWidget(parent), orient);
  sb.X := x;
  sb.Y := y;
  sb.Width := w;
  sb.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(sb);
end;

procedure ft_scroll_bar_set_orientation(scrollbar_widget: Pointer; orientation: cint32); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
  begin
    if orientation = 0 then
      TFtScrollBar(scrollbar_widget).Orientation := ftoHorizontal
    else
      TFtScrollBar(scrollbar_widget).Orientation := ftoVertical;
  end;
end;

function ft_scroll_bar_get_orientation(scrollbar_widget: Pointer): cint32; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) and (TFtScrollBar(scrollbar_widget).Orientation = ftoVertical) then
    Result := 1
  else
    Result := 0;
end;

procedure ft_scroll_bar_set_range(scrollbar_widget: Pointer; min, max, page_size: Double); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    TFtScrollBar(scrollbar_widget).SetRange(min, max, page_size);
end;

procedure ft_scroll_bar_set_value(scrollbar_widget: Pointer; value: Double); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    TFtScrollBar(scrollbar_widget).Value := value;
end;

function ft_scroll_bar_get_value(scrollbar_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    Result := TFtScrollBar(scrollbar_widget).Value
  else
    Result := 0.0;
end;

function ft_scroll_bar_get_min(scrollbar_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    Result := TFtScrollBar(scrollbar_widget).Min
  else
    Result := 0.0;
end;

function ft_scroll_bar_get_max(scrollbar_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    Result := TFtScrollBar(scrollbar_widget).Max
  else
    Result := 0.0;
end;

function ft_scroll_bar_get_page_size(scrollbar_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    Result := TFtScrollBar(scrollbar_widget).PageSize
  else
    Result := 0.0;
end;

procedure ft_scroll_bar_set_step(scrollbar_widget: Pointer; step: Double); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    TFtScrollBar(scrollbar_widget).Step := step;
end;

function ft_scroll_bar_get_step(scrollbar_widget: Pointer): Double; cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    Result := TFtScrollBar(scrollbar_widget).Step
  else
    Result := 0.0;
end;

procedure ft_scroll_bar_on_scroll(scrollbar_widget: Pointer; callback: TFtScrollCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
  begin
    CabiRelayFor(TFtWidget(scrollbar_widget)).ScrollCb := callback;
    CabiRelayFor(TFtWidget(scrollbar_widget)).ScrollUd := user_data;
    if Assigned(callback) then
      TFtScrollBar(scrollbar_widget).OnScroll := @CabiRelayFor(TFtWidget(scrollbar_widget)).HandleScroll
    else
      TFtScrollBar(scrollbar_widget).OnScroll := nil;
  end;
end;

procedure ft_scroll_bar_set_corner_radius(scrollbar_widget: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(scrollbar_widget) and (TObject(scrollbar_widget) is TFtScrollBar) then
    TFtScrollBar(scrollbar_widget).CornerRadius := radius;
end;

{ Container Widgets (Scrollable Frame Box) }

function ft_container_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  cont: TFtContainer;
begin
  AdjustChildCoordinates(parent, x, y);
  cont := TFtContainer.Create(TFtWidget(parent));
  cont.X := x;
  cont.Y := y;
  cont.Width := w;
  cont.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(cont);
end;

function ft_panel_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  pan: TFtPanel;
begin
  AdjustChildCoordinates(parent, x, y);
  pan := TFtPanel.Create(TFtWidget(parent));
  pan.X := x;
  pan.Y := y;
  pan.Width := w;
  pan.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(pan);
end;

procedure ft_container_set_scrollbar_mode(container: Pointer; mode: cint32); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    case mode of
      0: TFtContainer(container).ScrollBarMode := ftsbmNone;
      1: TFtContainer(container).ScrollBarMode := ftsbmHorizontalOnly;
      2: TFtContainer(container).ScrollBarMode := ftsbmVerticalOnly;
      3: TFtContainer(container).ScrollBarMode := ftsbmAutoBoth;
    else
      TFtContainer(container).ScrollBarMode := ftsbmAutoBoth;
    end;
  end;
end;

function ft_container_get_scrollbar_mode(container: Pointer): cint32; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := Ord(TFtContainer(container).ScrollBarMode)
  else
    Result := 0;
end;

procedure ft_container_set_content_size(container: Pointer; width, height: Double); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).SetContentSize(width, height);
end;

procedure ft_container_get_content_size(container: Pointer; width, height: PDouble); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    if Assigned(width) then width^ := TFtContainer(container).ContentWidth;
    if Assigned(height) then height^ := TFtContainer(container).ContentHeight;
  end;
end;

procedure ft_container_set_scroll_pos(container: Pointer; scroll_x, scroll_y: Double); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).SetScrollPos(scroll_x, scroll_y);
end;

function ft_container_get_scroll_x(container: Pointer): Double; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).ScrollX
  else
    Result := 0.0;
end;

function ft_container_get_scroll_y(container: Pointer): Double; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).ScrollY
  else
    Result := 0.0;
end;

procedure ft_container_set_corner_radius(container: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).CornerRadius := radius;
end;

function ft_container_get_corner_radius(container: Pointer): Double; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).CornerRadius
  else
    Result := -1.0;
end;

procedure ft_container_set_backdrop_blur(container: Pointer; radius: cdouble); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).BackdropBlur := radius;
end;

function ft_container_get_backdrop_blur(container: Pointer): cdouble; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).BackdropBlur
  else
    Result := 0.0;
end;

procedure ft_container_set_padding(container: Pointer; pad_x, pad_y: Double); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).SetPadding(pad_x, pad_y);
end;

procedure ft_container_set_draw_frame(container: Pointer; draw_frame: cint32); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).DrawFrame := (draw_frame <> 0);
end;

function ft_container_get_draw_frame(container: Pointer): cint32; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) and TFtContainer(container).DrawFrame then
    Result := 1
  else
    Result := 0;
end;

procedure ft_container_set_draw_focus_ring(container: Pointer; draw_focus_ring: cint32); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).DrawFocusRing := (draw_focus_ring <> 0);
end;

function ft_container_get_draw_focus_ring(container: Pointer): cint32; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) and TFtContainer(container).DrawFocusRing then
    Result := 1
  else
    Result := 0;
end;

procedure ft_container_set_auto_content_size(container: Pointer; auto_size: cint32); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    TFtContainer(container).AutoContentSize := (auto_size <> 0);
    TFtContainer(container).UpdateScrollBars();
    TFtContainer(container).Invalidate();
  end;
end;

function ft_container_get_auto_content_size(container: Pointer): cint32; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) and TFtContainer(container).AutoContentSize then
    Result := 1
  else
    Result := 0;
end;

function ft_container_get_vscrollbar(container: Pointer): Pointer; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := Pointer(TFtContainer(container).VScrollBar)
  else
    Result := nil;
end;

function ft_container_get_hscrollbar(container: Pointer): Pointer; cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := Pointer(TFtContainer(container).HScrollBar)
  else
    Result := nil;
end;

procedure ft_container_on_scroll(container: Pointer; callback: TFtScrollCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    CabiRelayFor(TFtWidget(container)).ScrollCb := callback;
    CabiRelayFor(TFtWidget(container)).ScrollUd := user_data;
    if Assigned(callback) then
      TFtContainer(container).OnScroll := @CabiRelayFor(TFtWidget(container)).HandleScroll
    else
      TFtContainer(container).OnScroll := nil;
  end;
end;

procedure ft_container_get_client_rect(container: Pointer; x, y, w, h: PDouble); cdecl; export;
var
  cx, cy, cw, ch: Double;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    TFtContainer(container).GetClientRect(cx, cy, cw, ch);
    if Assigned(x) then x^ := cx;
    if Assigned(y) then y^ := cy;
    if Assigned(w) then w^ := cw;
    if Assigned(h) then h^ := ch;
  end;
end;

procedure ft_container_get_render_area(container: Pointer; x, y, w, h, radius: PDouble); cdecl; export;
var
  rx, ry, rw, rh, rrad: Double;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
  begin
    TFtContainer(container).GetRenderArea(rx, ry, rw, rh, rrad);
    if Assigned(x) then x^ := rx;
    if Assigned(y) then y^ := ry;
    if Assigned(w) then w^ := rw;
    if Assigned(h) then h^ := rh;
    if Assigned(radius) then radius^ := rrad;
  end;
end;

function ft_container_get_inner_radius(container: Pointer): cdouble; cdecl; export;
begin
  Result := 0.0;
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).GetInnerRadius();
end;

function ft_container_get_effective_corner_radius(container: Pointer): cdouble; cdecl; export;
begin
  Result := 0.0;
  if Assigned(container) and (TObject(container) is TFtContainer) then
    Result := TFtContainer(container).GetEffectiveCornerRadius();
end;

procedure ft_container_update_scrollbars(container: Pointer); cdecl; export;
begin
  if Assigned(container) and (TObject(container) is TFtContainer) then
    TFtContainer(container).UpdateScrollBars();
end;

{ ── Micro-Flexbox Layouts ── }

function ft_flex_box_create(parent: Pointer; x, y, w, h: cint32; direction: cint32): Pointer; cdecl; export;
var
  fb: TFtFlexBox;
begin
  AdjustChildCoordinates(parent, x, y);
  fb := TFtFlexBox.Create(TFtWidget(parent));
  fb.SetBounds(x, y, w, h);
  if direction = 1 then
    fb.Direction := ftfdColumn
  else
    fb.Direction := ftfdRow;
  Result := fb;
end;

function ft_hbox_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  hb: TFtHBox;
begin
  AdjustChildCoordinates(parent, x, y);
  hb := TFtHBox.Create(TFtWidget(parent));
  hb.SetBounds(x, y, w, h);
  Result := hb;
end;

function ft_vbox_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  vb: TFtVBox;
begin
  AdjustChildCoordinates(parent, x, y);
  vb := TFtVBox.Create(TFtWidget(parent));
  vb.SetBounds(x, y, w, h);
  Result := vb;
end;

function ft_floating_bar_create(parent: Pointer; anchor_mode: cint32; w, h: cint32): Pointer; cdecl; export;
var
  fb: TFtFloatingBar;
begin
  fb := TFtFloatingBar.Create(TFtWidget(parent));
  if (anchor_mode >= 0) and (anchor_mode <= Ord(High(TFtAnchorMode))) then
    fb.AnchorMode := TFtAnchorMode(anchor_mode);
  fb.SetBounds(fb.X, fb.Y, w, h);
  fb.UpdateAnchor();
  Result := fb;
end;

procedure ft_floating_bar_set_anchor(bar: Pointer; anchor_mode: cint32); cdecl; export;
begin
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
    if (anchor_mode >= 0) and (anchor_mode <= Ord(High(TFtAnchorMode))) then
      TFtFloatingBar(bar).AnchorMode := TFtAnchorMode(anchor_mode);
end;

function ft_floating_bar_get_anchor(bar: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
    Result := Ord(TFtFloatingBar(bar).AnchorMode);
end;

procedure ft_floating_bar_set_margins(bar: Pointer; margin_x, margin_y: Double); cdecl; export;
begin
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
  begin
    TFtFloatingBar(bar).MarginX := margin_x;
    TFtFloatingBar(bar).MarginY := margin_y;
  end;
end;

procedure ft_floating_bar_get_margins(bar: Pointer; margin_x, margin_y: PDouble); cdecl; export;
begin
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
  begin
    if Assigned(margin_x) then margin_x^ := TFtFloatingBar(bar).MarginX;
    if Assigned(margin_y) then margin_y^ := TFtFloatingBar(bar).MarginY;
  end;
end;

procedure ft_floating_bar_set_auto_anchor(bar: Pointer; auto_anchor: cint32); cdecl; export;
begin
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
    TFtFloatingBar(bar).AutoAnchor := (auto_anchor <> 0);
end;

function ft_floating_bar_get_auto_anchor(bar: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
    if TFtFloatingBar(bar).AutoAnchor then Result := 1;
end;

procedure ft_floating_bar_update_anchor(bar: Pointer); cdecl; export;
begin
  if Assigned(bar) and (TObject(bar) is TFtFloatingBar) then
    TFtFloatingBar(bar).UpdateAnchor();
end;

function ft_spacer_create(parent: Pointer): Pointer; cdecl; export;
begin
  Result := TFtSpacer.Create(TFtWidget(parent));
end;

procedure ft_flex_box_set_direction(flexbox: Pointer; direction: cint32); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
  begin
    if direction = 1 then
      TFtFlexBox(flexbox).Direction := ftfdColumn
    else
      TFtFlexBox(flexbox).Direction := ftfdRow;
  end;
end;

function ft_flex_box_get_direction(flexbox: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := Ord(TFtFlexBox(flexbox).Direction);
end;

procedure ft_flex_box_set_wrap(flexbox: Pointer; wrap: cint32); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
  begin
    case wrap of
      0: TFtFlexBox(flexbox).Wrap := ftfwNoWrap;
      1: TFtFlexBox(flexbox).Wrap := ftfwWrap;
      2: TFtFlexBox(flexbox).Wrap := ftfwWrapReverse;
    end;
  end;
end;

function ft_flex_box_get_wrap(flexbox: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := Ord(TFtFlexBox(flexbox).Wrap);
end;

procedure ft_flex_box_set_justify_content(flexbox: Pointer; justify: cint32); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
  begin
    if (justify >= 0) and (justify <= 5) then
      TFtFlexBox(flexbox).JustifyContent := TFtJustifyContent(justify);
  end;
end;

function ft_flex_box_get_justify_content(flexbox: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := Ord(TFtFlexBox(flexbox).JustifyContent);
end;

procedure ft_flex_box_set_align_items(flexbox: Pointer; align: cint32); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
  begin
    if (align >= 0) and (align <= 3) then
      TFtFlexBox(flexbox).AlignItems := TFtAlignItems(align);
  end;
end;

function ft_flex_box_get_align_items(flexbox: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := Ord(TFtFlexBox(flexbox).AlignItems);
end;

procedure ft_flex_box_set_gap(flexbox: Pointer; gap: Double); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    TFtFlexBox(flexbox).Gap := gap;
end;

function ft_flex_box_get_gap(flexbox: Pointer): Double; cdecl; export;
begin
  Result := 0.0;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := TFtFlexBox(flexbox).Gap;
end;

procedure ft_flex_box_update_layout(flexbox: Pointer); cdecl; export;
begin
  if Assigned(flexbox) and (TObject(flexbox) is TFtWidget) then
    TFtWidget(flexbox).UpdateLayout();
end;

procedure ft_widget_set_flex_grow(widget: Pointer; grow: Double); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).FlexGrow := grow;
end;

function ft_widget_get_flex_grow(widget: Pointer): Double; cdecl; export;
begin
  Result := 0.0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).FlexGrow;
end;

procedure ft_widget_set_flex_shrink(widget: Pointer; shrink: Double); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).FlexShrink := shrink;
end;

function ft_widget_get_flex_shrink(widget: Pointer): Double; cdecl; export;
begin
  Result := 1.0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).FlexShrink;
end;

procedure ft_widget_set_flex_basis(widget: Pointer; basis: Double); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).FlexBasis := basis;
end;

function ft_widget_get_flex_basis(widget: Pointer): Double; cdecl; export;
begin
  Result := -1.0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).FlexBasis;
end;

procedure ft_widget_set_align_self(widget: Pointer; align_self: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    if (align_self >= 0) and (align_self <= 4) then
      TFtWidget(widget).AlignSelf := TFtAlignSelf(align_self);
  end;
end;

function ft_widget_get_align_self(widget: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := Ord(TFtWidget(widget).AlignSelf);
end;

procedure ft_widget_set_margin(widget: Pointer; left, top, right, bottom: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).SetMargin(left, top, right, bottom);
end;

procedure ft_widget_set_margin_all(widget: Pointer; margin: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).SetMarginAll(margin);
end;

procedure ft_widget_set_grid_cell(widget: Pointer; col, row, col_span, row_span: cint32); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).SetGridCell(col, row, col_span, row_span);
end;

function ft_widget_get_grid_col(widget: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).GridColumn;
end;

function ft_widget_get_grid_row(widget: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).GridRow;
end;

function ft_widget_get_grid_col_span(widget: Pointer): cint32; cdecl; export;
begin
  Result := 1;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).GridColSpan;
end;

function ft_widget_get_grid_row_span(widget: Pointer): cint32; cdecl; export;
begin
  Result := 1;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).GridRowSpan;
end;

function ft_flex_box_add_splitter(flexbox: Pointer): Pointer; cdecl; export;
begin
  Result := nil;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := TFtFlexBox(flexbox).AddSplitter();
end;

function ft_flex_splitter_create(flexbox: Pointer; splitter_size: Double): Pointer; cdecl; export;
begin
  Result := nil;
  if Assigned(flexbox) and (TObject(flexbox) is TFtFlexBox) then
    Result := TFtFlexBox(flexbox).AddSplitter(splitter_size);
end;

function ft_grid_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  grid: TFtGrid;
begin
  AdjustChildCoordinates(parent, x, y);
  grid := TFtGrid.Create(TFtWidget(parent));
  grid.SetBounds(x, y, w, h);
  Result := grid;
end;

procedure ft_grid_set_column_count(grid: Pointer; count: cint32); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).ColumnCount := count;
end;

procedure ft_grid_set_row_count(grid: Pointer; count: cint32); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).RowCount := count;
end;

function ft_grid_get_column_count(grid: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    Result := TFtGrid(grid).ColumnCount;
end;

function ft_grid_get_row_count(grid: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    Result := TFtGrid(grid).RowCount;
end;

procedure ft_grid_set_gaps(grid: Pointer; col_gap, row_gap: Double); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
  begin
    TFtGrid(grid).ColumnGap := col_gap;
    TFtGrid(grid).RowGap := row_gap;
  end;
end;

procedure ft_grid_set_column_fixed(grid: Pointer; col: cint32; width: Double); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetColumnFixed(col, width);
end;

procedure ft_grid_set_column_flex(grid: Pointer; col: cint32; weight: Double); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetColumnFlex(col, weight);
end;

procedure ft_grid_set_column_auto(grid: Pointer; col: cint32); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetColumnAuto(col);
end;

procedure ft_grid_set_row_fixed(grid: Pointer; row: cint32; height: Double); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetRowFixed(row, height);
end;

procedure ft_grid_set_row_flex(grid: Pointer; row: cint32; weight: Double); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetRowFlex(row, weight);
end;

procedure ft_grid_set_row_auto(grid: Pointer; row: cint32); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).SetRowAuto(row);
end;

procedure ft_grid_set_column_template(grid: Pointer; tmpl: PChar); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) and Assigned(tmpl) then
    TFtGrid(grid).SetColumnTemplate(string(tmpl));
end;

procedure ft_grid_set_row_template(grid: Pointer; tmpl: PChar); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) and Assigned(tmpl) then
    TFtGrid(grid).SetRowTemplate(string(tmpl));
end;

procedure ft_grid_add_widget(grid: Pointer; widget: Pointer; col, row, col_span, row_span: cint32); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) and
     Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtGrid(grid).AddWidget(TFtWidget(widget), col, row, col_span, row_span);
end;

procedure ft_grid_update_layout(grid: Pointer); cdecl; export;
begin
  if Assigned(grid) and (TObject(grid) is TFtGrid) then
    TFtGrid(grid).UpdateLayout();
end;

function ft_form_grid_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  fg: TFtFormGrid;
begin
  AdjustChildCoordinates(parent, x, y);
  fg := TFtFormGrid.Create(TFtWidget(parent));
  fg.SetBounds(x, y, w, h);
  Result := fg;
end;

function ft_form_grid_add_row(form_grid: Pointer; label_text: PChar; control: Pointer): Pointer; cdecl; export;
var
  lbl: TFtLabel;
  txt: string;
begin
  Result := nil;
  if Assigned(form_grid) and (TObject(form_grid) is TFtFormGrid) then
  begin
    if Assigned(label_text) then txt := string(label_text) else txt := '';
    lbl := TFtFormGrid(form_grid).AddRow(txt, TFtWidget(control));
    Result := lbl;
  end;
end;

procedure ft_form_grid_add_row_widgets(form_grid: Pointer; label_widget, control_widget: Pointer); cdecl; export;
begin
  if Assigned(form_grid) and (TObject(form_grid) is TFtFormGrid) then
    TFtFormGrid(form_grid).AddRowWidgets(TFtWidget(label_widget), TFtWidget(control_widget));
end;

procedure ft_form_grid_add_spanned(form_grid: Pointer; control: Pointer); cdecl; export;
begin
  if Assigned(form_grid) and (TObject(form_grid) is TFtFormGrid) and
     Assigned(control) and (TObject(control) is TFtWidget) then
    TFtFormGrid(form_grid).AddSpanned(TFtWidget(control));
end;

function ft_form_grid_add_section(form_grid: Pointer; title: PChar): Pointer; cdecl; export;
var
  lbl: TFtLabel;
  txt: string;
begin
  Result := nil;
  if Assigned(form_grid) and (TObject(form_grid) is TFtFormGrid) then
  begin
    if Assigned(title) then txt := string(title) else txt := '';
    lbl := TFtFormGrid(form_grid).AddSectionHeader(txt);
    Result := lbl;
  end;
end;

function ft_size_group_create(mode: cint32): Pointer; cdecl; export;
var
  sgMode: TFtSizeGroupMode;
begin
  case mode of
    1: sgMode := ftsgVertical;
    2: sgMode := ftsgBoth;
    else sgMode := ftsgHorizontal;
  end;
  Result := TFtSizeGroup.Create(sgMode);
end;

procedure ft_size_group_destroy(group: Pointer); cdecl; export;
begin
  if Assigned(group) and (TObject(group) is TFtSizeGroup) then
    TFtSizeGroup(group).Free();
end;

procedure ft_size_group_add_widget(group: Pointer; widget: Pointer); cdecl; export;
begin
  if Assigned(group) and (TObject(group) is TFtSizeGroup) and
     Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtSizeGroup(group).AddWidget(TFtWidget(widget));
end;

procedure ft_size_group_remove_widget(group: Pointer; widget: Pointer); cdecl; export;
begin
  if Assigned(group) and (TObject(group) is TFtSizeGroup) and
     Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtSizeGroup(group).RemoveWidget(TFtWidget(widget));
end;

procedure ft_size_group_synchronize(group: Pointer); cdecl; export;
begin
  if Assigned(group) and (TObject(group) is TFtSizeGroup) then
    TFtSizeGroup(group).Synchronize();
end;

procedure ft_window_set_layout(window: Pointer; layout: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
  begin
    if Assigned(layout) and (TObject(layout) is TFtWidget) then
      TFtCustomWindow(window).SetRootLayout(TFtWidget(layout))
    else
      TFtCustomWindow(window).SetRootLayout(nil);
  end;
end;

function ft_system_font_get(): PChar; cdecl; export;
begin
  gLastSystemFontDesc := FtGetSystemFont().FontDesc;
  Result := PChar(gLastSystemFontDesc);
end;

procedure ft_system_font_set(desc: PChar); cdecl; export;
begin
  if Assigned(desc) then
    FtFontManager().DefaultFontDesc := StrPas(desc);
end;

procedure ft_widget_set_font(widget: Pointer; font_desc: PChar); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    if Assigned(font_desc) then
      TFtWidget(widget).FontDesc := StrPas(font_desc)
    else
      TFtWidget(widget).FontDesc := '';
  end;
end;

function ft_widget_get_font(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastWidgetFontDesc := TFtWidget(widget).FontDesc;
    Result := PChar(gLastWidgetFontDesc);
  end
  else
    Result := nil;
end;

function ft_screen_dpi_get(): Double; cdecl; export;
begin
  Result := FtGetScreenDPI();
end;

procedure ft_screen_dpi_set(dpi: Double); cdecl; export;
begin
  FtSetScreenDPI(dpi);
end;

function ft_screen_get_width(): cint32; cdecl; export;
begin
  Result := FtGetScreenWidth();
end;

function ft_screen_get_height(): cint32; cdecl; export;
begin
  Result := FtGetScreenHeight();
end;

procedure ft_register_event_filter(filter: TFtEventFilterFunc); cdecl; export;
begin
  CabiRegisterEventFilter(filter);
end;

procedure ft_set_tick_callback(callback: TFtTickCallback; user_data: Pointer); cdecl; export;
begin
  CabiSetTickCallback(callback, user_data);
end;

procedure ft_set_timer(interval_ms: cint32; callback: TFtTickCallback; user_data: Pointer); cdecl; export;
begin
  CabiSetTimer(interval_ms, callback, user_data);
end;

function ft_backend_get_connection(): Pointer; cdecl; export;
begin
  Result := GConnection;
end;

function ft_backend_get_screen(): Pointer; cdecl; export;
begin
  Result := GScreen;
end;

function ft_backend_get_key_symbols(): Pointer; cdecl; export;
begin
  Result := GKeySymbols;
end;

{ Font objects for direct canvas text drawing }

function ft_font_create(desc: PChar): Pointer; cdecl; export;
begin
  if (desc = nil) or (desc^ = #0) then
    Result := Pointer(FtGetSystemFont())
  else
    Result := Pointer(FloriaFontManager().GetFont(string(AnsiString(desc))));
end;

function ft_font_ascii_advance(font: Pointer; ch: cint32): cdouble; cdecl; export;
var
  f: TFtFont;
  s: string;
begin
  if Assigned(font) and (TObject(font) is TFtFont) then f := TFtFont(font) else f := FtGetSystemFont();
  if Assigned(f) then
  begin
    s := Chr(ch);
    Result := f.GetTextWidth(s);
  end
  else
    Result := 0.0;
end;

function ft_font_text_width(font: Pointer; text: PChar): cdouble; cdecl; export;
var
  f: TFtFont;
begin
  if Assigned(font) and (TObject(font) is TFtFont) then f := TFtFont(font) else f := FtGetSystemFont();
  if Assigned(f) and Assigned(text) then
    Result := f.GetTextWidth(string(AnsiString(text)))
  else
    Result := 0.0;
end;

procedure ft_font_get_metrics(font: Pointer; out ascent, descent, height, maxAdvance: cdouble); cdecl; export;
var
  f: TFtFont;
  s: string;
begin
  if Assigned(font) and (TObject(font) is TFtFont) then f := TFtFont(font) else f := FtGetSystemFont();
  if Assigned(f) then
  begin
    ascent := f.Ascent;
    descent := f.Descent;
    height := f.Height;
    maxAdvance := f.GetTextWidth('M');
  end
  else
  begin
    ascent := 0.0;
    descent := 0.0;
    height := 0.0;
    maxAdvance := 0.0;
  end;
end;

function ft_font_gamma_get(): Double; cdecl; export;
begin
  Result := FtGetFontGamma();
end;

procedure ft_font_gamma_set(gamma: Double); cdecl; export;
begin
  FtSetFontGamma(gamma);
end;

function ft_theme_set(theme_name: PChar): cint32; cdecl; export;
begin
  if Assigned(theme_name) and FtSetTheme(StrPas(theme_name)) then
    Result := 1
  else
    Result := 0;
end;

function ft_theme_get(): PChar; cdecl; export;
begin
  gLastThemeName := FtGetThemeName();
  Result := PChar(gLastThemeName);
end;

function ft_theme_get_available(): PChar; cdecl; export;
begin
  gLastAvailableThemes := FtGetAvailableThemes();
  Result := PChar(gLastAvailableThemes);
end;

function ft_theme_load_file(filepath: PChar): cint32; cdecl; export;
begin
  if Assigned(filepath) and FtThemeLoadFile(StrPas(filepath)) then
    Result := 1
  else
    Result := 0;
end;

function ft_theme_load_dir(dirpath: PChar): cint32; cdecl; export;
begin
  if Assigned(dirpath) then
    Result := FtThemeLoadDir(StrPas(dirpath))
  else
    Result := 0;
end;

procedure ft_theme_set_dark_mode(enabled: cint32); cdecl; export;
begin
  FtSetDarkMode(enabled <> 0);
end;

function ft_theme_get_dark_mode(): cint32; cdecl; export;
begin
  if FtGetDarkMode() then
    Result := 1
  else
    Result := 0;
end;

function ft_theme_is_explicit_dark_mode(): cint32; cdecl; export;
begin
  if FtThemeIsExplicitDarkMode() then
    Result := 1
  else
    Result := 0;
end;

function ft_theme_has_dark_mode(theme_name: PChar): cint32; cdecl; export;
begin
  if Assigned(theme_name) and FtThemeHasDarkMode(StrPas(theme_name)) then
    Result := 1
  else
    Result := 0;
end;

procedure ft_theme_set_corner_radius(radius: Double); cdecl; export;
begin
  FtSetCornerRadius(radius);
end;

function ft_theme_get_corner_radius(): Double; cdecl; export;
begin
  Result := FtGetCornerRadius();
end;

procedure ft_theme_set_shadow(enabled: cint32); cdecl; export;
begin
  FtSetEnableShadow(enabled <> 0);
end;

function ft_theme_get_shadow(): cint32; cdecl; export;
begin
  if FtGetEnableShadow() then
    Result := 1
  else
    Result := 0;
end;

{ Main Menu C API }

function ft_main_menu_create(window: Pointer): Pointer; cdecl; export;
var
  menu: TFtMainMenu;
begin
  menu := TFtMainMenu.Create(TFtWidget(window));
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).MainMenu := menu;
  Result := Pointer(menu);
end;

function ft_main_menu_add_menu(main_menu: Pointer; caption: PChar): Pointer; cdecl; export;
begin
  if Assigned(main_menu) and (TObject(main_menu) is TFtMainMenu) then
    Result := Pointer(TFtMainMenu(main_menu).AddMenu(StrPas(caption)))
  else
    Result := nil;
end;

function ft_main_menu_add_item(main_menu: Pointer; caption: PChar; popup_menu: Pointer): Pointer; cdecl; export;
begin
  if Assigned(main_menu) and (TObject(main_menu) is TFtMainMenu) then
    Result := Pointer(TFtMainMenu(main_menu).AddItem(StrPas(caption), TFtContextMenu(popup_menu)))
  else
    Result := nil;
end;

function ft_main_menu_item_count(main_menu: Pointer): cint32; cdecl; export;
begin
  if Assigned(main_menu) and (TObject(main_menu) is TFtMainMenu) then
    Result := TFtMainMenu(main_menu).ItemCount()
  else
    Result := 0;
end;

function ft_main_menu_get_item(main_menu: Pointer; index: cint32): Pointer; cdecl; export;
begin
  if Assigned(main_menu) and (TObject(main_menu) is TFtMainMenu) then
    Result := Pointer(TFtMainMenu(main_menu).GetItem(index))
  else
    Result := nil;
end;

procedure ft_main_menu_close(main_menu: Pointer); cdecl; export;
begin
  if Assigned(main_menu) and (TObject(main_menu) is TFtMainMenu) then
    TFtMainMenu(main_menu).CloseMenu();
end;

{ Pop-up / Context Menu C API }

function ft_context_menu_create(parent: Pointer): Pointer; cdecl; export;
var
  pop: TFtContextMenu;
begin
  pop := TFtContextMenu.Create(TFtWidget(parent));
  Result := Pointer(pop);
end;

function ft_context_menu_add_item(popup_menu: Pointer; caption: PChar; callback: TFtMenuCallback; user_data: Pointer): Pointer; cdecl; export;
var
  mi: TFtMenuItem;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
  begin
    mi := TFtContextMenu(popup_menu).AddItem(StrPas(caption));
    CabiBindMenuItem(mi, callback, user_data);
    Result := Pointer(mi);
  end
  else
    Result := nil;
end;

function ft_context_menu_add_check_item(popup_menu: Pointer; caption: PChar; checked: cint32; callback: TFtMenuCallback; user_data: Pointer): Pointer; cdecl; export;
var
  mi: TFtMenuItem;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
  begin
    mi := TFtContextMenu(popup_menu).AddCheckItem(StrPas(caption), checked <> 0);
    CabiBindMenuItem(mi, callback, user_data);
    Result := Pointer(mi);
  end
  else
    Result := nil;
end;

function ft_context_menu_add_separator(popup_menu: Pointer): Pointer; cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
    Result := Pointer(TFtContextMenu(popup_menu).AddSeparator())
  else
    Result := nil;
end;

function ft_context_menu_add_submenu(popup_menu: Pointer; caption: PChar; submenu: Pointer): Pointer; cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
    Result := Pointer(TFtContextMenu(popup_menu).AddSubMenu(StrPas(caption), TFtContextMenu(submenu)))
  else
    Result := nil;
end;

function ft_context_menu_item_count(popup_menu: Pointer): cint32; cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
    Result := TFtContextMenu(popup_menu).ItemCount()
  else
    Result := 0;
end;

function ft_context_menu_get_item(popup_menu: Pointer; index: cint32): Pointer; cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
    Result := Pointer(TFtContextMenu(popup_menu).GetItem(index))
  else
    Result := nil;
end;

procedure ft_context_menu_show(popup_menu: Pointer; x, y: cint32); cdecl; export;
var
  menu: TFtContextMenu;
  rootWin: TFtWidget;
  pt: TPoint;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
  begin
    menu := TFtContextMenu(popup_menu);
    if Assigned(menu.OwnerWidget) then
    begin
      rootWin := menu.OwnerWidget.GetRootWidget();
      if Assigned(rootWin) and (rootWin is TFtCustomWindow) then
      begin
        pt := TFtCustomWindow(rootWin).ClientToScreen(x, y);
        x := pt.X;
        y := pt.Y;
      end;
    end;
    menu.Popup(x, y);
  end;
end;

procedure ft_context_menu_close(popup_menu: Pointer); cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
    TFtContextMenu(popup_menu).Close();
end;

procedure ft_context_menu_clear(popup_menu: Pointer); cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
  begin
    CabiRelayFor(TFtWidget(popup_menu)).ClearMenuRelays();
    TFtContextMenu(popup_menu).Clear();
  end;
end;

procedure ft_context_menu_set_corner_radius(popup_menu: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
  begin
    TFtContextMenu(popup_menu).CornerRadius := radius;
    TFtContextMenu(popup_menu).Invalidate();
  end;
end;

procedure ft_menu_plate_draw(canvas: Pointer; x, y, w, h: Double; radius: Double; dark_mode: cint32); cdecl; export;
var
  theme: TFtTheme;
  rad: Double;
  savedDm: Boolean;
begin
  if canvas = nil then Exit;
  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := (dark_mode <> 0);
    if radius >= 0.0 then rad := radius else rad := 6.0;
    theme.DrawPopupMenuPlate(TFtCanvas(canvas), Round(x), Round(y), Round(w), Round(h), rad);
  finally
    theme.DarkMode := savedDm;
  end;
end;

procedure ft_menu_header_draw(canvas: Pointer; x, y, w, h: Double; title: PChar; dark_mode: cint32); cdecl; export;
var
  theme: TFtTheme;
  titleStr: string;
  savedDm: Boolean;
begin
  if canvas = nil then Exit;
  if Assigned(title) then titleStr := StrPas(title) else titleStr := '';
  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := (dark_mode <> 0);
    theme.DrawMenuHeader(TFtCanvas(canvas), Round(x), Round(y), Round(w), Round(h), titleStr);
  finally
    theme.DarkMode := savedDm;
  end;
end;

procedure ft_menu_item_draw(canvas: Pointer; x, y, w, h: Double;
                            caption: PChar; shortcut: PChar; icon: PChar;
                            hovered, enabled, checked, dark_mode: cint32); cdecl; export;
var
  theme: TFtTheme;
  capStr, shortStr, iconStr: string;
  savedDm: Boolean;
begin
  if canvas = nil then Exit;
  if Assigned(caption) then capStr := StrPas(caption) else capStr := '';
  if Assigned(shortcut) then shortStr := StrPas(shortcut) else shortStr := '';
  if Assigned(icon) then iconStr := StrPas(icon) else iconStr := '';

  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := (dark_mode <> 0);
    theme.DrawPopupMenuItem(TFtCanvas(canvas), Round(x), Round(y), Round(w), Round(h),
                            capStr, shortStr, nil,
                            hovered <> 0, enabled <> 0, checked <> 0, False, iconStr);
  finally
    theme.DarkMode := savedDm;
  end;
end;

procedure ft_menu_separator_draw(canvas: Pointer; x, y, w: Double; dark_mode: cint32); cdecl; export;
var
  theme: TFtTheme;
  savedDm: Boolean;
begin
  if canvas = nil then Exit;
  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := (dark_mode <> 0);
    theme.DrawMenuSeparator(TFtCanvas(canvas), Round(x), Round(y), Round(w));
  finally
    theme.DarkMode := savedDm;
  end;
end;

procedure ft_theme_get_menu_color(color_kind: cint32; dark_mode: cint32; out_r, out_g, out_b: PDouble); cdecl; export;
var
  theme: TFtTheme;
  savedDm: Boolean;
  col: TFtRgbColor;
begin
  if (out_r = nil) or (out_g = nil) or (out_b = nil) then Exit;
  theme := FtGetTheme();
  savedDm := theme.DarkMode;
  try
    theme.DarkMode := (dark_mode <> 0);
    case color_kind of
      0: col := theme.GetMenuBackground();
      1: col := theme.GetMenuBorder();
      2: col := theme.GetMenuHoverBackground();
      3: col := theme.GetMenuHoverTextColor();
      4: col := theme.GetMenuTextColor();
      5: col := theme.GetMenuSeparatorColor();
      6: col := theme.GetMenuDisabledTextColor();
    else
      col := theme.GetMenuTextColor();
    end;
    out_r^ := col.R;
    out_g^ := col.G;
    out_b^ := col.B;
  finally
    theme.DarkMode := savedDm;
  end;
end;

{ Menu Items C API }

procedure ft_menu_item_set_text(item: Pointer; caption: PChar); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Text := StrPas(caption);
end;

function ft_menu_item_get_text(item: Pointer): PChar; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
  begin
    gLastMenuCaption := TFtMenuItem(item).Text;
    Result := PChar(gLastMenuCaption);
  end
  else
    Result := nil;
end;

procedure ft_menu_item_set_shortcut(item: Pointer; shortcut: PChar); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Shortcut := StrPas(shortcut);
end;

function ft_menu_item_get_shortcut(item: Pointer): PChar; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
  begin
    gLastMenuShortcut := TFtMenuItem(item).Shortcut;
    Result := PChar(gLastMenuShortcut);
  end
  else
    Result := nil;
end;

procedure ft_menu_item_set_enabled(item: Pointer; enabled: cint32); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Enabled := (enabled <> 0);
end;

function ft_menu_item_get_enabled(item: Pointer): cint32; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) and TFtMenuItem(item).Enabled then
    Result := 1
  else
    Result := 0;
end;

procedure ft_menu_item_set_checked(item: Pointer; checked: cint32); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Checked := (checked <> 0);
end;

function ft_menu_item_get_checked(item: Pointer): cint32; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) and TFtMenuItem(item).Checked then
    Result := 1
  else
    Result := 0;
end;

procedure ft_menu_item_set_checkable(item: Pointer; checkable: cint32); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Checkable := (checkable <> 0);
end;

function ft_menu_item_get_checkable(item: Pointer): cint32; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) and TFtMenuItem(item).Checkable then
    Result := 1
  else
    Result := 0;
end;

procedure ft_menu_item_set_submenu(item: Pointer; submenu: Pointer); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).SubMenu := TFtContextMenu(submenu);
end;

function ft_menu_item_get_submenu(item: Pointer): Pointer; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    Result := Pointer(TFtMenuItem(item).SubMenu)
  else
    Result := nil;
end;

procedure ft_menu_item_on_click(item: Pointer; callback: TFtMenuCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
  begin
    CabiBindMenuItem(TFtMenuItem(item), callback, user_data);
  end;
end;

procedure ft_menu_item_set_tag(item: Pointer; tag: cint64); cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    TFtMenuItem(item).Tag := tag;
end;

function ft_menu_item_get_tag(item: Pointer): cint64; cdecl; export;
begin
  if Assigned(item) and (TObject(item) is TFtMenuItem) then
    Result := TFtMenuItem(item).Tag
  else
    Result := 0;
end;

{ Context Menu and Window Attachment C API }

procedure ft_widget_set_context_menu(widget: Pointer; popup_menu: Pointer); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    TFtWidget(widget).ContextMenu := TFtWidget(popup_menu);
    if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
      TFtContextMenu(popup_menu).OwnerWidget := TFtWidget(widget);
  end;
end;

function ft_widget_get_context_menu(widget: Pointer): Pointer; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := Pointer(TFtWidget(widget).ContextMenu)
  else
    Result := nil;
end;

procedure ft_window_set_context_menu(window: Pointer; popup_menu: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtWidget) then
  begin
    TFtWidget(window).ContextMenu := TFtWidget(popup_menu);
    if Assigned(popup_menu) and (TObject(popup_menu) is TFtContextMenu) then
      TFtContextMenu(popup_menu).OwnerWidget := TFtWidget(window);
  end;
end;

function ft_window_get_context_menu(window: Pointer): Pointer; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtWidget) then
    Result := Pointer(TFtWidget(window).ContextMenu)
  else
    Result := nil;
end;

procedure ft_window_set_main_menu(window: Pointer; main_menu: Pointer); cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    TFtCustomWindow(window).MainMenu := TFtWidget(main_menu);
end;

function ft_window_get_main_menu(window: Pointer): Pointer; cdecl; export;
begin
  if Assigned(window) and (TObject(window) is TFtCustomWindow) then
    Result := Pointer(TFtCustomWindow(window).MainMenu)
  else
    Result := nil;
end;

{ CSS Styling C API }

procedure ft_widget_set_style_class(widget: Pointer; style_class: PChar); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).StyleClass := StrPas(style_class);
end;

function ft_widget_get_style_class(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastStyleClass := TFtWidget(widget).StyleClass;
    Result := PChar(gLastStyleClass);
  end
  else
    Result := '';
end;

procedure ft_widget_set_style_id(widget: Pointer; style_id: PChar); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).StyleId := StrPas(style_id);
end;

function ft_widget_get_style_id(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastStyleId := TFtWidget(widget).StyleId;
    Result := PChar(gLastStyleId);
  end
  else
    Result := '';
end;

procedure ft_widget_set_style(widget: Pointer; inline_css: PChar); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).InlineStyle := StrPas(inline_css);
end;

function ft_widget_get_style(widget: Pointer): PChar; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    gLastInlineStyle := TFtWidget(widget).InlineStyle;
    Result := PChar(gLastInlineStyle);
  end
  else
    Result := '';
end;

procedure ft_widget_set_opacity(widget: Pointer; opacity: cdouble); cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    TFtWidget(widget).Opacity := opacity;
end;

function ft_widget_get_opacity(widget: Pointer): cdouble; cdecl; export;
begin
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
    Result := TFtWidget(widget).Opacity
  else
    Result := 1.0;
end;

function ft_widget_get_parent_render_area(widget: Pointer; x, y, w, h, radius: PDouble): cint32; cdecl; export;
var
  rx, ry, rw, rh, rrad: Double;
begin
  Result := 0;
  if Assigned(widget) and (TObject(widget) is TFtWidget) then
  begin
    if TFtWidget(widget).GetParentRenderArea(rx, ry, rw, rh, rrad) then
    begin
      if Assigned(x) then x^ := rx;
      if Assigned(y) then y^ := ry;
      if Assigned(w) then w^ := rw;
      if Assigned(h) then h^ := rh;
      if Assigned(radius) then radius^ := rrad;
      Result := 1;
    end;
  end;
end;

function ft_style_load_css_file(filepath: PChar): cint32; cdecl; export;
begin
  if Assigned(filepath) and FtLoadStyleSheet(StrPas(filepath)) then
    Result := 1
  else
    Result := 0;
end;

function ft_style_load_css_string(css_string: PChar): cint32; cdecl; export;
begin
  if Assigned(css_string) and FtLoadStyleSheetString(StrPas(css_string)) then
    Result := 1
  else
    Result := 0;
end;

function ft_style_append_css_string(css_string: PChar): cint32; cdecl; export;
begin
  if Assigned(css_string) and FtAppendStyleSheet(StrPas(css_string)) then
    Result := 1
  else
    Result := 0;
end;

function ft_animation_is_running(): cint32; cdecl; export;
begin
  if FtGetAnimator().HasActiveAnimations() then
    Result := 1
  else
    Result := 0;
end;

{ CheckBox Widgets }

function ft_check_box_create(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl; export;
var
  cb: TFtCheckBox;
begin
  AdjustChildCoordinates(parent, x, y);
  cb := TFtCheckBox.Create(TFtWidget(parent));
  cb.X := x;
  cb.Y := y;
  if w > 0 then cb.Width := w;
  if h > 0 then cb.Height := h;
  if Assigned(caption) then
    cb.Text := StrPas(caption);
  Result := Pointer(cb);
end;

procedure ft_check_box_set_checked(checkbox: Pointer; checked: cint32); cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
    TFtCheckBox(checkbox).Checked := (checked <> 0);
end;

function ft_check_box_get_checked(checkbox: Pointer): cint32; cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
  begin
    if TFtCheckBox(checkbox).Checked then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_check_box_toggle(checkbox: Pointer); cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
    TFtCheckBox(checkbox).Toggle();
end;

procedure ft_check_box_set_text(checkbox: Pointer; caption: PChar); cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) and Assigned(caption) then
    TFtCheckBox(checkbox).Text := StrPas(caption);
end;

function ft_check_box_get_text(checkbox: Pointer): PChar; cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
  begin
    gLastCheckBoxCaption := TFtCheckBox(checkbox).Text;
    Result := PChar(gLastCheckBoxCaption);
  end
  else
    Result := PChar('');
end;

procedure ft_check_box_set_corner_radius(checkbox: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
    TFtCheckBox(checkbox).CornerRadius := radius;
end;

function ft_check_box_get_corner_radius(checkbox: Pointer): Double; cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
    Result := TFtCheckBox(checkbox).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_check_box_on_change(checkbox: Pointer; callback: TFtCheckCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(checkbox) and (TObject(checkbox) is TFtCheckBox) then
  begin
    CabiRelayFor(TFtWidget(checkbox)).CheckCb := callback;
    CabiRelayFor(TFtWidget(checkbox)).CheckUd := user_data;
    if Assigned(callback) then
      TFtCheckBox(checkbox).OnChange := @CabiRelayFor(TFtWidget(checkbox)).HandleCheckChange
    else
      TFtCheckBox(checkbox).OnChange := nil;
  end;
end;

{ RadioButton Widgets }

function ft_radio_button_create(parent: Pointer; x, y, w, h: cint32; caption: PChar): Pointer; cdecl; export;
var
  rb: TFtRadioButton;
begin
  AdjustChildCoordinates(parent, x, y);
  rb := TFtRadioButton.Create(TFtWidget(parent));
  rb.X := x;
  rb.Y := y;
  if w > 0 then rb.Width := w;
  if h > 0 then rb.Height := h;
  if Assigned(caption) then
    rb.Text := StrPas(caption);
  Result := Pointer(rb);
end;

procedure ft_radio_button_set_checked(radio: Pointer; checked: cint32); cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
    TFtRadioButton(radio).Checked := (checked <> 0);
end;

function ft_radio_button_get_checked(radio: Pointer): cint32; cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
  begin
    if TFtRadioButton(radio).Checked then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_radio_button_set_group(radio: Pointer; group_id: cint32); cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
    TFtRadioButton(radio).GroupId := group_id;
end;

function ft_radio_button_get_group(radio: Pointer): cint32; cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
    Result := TFtRadioButton(radio).GroupId
  else
    Result := 0;
end;

procedure ft_radio_button_set_text(radio: Pointer; caption: PChar); cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) and Assigned(caption) then
    TFtRadioButton(radio).Text := StrPas(caption);
end;

function ft_radio_button_get_text(radio: Pointer): PChar; cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
  begin
    gLastRadioCaption := TFtRadioButton(radio).Text;
    Result := PChar(gLastRadioCaption);
  end
  else
    Result := PChar('');
end;

procedure ft_radio_button_on_change(radio: Pointer; callback: TFtRadioCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(radio) and (TObject(radio) is TFtRadioButton) then
  begin
    CabiRelayFor(TFtWidget(radio)).RadioCb := callback;
    CabiRelayFor(TFtWidget(radio)).RadioUd := user_data;
    if Assigned(callback) then
      TFtRadioButton(radio).OnChange := @CabiRelayFor(TFtWidget(radio)).HandleRadioChange
    else
      TFtRadioButton(radio).OnChange := nil;
  end;
end;

{ ComboBox Widgets }

function ft_combo_box_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  cb: TFtComboBox;
begin
  AdjustChildCoordinates(parent, x, y);
  cb := TFtComboBox.Create(TFtWidget(parent));
  cb.X := x;
  cb.Y := y;
  if w > 0 then cb.Width := w;
  if h > 0 then cb.Height := h;
  Result := Pointer(cb);
end;

function ft_combo_box_add_item(combobox: Pointer; item: PChar): cint32; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) and Assigned(item) then
    Result := TFtComboBox(combobox).AddItem(StrPas(item))
  else
    Result := -1;
end;

procedure ft_combo_box_clear(combobox: Pointer); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    TFtComboBox(combobox).Clear();
end;

function ft_combo_box_get_item_count(combobox: Pointer): cint32; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    Result := TFtComboBox(combobox).GetItemCount()
  else
    Result := 0;
end;

function ft_combo_box_get_item(combobox: Pointer; index: cint32): PChar; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    gLastComboItem := TFtComboBox(combobox).GetItem(index);
    Result := PChar(gLastComboItem);
  end
  else
    Result := PChar('');
end;

procedure ft_combo_box_set_selected(combobox: Pointer; index: cint32); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    TFtComboBox(combobox).SelectedIndex := index;
end;

function ft_combo_box_get_selected(combobox: Pointer): cint32; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    Result := TFtComboBox(combobox).SelectedIndex
  else
    Result := -1;
end;

function ft_combo_box_get_selected_text(combobox: Pointer): PChar; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    gLastComboText := TFtComboBox(combobox).GetItem(TFtComboBox(combobox).SelectedIndex);
    Result := PChar(gLastComboText);
  end
  else
    Result := PChar('');
end;

procedure ft_combo_box_set_text(combobox: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) and Assigned(text) then
    TFtComboBox(combobox).Text := StrPas(text);
end;

function ft_combo_box_get_text(combobox: Pointer): PChar; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    gLastComboText := TFtComboBox(combobox).Text;
    Result := PChar(gLastComboText);
  end
  else
    Result := PChar('');
end;

procedure ft_combo_box_set_placeholder(combobox: Pointer; placeholder: PChar); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) and Assigned(placeholder) then
    TFtComboBox(combobox).Placeholder := StrPas(placeholder);
end;

function ft_combo_box_get_placeholder(combobox: Pointer): PChar; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    gLastComboPlaceholder := TFtComboBox(combobox).Placeholder;
    Result := PChar(gLastComboPlaceholder);
  end
  else
    Result := PChar('');
end;

procedure ft_combo_box_set_editable(combobox: Pointer; editable: cint32); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    TFtComboBox(combobox).Editable := (editable <> 0);
end;

function ft_combo_box_get_editable(combobox: Pointer): cint32; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    if TFtComboBox(combobox).Editable then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_combo_box_set_corner_radius(combobox: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    TFtComboBox(combobox).CornerRadius := radius;
end;

function ft_combo_box_get_corner_radius(combobox: Pointer): Double; cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    Result := TFtComboBox(combobox).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_combo_box_popup(combobox: Pointer); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
    TFtComboBox(combobox).Popup();
end;

procedure ft_combo_box_on_change(combobox: Pointer; callback: TFtComboChangeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(combobox) and (TObject(combobox) is TFtComboBox) then
  begin
    CabiRelayFor(TFtWidget(combobox)).ComboChangeCb := callback;
    CabiRelayFor(TFtWidget(combobox)).ComboChangeUd := user_data;
    if Assigned(callback) then
      TFtComboBox(combobox).OnChange := @CabiRelayFor(TFtWidget(combobox)).HandleComboChange
    else
      TFtComboBox(combobox).OnChange := nil;
  end;
end;

{ SegmentedControl Widgets }

function ft_segmented_control_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  sc: TFtSegmentedControl;
begin
  AdjustChildCoordinates(parent, x, y);
  sc := TFtSegmentedControl.Create(TFtWidget(parent));
  sc.X := x;
  sc.Y := y;
  if w > 0 then sc.Width := w;
  if h > 0 then sc.Height := h;
  Result := Pointer(sc);
end;

function ft_segmented_control_add_segment(control: Pointer; text, icon: PChar): cint32; cdecl; export;
var
  sText, sIcon: string;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
  begin
    if Assigned(text) then sText := StrPas(text) else sText := '';
    if Assigned(icon) then sIcon := StrPas(icon) else sIcon := '';
    Result := TFtSegmentedControl(control).AddSegment(sText, sIcon);
  end
  else
    Result := -1;
end;

procedure ft_segmented_control_clear(control: Pointer); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    TFtSegmentedControl(control).ClearSegments();
end;

function ft_segmented_control_get_count(control: Pointer): cint32; cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    Result := TFtSegmentedControl(control).SegmentCount
  else
    Result := 0;
end;

procedure ft_segmented_control_set_selected_index(control: Pointer; index: cint32); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    TFtSegmentedControl(control).SelectedIndex := index;
end;

function ft_segmented_control_get_selected_index(control: Pointer): cint32; cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    Result := TFtSegmentedControl(control).SelectedIndex
  else
    Result := -1;
end;

function ft_segmented_control_get_selected_text(control: Pointer): PChar; cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
  begin
    gLastSegmentText := TFtSegmentedControl(control).SelectedText;
    Result := PChar(gLastSegmentText);
  end
  else
    Result := PChar('');
end;

function ft_segmented_control_get_segment_text(control: Pointer; index: cint32): PChar; cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
  begin
    gLastSegmentText := TFtSegmentedControl(control).GetSegmentText(index);
    Result := PChar(gLastSegmentText);
  end
  else
    Result := PChar('');
end;

procedure ft_segmented_control_set_segment_text(control: Pointer; index: cint32; text: PChar); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) and Assigned(text) then
    TFtSegmentedControl(control).SetSegmentText(index, StrPas(text));
end;

procedure ft_segmented_control_set_items_text(control: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) and Assigned(text) then
    TFtSegmentedControl(control).ItemsText := StrPas(text);
end;

procedure ft_segmented_control_set_corner_radius(control: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    TFtSegmentedControl(control).CornerRadius := radius;
end;

function ft_segmented_control_get_corner_radius(control: Pointer): Double; cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
    Result := TFtSegmentedControl(control).CornerRadius
  else
    Result := 0.0;
end;

procedure ft_segmented_control_attach_notebook(control, notebook: Pointer); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
  begin
    if Assigned(notebook) and (TObject(notebook) is TFtWidget) then
      TFtSegmentedControl(control).AttachToNotebook(TFtWidget(notebook))
    else
      TFtSegmentedControl(control).AttachToNotebook(nil);
  end;
end;

procedure ft_segmented_control_on_select(control: Pointer; callback: TFtSegmentSelectCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(control) and (TObject(control) is TFtSegmentedControl) then
  begin
    CabiRelayFor(TFtWidget(control)).SegmentSelectCb := callback;
    CabiRelayFor(TFtWidget(control)).SegmentSelectUd := user_data;
    if Assigned(callback) then
      TFtSegmentedControl(control).OnSelect := @CabiRelayFor(TFtWidget(control)).HandleSegmentSelect
    else
      TFtSegmentedControl(control).OnSelect := nil;
  end;
end;

{ Slider Widgets }

function ft_slider_create(parent: Pointer; x, y, w, h: cint32; orientation: cint32): Pointer; cdecl; export;
var
  orient: TFtOrientation;
  sl: TFtSlider;
begin
  if orientation = 1 then
    orient := ftoVertical
  else
    orient := ftoHorizontal;
  AdjustChildCoordinates(parent, x, y);
  sl := TFtSlider.Create(TFtWidget(parent), orient);
  sl.X := x;
  sl.Y := y;
  if w > 0 then sl.Width := w;
  if h > 0 then sl.Height := h;
  Result := Pointer(sl);
end;

procedure ft_slider_set_orientation(slider: Pointer; orientation: cint32); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
  begin
    if orientation = 1 then
      TFtSlider(slider).Orientation := ftoVertical
    else
      TFtSlider(slider).Orientation := ftoHorizontal;
  end;
end;

function ft_slider_get_orientation(slider: Pointer): cint32; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := Ord(TFtSlider(slider).Orientation)
  else
    Result := 0;
end;

procedure ft_slider_set_range(slider: Pointer; min, max: Double); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
  begin
    TFtSlider(slider).Min := min;
    TFtSlider(slider).Max := max;
  end;
end;

function ft_slider_get_min(slider: Pointer): Double; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := TFtSlider(slider).Min
  else
    Result := 0.0;
end;

function ft_slider_get_max(slider: Pointer): Double; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := TFtSlider(slider).Max
  else
    Result := 100.0;
end;

procedure ft_slider_set_value(slider: Pointer; value: Double); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    TFtSlider(slider).Value := value;
end;

function ft_slider_get_value(slider: Pointer): Double; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := TFtSlider(slider).Value
  else
    Result := 0.0;
end;

procedure ft_slider_set_step(slider: Pointer; step: Double); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    TFtSlider(slider).Step := step;
end;

function ft_slider_get_step(slider: Pointer): Double; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := TFtSlider(slider).Step
  else
    Result := 0.0;
end;

procedure ft_slider_set_thumb_size(slider: Pointer; thumb_size: Double); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    TFtSlider(slider).ThumbSize := thumb_size;
end;

function ft_slider_get_thumb_size(slider: Pointer): Double; cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
    Result := TFtSlider(slider).ThumbSize
  else
    Result := 18.0;
end;

procedure ft_slider_on_change(slider: Pointer; callback: TFtSliderChangeCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(slider) and (TObject(slider) is TFtSlider) then
  begin
    CabiRelayFor(TFtWidget(slider)).SliderChangeCb := callback;
    CabiRelayFor(TFtWidget(slider)).SliderChangeUd := user_data;
    if Assigned(callback) then
      TFtSlider(slider).OnChange := @CabiRelayFor(TFtWidget(slider)).HandleSliderChange
    else
      TFtSlider(slider).OnChange := nil;
  end;
end;

{ ProgressBar Widgets }

function ft_progress_bar_create(parent: Pointer; x, y, w, h: cint32; orientation: cint32): Pointer; cdecl; export;
var
  orient: TFtOrientation;
  pb: TFtProgressBar;
begin
  if orientation = 1 then
    orient := ftoVertical
  else
    orient := ftoHorizontal;
  AdjustChildCoordinates(parent, x, y);
  pb := TFtProgressBar.Create(TFtWidget(parent), orient);
  pb.X := x;
  pb.Y := y;
  if w > 0 then pb.Width := w;
  if h > 0 then pb.Height := h;
  Result := Pointer(pb);
end;

procedure ft_progress_bar_set_orientation(progressbar: Pointer; orientation: cint32); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
  begin
    if orientation = 1 then
      TFtProgressBar(progressbar).Orientation := ftoVertical
    else
      TFtProgressBar(progressbar).Orientation := ftoHorizontal;
  end;
end;

function ft_progress_bar_get_orientation(progressbar: Pointer): cint32; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    Result := Ord(TFtProgressBar(progressbar).Orientation)
  else
    Result := 0;
end;

procedure ft_progress_bar_set_range(progressbar: Pointer; min, max: Double); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
  begin
    TFtProgressBar(progressbar).Min := min;
    TFtProgressBar(progressbar).Max := max;
  end;
end;

function ft_progress_bar_get_min(progressbar: Pointer): Double; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    Result := TFtProgressBar(progressbar).Min
  else
    Result := 0.0;
end;

function ft_progress_bar_get_max(progressbar: Pointer): Double; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    Result := TFtProgressBar(progressbar).Max
  else
    Result := 100.0;
end;

procedure ft_progress_bar_set_value(progressbar: Pointer; value: Double); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    TFtProgressBar(progressbar).Value := value;
end;

function ft_progress_bar_get_value(progressbar: Pointer): Double; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    Result := TFtProgressBar(progressbar).Value
  else
    Result := 0.0;
end;

procedure ft_progress_bar_set_indeterminate(progressbar: Pointer; indeterminate: cint32); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    TFtProgressBar(progressbar).Indeterminate := (indeterminate <> 0);
end;

function ft_progress_bar_get_indeterminate(progressbar: Pointer): cint32; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
  begin
    if TFtProgressBar(progressbar).Indeterminate then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_progress_bar_set_show_text(progressbar: Pointer; show_text: cint32); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    TFtProgressBar(progressbar).ShowText := (show_text <> 0);
end;

function ft_progress_bar_get_show_text(progressbar: Pointer): cint32; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
  begin
    if TFtProgressBar(progressbar).ShowText then
      Result := 1
    else
      Result := 0;
  end
  else
    Result := 0;
end;

procedure ft_progress_bar_set_text_format(progressbar: Pointer; format: PChar); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) and Assigned(format) then
    TFtProgressBar(progressbar).TextFormat := StrPas(format);
end;

function ft_progress_bar_get_text_format(progressbar: Pointer): PChar; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
  begin
    gLastProgressFormat := TFtProgressBar(progressbar).TextFormat;
    Result := PChar(gLastProgressFormat);
  end
  else
    Result := PChar('');
end;

procedure ft_progress_bar_set_corner_radius(progressbar: Pointer; radius: Double); cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    TFtProgressBar(progressbar).CornerRadius := radius;
end;

function ft_progress_bar_get_corner_radius(progressbar: Pointer): Double; cdecl; export;
begin
  if Assigned(progressbar) and (TObject(progressbar) is TFtProgressBar) then
    Result := TFtProgressBar(progressbar).CornerRadius
  else
    Result := 0.0;
end;

{ --- Bitmap & Image API --- }

function ft_bitmap_create(AWidth, AHeight: cint32): Pointer; cdecl; export;
begin
  Result := TFloriaImage.Create(AWidth, AHeight);
end;

function ft_bitmap_load_file(AFilePath: PAnsiChar): Pointer; cdecl; export;
begin
  if (AFilePath = nil) or (AFilePath^ = #0) then
    Result := TFloriaImage.Create(0, 0)
  else
  begin
    try
      Result := TFloriaImage.CreateFromFile(string(AFilePath));
    except
      Result := nil;
    end;
  end;
end;

function ft_bitmap_load_memory(AData: Pointer; ASize: cint32): Pointer; cdecl; export;
begin
  if (AData = nil) or (ASize <= 0) then
    Result := TFloriaImage.Create(0, 0)
  else
  begin
    try
      Result := TFloriaImage.CreateFromMemory(AData, ASize);
    except
      Result := nil;
    end;
  end;
end;

function ft_bitmap_create_from_rgba(APixels: Pointer; AWidth, AHeight: cint32): Pointer; cdecl; export;
begin
  Result := TFloriaImage.CreateFromRGBA(APixels, AWidth, AHeight);
end;

function ft_bitmap_create_from_bgra(APixels: Pointer; AWidth, AHeight: cint32): Pointer; cdecl; export;
begin
  Result := TFloriaImage.CreateFromBGRA(APixels, AWidth, AHeight);
end;

function ft_bitmap_get_width(ABitmap: Pointer): cint32; cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    Result := TFloriaImage(ABitmap).Width
  else
    Result := 0;
end;

function ft_bitmap_get_height(ABitmap: Pointer): cint32; cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    Result := TFloriaImage(ABitmap).Height
  else
    Result := 0;
end;

function ft_bitmap_get_stride(ABitmap: Pointer): cint32; cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    Result := TFloriaImage(ABitmap).Stride
  else
    Result := 0;
end;

function ft_bitmap_get_pixels(ABitmap: Pointer): Pointer; cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    Result := TFloriaImage(ABitmap).PixelBuffer
  else
    Result := nil;
end;

function ft_bitmap_create_scaled(ABitmap: Pointer; ANewW, ANewH: cint32): Pointer; cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    Result := TFloriaImage(ABitmap).CreateScaled(ANewW, ANewH)
  else
    Result := TFloriaImage.Create(0, 0);
end;

procedure ft_bitmap_destroy(ABitmap: Pointer); cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) then
    TFloriaImage(ABitmap).Free();
end;

procedure ft_bitmap_save_to_file(ABitmap: Pointer; AFileName: PAnsiChar); cdecl; export;
begin
  if Assigned(ABitmap) and (TObject(ABitmap) is TFloriaImage) and (AFileName <> nil) then
    TFloriaImage(ABitmap).SaveToFile(string(AFileName));
end;

{ --- Image Widget API --- }

function ft_image_create(AParent: Pointer; AX, AY, AW, AH: cint32; AFilePath: PAnsiChar): Pointer; cdecl; export;
var
  p: TFtWidget;
  pathStr: string;
begin
  AdjustChildCoordinates(AParent, AX, AY);
  p := TFtWidget(AParent);
  if AFilePath <> nil then
    pathStr := string(AFilePath)
  else
    pathStr := '';
  Result := TFtImage.Create(p, AX, AY, AW, AH, pathStr);
  if Assigned(AParent) and (TObject(AParent) is TFtContainer) then
    TFtContainer(AParent).UpdateScrollBars();
end;

procedure ft_image_load_file(AWidget: Pointer; AFilePath: PAnsiChar); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) and (AFilePath <> nil) then
    TFtImage(AWidget).LoadFromFile(string(AFilePath));
end;

procedure ft_image_load_memory(AWidget: Pointer; AData: Pointer; ASize: cint32); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).LoadFromMemory(AData, ASize);
end;

procedure ft_image_set_bitmap(AWidget: Pointer; ABitmap: Pointer; AOwnsBitmap: cint32); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).SetBitmap(TFloriaImage(ABitmap), AOwnsBitmap <> 0);
end;

function ft_image_get_bitmap(AWidget: Pointer): Pointer; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    Result := TFtImage(AWidget).Bitmap
  else
    Result := nil;
end;

procedure ft_image_set_scale_mode(AWidget: Pointer; AMode: cint32); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
  begin
    case AMode of
      1: TFtImage(AWidget).ScaleMode := ftismStretch;
      2: TFtImage(AWidget).ScaleMode := ftismCenter;
      3: TFtImage(AWidget).ScaleMode := ftismNone;
      else TFtImage(AWidget).ScaleMode := ftismFit;
    end;
    TFtWidget(AWidget).Invalidate();
  end;
end;

function ft_image_get_scale_mode(AWidget: Pointer): cint32; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    Result := Ord(TFtImage(AWidget).ScaleMode)
  else
    Result := 0;
end;

procedure ft_image_set_opacity(AWidget: Pointer; AOpacity: cdouble); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
  begin
    TFtImage(AWidget).Opacity := AOpacity;
    TFtWidget(AWidget).Invalidate();
  end;
end;

function ft_image_get_opacity(AWidget: Pointer): cdouble; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    Result := TFtImage(AWidget).Opacity
  else
    Result := 1.0;
end;

procedure ft_image_load_svg_file(AWidget: Pointer; AFilePath: PAnsiChar); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) and (AFilePath <> nil) then
    TFtImage(AWidget).LoadSVGFromFile(string(AFilePath));
end;

procedure ft_image_load_svg_string(AWidget: Pointer; ASVGContent: PAnsiChar); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) and (ASVGContent <> nil) then
    TFtImage(AWidget).LoadSVGFromString(string(ASVGContent));
end;

procedure ft_image_invalidate_cache(AWidget: Pointer); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
  begin
    TFtImage(AWidget).InvalidateSVGCache();
    TFtImage(AWidget).Invalidate();
  end;
end;

procedure ft_image_play(AWidget: Pointer); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).Play();
end;

procedure ft_image_pause(AWidget: Pointer); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).Pause();
end;

procedure ft_image_stop(AWidget: Pointer); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).Stop();
end;

function ft_image_is_playing(AWidget: Pointer): cint32; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) and TFtImage(AWidget).IsPlaying then
    Result := 1
  else
    Result := 0;
end;

function ft_image_get_frame_count(AWidget: Pointer): cint32; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    Result := TFtImage(AWidget).FrameCount
  else
    Result := 0;
end;

function ft_image_get_current_frame(AWidget: Pointer): cint32; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    Result := TFtImage(AWidget).CurrentFrame
  else
    Result := 0;
end;

procedure ft_image_set_current_frame(AWidget: Pointer; AFrame: cint32); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).CurrentFrame := AFrame;
end;

procedure ft_image_set_autoplay(AWidget: Pointer; AAutoPlay: cint32); cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
    TFtImage(AWidget).AutoPlay := (AAutoPlay <> 0);
end;

function ft_image_get_autoplay(AWidget: Pointer): cint32; cdecl; export;
begin
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) and TFtImage(AWidget).AutoPlay then
    Result := 1
  else
    Result := 0;
end;

function ft_image_is_svg_animated(AWidget: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(AWidget) and (TObject(AWidget) is TFtImage) then
  begin
    if Assigned(TFtImage(AWidget).SVGDocument) and TFtImage(AWidget).SVGDocument.HasAnimation() then
      Result := 1;
  end;
end;

function ft_bitmap_create_from_svg(ASVGContent: PAnsiChar; AWidth, AHeight: cint32): Pointer; cdecl; export;
begin
  if ASVGContent <> nil then
    Result := Pointer(TFloriaSVGRenderer.RenderStringToImage(string(ASVGContent), AWidth, AHeight))
  else
    Result := nil;
end;

function ft_bitmap_create_from_svg_file(AFilePath: PAnsiChar; AWidth, AHeight: cint32): Pointer; cdecl; export;
begin
  if AFilePath <> nil then
    Result := Pointer(TFloriaSVGRenderer.RenderFileToImage(string(AFilePath), AWidth, AHeight))
  else
    Result := nil;
end;

procedure ft_canvas_draw_svg(ACanvas: Pointer; AX, AY, AW, AH: cdouble; ASVGContent: PAnsiChar); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) and (ASVGContent <> nil) then
    TFtCanvas(ACanvas).DrawSVGString(AX, AY, AW, AH, string(ASVGContent));
end;

procedure ft_canvas_draw_svg_file(ACanvas: Pointer; AX, AY, AW, AH: cdouble; AFilePath: PAnsiChar); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) and (AFilePath <> nil) then
    TFtCanvas(ACanvas).DrawSVGFile(AX, AY, AW, AH, string(AFilePath));
end;

{ --- Canvas Direct Image Drawing API --- }

procedure ft_canvas_draw_image(ACanvas: Pointer; AX, AY: cdouble; ABitmap: Pointer; AOpacity: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and Assigned(ABitmap) and (TObject(ACanvas) is TFtCanvas) and (TObject(ABitmap) is TFloriaImage) then
    TFtCanvas(ACanvas).DrawImage(AX, AY, TFloriaImage(ABitmap), AOpacity);
end;

procedure ft_canvas_draw_image_scaled(ACanvas: Pointer; AX, AY, AW, AH: cdouble; ABitmap: Pointer; AOpacity: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and Assigned(ABitmap) and (TObject(ACanvas) is TFtCanvas) and (TObject(ABitmap) is TFloriaImage) then
    TFtCanvas(ACanvas).DrawImageScaled(AX, AY, AW, AH, TFloriaImage(ABitmap), AOpacity);
end;

procedure ft_canvas_draw_image_part(ACanvas: Pointer; AX, AY, AW, AH: cdouble; ABitmap: Pointer; ASrcX, ASrcY, ASrcW, ASrcH: cint32; AOpacity: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and Assigned(ABitmap) and (TObject(ACanvas) is TFtCanvas) and (TObject(ABitmap) is TFloriaImage) then
    TFtCanvas(ACanvas).DrawImagePart(AX, AY, AW, AH, TFloriaImage(ABitmap), ASrcX, ASrcY, ASrcW, ASrcH, AOpacity);
end;

procedure ft_canvas_push_alpha(ACanvas: Pointer; AAlpha: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PushAlpha(AAlpha);
end;

procedure ft_canvas_pop_alpha(ACanvas: Pointer); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PopAlpha();
end;

procedure ft_canvas_reset_alpha(ACanvas: Pointer); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).ResetAlpha();
end;

function ft_canvas_get_alpha(ACanvas: Pointer): cdouble; cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    Result := TFtCanvas(ACanvas).CurrentAlpha
  else
    Result := 1.0;
end;

procedure ft_canvas_draw_rect(ACanvas: Pointer; AX, AY, AW, AH: cint32; AR, AG, AB, AA: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawRect(AX, AY, AW, AH, AR, AG, AB, AA);
end;

procedure ft_canvas_draw_rounded_rect(ACanvas: Pointer; AX, AY, AW, AH, ARadius, AR, AG, AB, AA: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawRoundedRect(AX, AY, AW, AH, ARadius, AR, AG, AB, AA);
end;

procedure ft_canvas_draw_rounded_rect_outline(ACanvas: Pointer; AX, AY, AW, AH, ARadius, ABorderWidth, AR, AG, AB, AA: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawRoundedRectOutline(AX, AY, AW, AH, ARadius, ABorderWidth, AR, AG, AB, AA);
end;

procedure ft_canvas_draw_shadow(ACanvas: Pointer; AX, AY, AW, AH, ARadius, AOffsetX, AOffsetY, ABlurRadius, AShadowR, AShadowG, AShadowB, AShadowOpacity: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawShadow(AX, AY, AW, AH, ARadius, AOffsetX, AOffsetY, ABlurRadius, AShadowR, AShadowG, AShadowB, AShadowOpacity);
end;

procedure ft_canvas_draw_line(ACanvas: Pointer; AX1, AY1, AX2, AY2, AWidth, AR, AG, AB, AA: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawLine(AX1, AY1, AX2, AY2, AWidth, AR, AG, AB, AA);
end;

procedure ft_canvas_draw_circle(ACanvas: Pointer; ACX, ACY, ARadius, AR, AG, AB, AA: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).DrawCircle(ACX, ACY, ARadius, AR, AG, AB, AA);
end;

procedure ft_canvas_draw_text(ACanvas: Pointer; AX, AY: cdouble; AText: PAnsiChar; AFont: Pointer; AR, AG, AB: cdouble); cdecl; export;
var
  f: TFtFont;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) and Assigned(AText) then
  begin
    if Assigned(AFont) and (TObject(AFont) is TFtFont) then f := TFtFont(AFont) else f := FtGetSystemFont();
    TFtCanvas(ACanvas).DrawText(AX, AY, string(AText), f, AR, AG, AB);
  end;
end;

procedure ft_canvas_draw_text_left(ACanvas: Pointer; AX, AY, AW, AH: cdouble; AText: PAnsiChar; AFont: Pointer; AR, AG, AB: cdouble); cdecl; export;
var
  f: TFtFont;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) and Assigned(AText) then
  begin
    if Assigned(AFont) and (TObject(AFont) is TFtFont) then f := TFtFont(AFont) else f := FtGetSystemFont();
    TFtCanvas(ACanvas).DrawTextLeft(AX, AY, AW, AH, string(AText), f, AR, AG, AB);
  end;
end;

procedure ft_canvas_draw_text_centered(ACanvas: Pointer; AX, AY, AW, AH: cint32; AText: PAnsiChar; AFont: Pointer; AR, AG, AB: cdouble); cdecl; export;
var
  f: TFtFont;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) and Assigned(AText) then
  begin
    if Assigned(AFont) and (TObject(AFont) is TFtFont) then f := TFtFont(AFont) else f := FtGetSystemFont();
    TFtCanvas(ACanvas).DrawTextCentered(AX, AY, AW, AH, string(AText), f, AR, AG, AB);
  end;
end;

procedure ft_canvas_push_clip_rect(ACanvas: Pointer; AX, AY, AW, AH: cint32); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PushClipRect(AX, AY, AW, AH);
end;

procedure ft_canvas_pop_clip_rect(ACanvas: Pointer); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PopClipRect();
end;

procedure ft_canvas_push_clip_rounded_rect(ACanvas: Pointer; AX, AY, AW, AH, ARadius: cdouble); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PushClipRoundedRect(AX, AY, AW, AH, ARadius);
end;

procedure ft_canvas_pop_clip_rounded_rect(ACanvas: Pointer); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).PopClipRoundedRect();
end;

procedure ft_canvas_reset_clipping(ACanvas: Pointer); cdecl; export;
begin
  if Assigned(ACanvas) and (TObject(ACanvas) is TFtCanvas) then
    TFtCanvas(ACanvas).ResetAllClipping();
end;

{ ========================================================================= }
{ Tabs & Notebook Container                                                 }
{ ========================================================================= }

function ft_notebook_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  nb: TFtNotebook;
begin
  AdjustChildCoordinates(parent, x, y);
  nb := TFtNotebook.Create(TFtWidget(parent));
  nb.X := x;
  nb.Y := y;
  nb.Width := w;
  nb.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(nb);
end;

function ft_notebook_add_tab(notebook: Pointer; title: PAnsiChar; closeable: cint32): Pointer; cdecl; export;
var
  nb: TFtNotebook;
  sTitle: string;
  isCloseable: Boolean;
begin
  Result := nil;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  if Assigned(title) then sTitle := string(title) else sTitle := 'Tab';
  isCloseable := (closeable <> 0);
  Result := Pointer(nb.AddTab(sTitle, isCloseable));
end;

procedure ft_notebook_remove_tab(notebook: Pointer; index: cint32); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.RemoveTab(index, True);
end;

procedure ft_notebook_clear(notebook: Pointer); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.Clear();
end;

function ft_notebook_get_page_count(notebook: Pointer): cint32; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := 0;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.PageCount;
end;

function ft_notebook_get_page(notebook: Pointer; index: cint32): Pointer; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := nil;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := Pointer(nb.Pages[index]);
end;

procedure ft_notebook_set_active_index(notebook: Pointer; index: cint32); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.ActiveIndex := index;
end;

function ft_notebook_get_active_index(notebook: Pointer): cint32; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := -1;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.ActiveIndex;
end;

procedure ft_notebook_set_tab_height(notebook: Pointer; height: Double); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.TabHeight := height;
end;

function ft_notebook_get_tab_height(notebook: Pointer): Double; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := 0.0;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.TabHeight;
end;

procedure ft_notebook_on_tab_change(notebook: Pointer; callback: TFtTabClickCallback; user_data: Pointer); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  CabiRelayFor(nb).TabChangeCb := callback;
  CabiRelayFor(nb).TabChangeUd := user_data;
  if Assigned(callback) then
    nb.OnTabChange := @CabiRelayFor(nb).HandleTabChange
  else
    nb.OnTabChange := nil;
end;

procedure ft_notebook_set_max_tab_width(notebook: Pointer; width: Double); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.MaxTabWidth := width;
end;

function ft_notebook_get_max_tab_width(notebook: Pointer): Double; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := 0.0;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.MaxTabWidth;
end;

procedure ft_notebook_set_min_tab_width(notebook: Pointer; width: Double); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.MinTabWidth := width;
end;

function ft_notebook_get_min_tab_width(notebook: Pointer): Double; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := 0.0;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.MinTabWidth;
end;

procedure ft_notebook_set_scroll_offset(notebook: Pointer; offset: Double); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.ScrollOffset := offset;
end;

function ft_notebook_get_scroll_offset(notebook: Pointer): Double; cdecl; export;
var
  nb: TFtNotebook;
begin
  Result := 0.0;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  Result := nb.ScrollOffset;
end;

procedure ft_notebook_ensure_tab_visible(notebook: Pointer; index: cint32); cdecl; export;
var
  nb: TFtNotebook;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  nb := TFtNotebook(notebook);
  nb.EnsureTabVisible(index);
end;

procedure ft_notebook_on_tab_close(notebook: Pointer; callback: TFtTabCloseCallback; user_data: Pointer); cdecl; export;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  CabiRelayFor(TFtWidget(notebook)).TabCloseCb := callback;
  CabiRelayFor(TFtWidget(notebook)).TabCloseUd := user_data;
  if Assigned(callback) then
    TFtNotebook(notebook).OnTabClose := @CabiRelayFor(TFtWidget(notebook)).HandleTabClose
  else
    TFtNotebook(notebook).OnTabClose := nil;
end;

function ft_notebook_tab_at(notebook: Pointer; x, y: cint32): cint32; cdecl; export;
var
  inClose: Boolean;
begin
  Result := -1;
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  Result := cint32(TFtNotebook(notebook).TabIndexAt(x, y, inClose));
end;

procedure ft_notebook_set_drop_highlight(notebook: Pointer; index: cint32); cdecl; export;
begin
  if not Assigned(notebook) or not (TObject(notebook) is TFtNotebook) then Exit;
  TFtNotebook(notebook).DropHighlightIndex := index;
end;

procedure ft_tab_page_set_title(page: Pointer; title: PAnsiChar); cdecl; export;
var
  p: TFtTabPage;
begin
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  if Assigned(title) then
    p.Title := string(title)
  else
    p.Title := '';
end;

function ft_tab_page_get_title(page: Pointer): PAnsiChar; cdecl; export;
var
  p: TFtTabPage;
begin
  Result := nil;
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  gLastTabTitle := AnsiString(p.Title);
  Result := PAnsiChar(gLastTabTitle);
end;

procedure ft_tab_page_set_closeable(page: Pointer; closeable: cint32); cdecl; export;
var
  p: TFtTabPage;
begin
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  p.Closeable := (closeable <> 0);
end;

function ft_tab_page_get_closeable(page: Pointer): cint32; cdecl; export;
var
  p: TFtTabPage;
begin
  Result := 0;
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  if p.Closeable then Result := 1 else Result := 0;
end;

procedure ft_tab_page_set_icon(page: Pointer; icon: Pointer); cdecl; export;
var
  p: TFtTabPage;
begin
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  p.Icon := TFloriaImage(icon);
end;

function ft_tab_page_get_icon(page: Pointer): Pointer; cdecl; export;
var
  p: TFtTabPage;
begin
  Result := nil;
  if not Assigned(page) or not (TObject(page) is TFtTabPage) then Exit;
  p := TFtTabPage(page);
  Result := Pointer(p.Icon);
end;

{ ========================================================================= }
{ Splitter Container                                                        }
{ ========================================================================= }

function ft_splitter_create(parent: Pointer; x, y, w, h: cint32; orientation: cint32): Pointer; cdecl; export;
var
  spl: TFtSplitter;
begin
  AdjustChildCoordinates(parent, x, y);
  spl := TFtSplitter.Create(TFtWidget(parent));
  spl.X := x;
  spl.Y := y;
  spl.Width := w;
  spl.Height := h;
  if orientation = 1 then
    spl.Orientation := ftoVertical
  else
    spl.Orientation := ftoHorizontal;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(spl);
end;

procedure ft_splitter_set_panes(splitter: Pointer; pane1, pane2: Pointer); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  spl.SetPanes(TFtWidget(pane1), TFtWidget(pane2));
end;

function ft_splitter_get_pane1(splitter: Pointer): Pointer; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := nil;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := Pointer(spl.Pane1);
end;

function ft_splitter_get_pane2(splitter: Pointer): Pointer; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := nil;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := Pointer(spl.Pane2);
end;

procedure ft_splitter_set_orientation(splitter: Pointer; orientation: cint32); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  if orientation = 1 then
    spl.Orientation := ftoVertical
  else
    spl.Orientation := ftoHorizontal;
end;

function ft_splitter_get_orientation(splitter: Pointer): cint32; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := 0;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  if spl.Orientation = ftoVertical then Result := 1 else Result := 0;
end;

procedure ft_splitter_set_pos(splitter: Pointer; pos: Double); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  spl.SplitterPos := pos;
end;

function ft_splitter_get_pos(splitter: Pointer): Double; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := 0.0;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := spl.SplitterPos;
end;

procedure ft_splitter_set_ratio(splitter: Pointer; ratio: Double); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  spl.SetSplitterRatio(ratio);
end;

procedure ft_splitter_set_splitter_size(splitter: Pointer; size: Double); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  spl.SplitterSize := size;
end;

function ft_splitter_get_splitter_size(splitter: Pointer): Double; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := 6.0;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := spl.SplitterSize;
end;

procedure ft_splitter_set_min_sizes(splitter: Pointer; min_pane1, min_pane2: Double); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  spl.MinPane1Size := min_pane1;
  spl.MinPane2Size := min_pane2;
end;

function ft_splitter_get_min_pane1_size(splitter: Pointer): Double; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := 0.0;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := spl.MinPane1Size;
end;

function ft_splitter_get_min_pane2_size(splitter: Pointer): Double; cdecl; export;
var
  spl: TFtSplitter;
begin
  Result := 0.0;
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  Result := spl.MinPane2Size;
end;

procedure ft_splitter_on_position_change(splitter: Pointer; callback: TFtSplitterPositionCallback; user_data: Pointer); cdecl; export;
var
  spl: TFtSplitter;
begin
  if not Assigned(splitter) or not (TObject(splitter) is TFtSplitter) then Exit;
  spl := TFtSplitter(splitter);
  CabiRelayFor(spl).SplitterPosCb := callback;
  CabiRelayFor(spl).SplitterPosUd := user_data;
  if Assigned(callback) then
    spl.OnPositionChange := @CabiRelayFor(spl).HandleSplitterPos
  else
    spl.OnPositionChange := nil;
end;

{ ========================================================================= }
{ TreeView                                                                  }
{ ========================================================================= }

function ft_tree_view_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  tv: TFtTreeView;
begin
  AdjustChildCoordinates(parent, x, y);
  tv := TFtTreeView.Create(TFtWidget(parent));
  tv.X := x;
  tv.Y := y;
  tv.Width := w;
  tv.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(tv);
end;

function ft_tree_view_add_node(treeview: Pointer; text: PAnsiChar; parent_node: Pointer): Pointer; cdecl; export;
var
  tv: TFtTreeView;
  pNode: TFtTreeNode;
  sText: string;
begin
  Result := nil;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  if Assigned(parent_node) and (TObject(parent_node) is TFtTreeNode) then
    pNode := TFtTreeNode(parent_node)
  else
    pNode := nil;
  if Assigned(text) then sText := string(text) else sText := '';
  Result := Pointer(tv.AddNode(sText, pNode));
end;

procedure ft_tree_view_clear(treeview: Pointer); cdecl; export;
var
  tv: TFtTreeView;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  tv.Clear();
end;

function ft_tree_view_get_root(treeview: Pointer): Pointer; cdecl; export;
var
  tv: TFtTreeView;
begin
  Result := nil;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  Result := Pointer(tv.Root);
end;

function ft_tree_view_get_selected_node(treeview: Pointer): Pointer; cdecl; export;
var
  tv: TFtTreeView;
begin
  Result := nil;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  Result := Pointer(tv.SelectedNode);
end;

procedure ft_tree_view_set_selected_node(treeview: Pointer; node: Pointer); cdecl; export;
var
  tv: TFtTreeView;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  if Assigned(node) and (TObject(node) is TFtTreeNode) then
    tv.SelectedNode := TFtTreeNode(node)
  else
    tv.SelectedNode := nil;
end;

procedure ft_tree_view_set_item_height(treeview: Pointer; height: Double); cdecl; export;
var
  tv: TFtTreeView;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  tv.ItemHeight := height;
end;

function ft_tree_view_get_item_height(treeview: Pointer): Double; cdecl; export;
var
  tv: TFtTreeView;
begin
  Result := 0.0;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  Result := tv.ItemHeight;
end;

procedure ft_tree_view_set_indent_width(treeview: Pointer; width: Double); cdecl; export;
var
  tv: TFtTreeView;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  tv.IndentWidth := width;
end;

function ft_tree_view_get_indent_width(treeview: Pointer): Double; cdecl; export;
var
  tv: TFtTreeView;
begin
  Result := 0.0;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  Result := tv.IndentWidth;
end;

procedure ft_tree_view_on_select(treeview: Pointer; callback: TFtNodeSelectCallback; user_data: Pointer); cdecl; export;
var
  tv: TFtTreeView;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  tv := TFtTreeView(treeview);
  CabiRelayFor(tv).TreeSelectCb := callback;
  CabiRelayFor(tv).TreeSelectUd := user_data;
  if Assigned(callback) then
    tv.OnSelect := @CabiRelayFor(tv).HandleTreeSelect
  else
    tv.OnSelect := nil;
end;

function ft_tree_view_node_at(treeview: Pointer; x, y: cint32): Pointer; cdecl; export;
var
  inArrow: Boolean;
begin
  Result := nil;
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  Result := Pointer(TFtTreeView(treeview).NodeAtPosition(y, inArrow));
end;

procedure ft_tree_view_set_drop_highlight(treeview: Pointer; node: Pointer); cdecl; export;
begin
  if not Assigned(treeview) or not (TObject(treeview) is TFtTreeView) then Exit;
  if Assigned(node) and not (TObject(node) is TFtTreeNode) then Exit;
  TFtTreeView(treeview).DropHighlightNode := TFtTreeNode(node);
end;

function ft_tree_node_add_child(node: Pointer; text: PAnsiChar): Pointer; cdecl; export;
var
  n: TFtTreeNode;
  sText: string;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  if Assigned(text) then sText := string(text) else sText := '';
  Result := Pointer(n.AddChild(sText));
end;

procedure ft_tree_node_delete_child(node: Pointer; index: cint32); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.DeleteChild(index);
end;

function ft_tree_node_get_child_count(node: Pointer): cint32; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := 0;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := n.ChildCount;
end;

function ft_tree_node_get_child(node: Pointer; index: cint32): Pointer; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := Pointer(n.Children[index]);
end;

function ft_tree_node_get_parent(node: Pointer): Pointer; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := Pointer(n.Parent);
end;

procedure ft_tree_node_set_text(node: Pointer; text: PAnsiChar); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  if Assigned(text) then
    n.Text := string(text)
  else
    n.Text := '';
  if Assigned(n.TreeView) then
    n.TreeView.Invalidate();
end;

function ft_tree_node_get_text(node: Pointer): PAnsiChar; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  gLastTreeNodeText := AnsiString(n.Text);
  Result := PAnsiChar(gLastTreeNodeText);
end;

procedure ft_tree_node_set_expanded(node: Pointer; expanded: cint32); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.Expanded := (expanded <> 0);
  if Assigned(n.TreeView) then
  begin
    n.TreeView.RebuildVisibleNodes();
    n.TreeView.Invalidate();
  end;
end;

function ft_tree_node_get_expanded(node: Pointer): cint32; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := 0;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  if n.Expanded then Result := 1 else Result := 0;
end;

procedure ft_tree_node_set_icon(node: Pointer; icon: Pointer); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.Icon := TFloriaImage(icon);
  if Assigned(n.TreeView) then
    n.TreeView.Invalidate();
end;

function ft_tree_node_get_icon(node: Pointer): Pointer; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := Pointer(n.Icon);
end;

procedure ft_tree_node_set_icon_selected(node: Pointer; icon: Pointer); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.IconSelected := TFloriaImage(icon);
  if Assigned(n.TreeView) then
    n.TreeView.Invalidate();
end;

function ft_tree_node_get_icon_selected(node: Pointer): Pointer; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := Pointer(n.IconSelected);
end;

procedure ft_tree_node_set_is_header(node: Pointer; is_header: cint32); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.IsHeader := is_header <> 0;
end;

function ft_tree_node_get_is_header(node: Pointer): cint32; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := 0;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  if n.IsHeader then Result := 1 else Result := 0;
end;

procedure ft_tree_node_set_data(node: Pointer; data: Pointer); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.Data := data;
end;

function ft_tree_node_get_data(node: Pointer): Pointer; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := nil;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := n.Data;
end;

procedure ft_tree_node_set_tag(node: Pointer; tag: cint32); cdecl; export;
var
  n: TFtTreeNode;
begin
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  n.Tag := tag;
end;

function ft_tree_node_get_tag(node: Pointer): cint32; cdecl; export;
var
  n: TFtTreeNode;
begin
  Result := 0;
  if not Assigned(node) or not (TObject(node) is TFtTreeNode) then Exit;
  n := TFtTreeNode(node);
  Result := n.Tag;
end;

{ ========================================================================= }
{ Table / DataGrid                                                          }
{ ========================================================================= }

function ft_table_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  tbl: TFtTable;
begin
  AdjustChildCoordinates(parent, x, y);
  tbl := TFtTable.Create(TFtWidget(parent));
  tbl.X := x;
  tbl.Y := y;
  tbl.Width := w;
  tbl.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(tbl);
end;

function ft_table_add_column(table: Pointer; title: PAnsiChar; width: Double; alignment: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
  sTitle: string;
  align: TFtTextAlignment;
begin
  Result := -1;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if Assigned(title) then sTitle := string(title) else sTitle := '';
  case alignment of
    1: align := fttaCenter;
    2: align := fttaRight;
  else
    align := fttaLeft;
  end;
  Result := tbl.AddColumn(sTitle, width, align);
end;

function ft_table_get_column_count(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.ColumnCount;
end;

procedure ft_table_set_column_title(table: Pointer; col_idx: cint32; title: PAnsiChar); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    if Assigned(title) then
      col.Title := string(title)
    else
      col.Title := '';
    tbl.Invalidate();
  end;
end;

function ft_table_get_column_title(table: Pointer; col_idx: cint32): PAnsiChar; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := nil;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    gLastTableColTitle := AnsiString(col.Title);
    Result := PAnsiChar(gLastTableColTitle);
  end;
end;

procedure ft_table_set_column_width(table: Pointer; col_idx: cint32; width: Double); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    col.Width := width;
    tbl.RecalculateMetrics();
  end;
end;

function ft_table_get_column_width(table: Pointer; col_idx: cint32): Double; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0.0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
    Result := col.Width;
end;

procedure ft_table_set_column_alignment(table: Pointer; col_idx: cint32; alignment: cint32); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    case alignment of
      1: col.Alignment := fttaCenter;
      2: col.Alignment := fttaRight;
    else
      col.Alignment := fttaLeft;
    end;
    tbl.Invalidate();
  end;
end;

function ft_table_get_column_alignment(table: Pointer; col_idx: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    case col.Alignment of
      fttaCenter: Result := 1;
      fttaRight:  Result := 2;
    else
      Result := 0;
    end;
  end;
end;

procedure ft_table_set_column_sort_order(table: Pointer; col_idx: cint32; order: cint32); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if (col_idx < 0) or (col_idx >= tbl.ColumnCount) then Exit;
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    case order of
      1: col.SortOrder := ftsoAscending;
      2: col.SortOrder := ftsoDescending;
    else
      col.SortOrder := ftsoNone;
    end;
    tbl.Invalidate();
  end;
end;

function ft_table_get_column_sort_order(table: Pointer; col_idx: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if (col_idx < 0) or (col_idx >= tbl.ColumnCount) then Exit;
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    case col.SortOrder of
      ftsoAscending:  Result := 1;
      ftsoDescending: Result := 2;
    else
      Result := 0;
    end;
  end;
end;

function ft_table_add_row(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := -1;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.AddRow([]);
end;

procedure ft_table_delete_row(table: Pointer; row_idx: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.DeleteRow(row_idx);
end;

procedure ft_table_clear(table: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.Clear();
end;

procedure ft_table_clear_all(table: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.ClearAll();
end;

function ft_table_get_row_count(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.RowCount;
end;

procedure ft_table_set_cell(table: Pointer; row, col: cint32; value: PAnsiChar); cdecl; export;
var
  tbl: TFtTable;
  sVal: string;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if Assigned(value) then sVal := string(value) else sVal := '';
  tbl.SetCell(row, col, sVal);
end;

function ft_table_get_cell(table: Pointer; row, col: cint32): PAnsiChar; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := nil;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  gLastTableCellText := AnsiString(tbl.GetCell(row, col));
  Result := PAnsiChar(gLastTableCellText);
end;

procedure ft_table_set_selected_row(table: Pointer; row: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.SelectedRow := row;
end;

function ft_table_get_selected_row(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := -1;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.SelectedRow;
end;

procedure ft_table_set_multi_select(table: Pointer; enabled: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.MultiSelect := (enabled <> 0);
end;

function ft_table_get_multi_select(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if tbl.MultiSelect then
    Result := 1;
end;

function ft_table_is_row_selected(table: Pointer; row_idx: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if tbl.IsRowSelected(row_idx) then
    Result := 1;
end;

procedure ft_table_set_row_selected(table: Pointer; row_idx: cint32; selected: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.SetRowSelected(row_idx, selected <> 0);
end;

procedure ft_table_select_all(table: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.SelectAll();
end;

procedure ft_table_clear_selection(table: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.ClearSelection();
end;

function ft_table_get_selected_row_count(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.GetSelectedRowCount();
end;

function ft_table_get_selected_rows(table: Pointer; out_indices: Pcint32; max_count: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
  rows: TIntegerDynArray;
  i, n: Integer;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  rows := tbl.GetSelectedRows();
  n := Length(rows);
  if Assigned(out_indices) and (max_count > 0) then
  begin
    if n > max_count then
      n := max_count;
    for i := 0 to n - 1 do
      out_indices[i] := rows[i];
    Result := n;
  end
  else
    Result := Length(rows);
end;

procedure ft_table_set_header_height(table: Pointer; height: Double); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.HeaderHeight := height;
end;

function ft_table_get_header_height(table: Pointer): Double; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0.0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.HeaderHeight;
end;

procedure ft_table_set_row_height(table: Pointer; height: Double); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.RowHeight := height;
end;

function ft_table_get_row_height(table: Pointer): Double; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0.0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := tbl.RowHeight;
end;

procedure ft_table_set_show_gridlines(table: Pointer; show: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.ShowGridLines := (show <> 0);
end;

function ft_table_get_show_gridlines(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if tbl.ShowGridLines then Result := 1 else Result := 0;
end;

procedure ft_table_set_zebra_striping(table: Pointer; enabled: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.ZebraStriping := (enabled <> 0);
end;

function ft_table_get_zebra_striping(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if tbl.ZebraStriping then Result := 1 else Result := 0;
end;

procedure ft_table_on_select(table: Pointer; callback: TFtTableSelectCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableSelectCb := callback;
  CabiRelayFor(tbl).TableSelectUd := user_data;
  if Assigned(callback) then
    tbl.OnSelect := @CabiRelayFor(tbl).HandleTableSelect
  else
    tbl.OnSelect := nil;
end;

procedure ft_table_on_activate(table: Pointer; callback: TFtTableActivateCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableActivateCb := callback;
  CabiRelayFor(tbl).TableActivateUd := user_data;
  if Assigned(callback) then
    tbl.OnActivate := @CabiRelayFor(tbl).HandleTableActivate
  else
    tbl.OnActivate := nil;
end;

procedure ft_table_set_column_icon(table: Pointer; col_idx: cint32; icon: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.SetColumnIcon(col_idx, TFloriaImage(icon));
end;

function ft_table_get_column_icon(table: Pointer; col_idx: cint32): Pointer; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := nil;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := Pointer(tbl.GetColumnIcon(col_idx));
end;

procedure ft_table_set_cell_icon(table: Pointer; row, col: cint32; icon: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.SetCellIcon(row, col, TFloriaImage(icon));
end;

function ft_table_get_cell_icon(table: Pointer; row, col: cint32): Pointer; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := nil;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  Result := Pointer(tbl.GetCellIcon(row, col));
end;

procedure ft_table_on_draw_header(table: Pointer; callback: TFtTableDrawHeaderCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableDrawHeaderCb := callback;
  CabiRelayFor(tbl).TableDrawHeaderUd := user_data;
  if Assigned(callback) then
    tbl.OnDrawHeader := @CabiRelayFor(tbl).HandleTableDrawHeader
  else
    tbl.OnDrawHeader := nil;
end;

procedure ft_table_on_draw_cell(table: Pointer; callback: TFtTableDrawCellCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableDrawCellCb := callback;
  CabiRelayFor(tbl).TableDrawCellUd := user_data;
  if Assigned(callback) then
    tbl.OnDrawCell := @CabiRelayFor(tbl).HandleTableDrawCell
  else
    tbl.OnDrawCell := nil;
end;

procedure ft_table_set_allow_column_resize(table: Pointer; allow: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.AllowColumnResize := (allow <> 0);
end;

function ft_table_get_allow_column_resize(table: Pointer): cint32; cdecl; export;
var
  tbl: TFtTable;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  if tbl.AllowColumnResize then Result := 1;
end;

procedure ft_table_set_column_resizable(table: Pointer; col_idx: cint32; resizable: cint32); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
    col.Resizable := (resizable <> 0);
end;

function ft_table_get_column_resizable(table: Pointer; col_idx: cint32): cint32; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) and col.Resizable then
    Result := 1;
end;

procedure ft_table_set_column_min_width(table: Pointer; col_idx: cint32; min_width: Double); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    col.MinWidth := min_width;
    if col.Width < min_width then
    begin
      col.Width := min_width;
      tbl.RecalculateMetrics();
    end;
  end;
end;

function ft_table_get_column_min_width(table: Pointer; col_idx: cint32): Double; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0.0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
    Result := col.MinWidth;
end;

procedure ft_table_set_column_max_width(table: Pointer; col_idx: cint32; max_width: Double); cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
  begin
    col.MaxWidth := max_width;
    if (max_width > 0.0) and (col.Width > max_width) then
    begin
      col.Width := max_width;
      tbl.RecalculateMetrics();
    end;
  end;
end;

function ft_table_get_column_max_width(table: Pointer; col_idx: cint32): Double; cdecl; export;
var
  tbl: TFtTable;
  col: TFtTableColumn;
begin
  Result := 0.0;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  col := tbl.Columns[col_idx];
  if Assigned(col) then
    Result := col.MaxWidth;
end;

procedure ft_table_auto_fit_column(table: Pointer; col_idx: cint32); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.AutoFitColumn(col_idx);
end;

procedure ft_table_auto_fit_columns(table: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  tbl.AutoFitColumns();
end;

procedure ft_table_on_column_resize(table: Pointer; callback: TFtTableColumnResizeCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableColResizeCb := callback;
  CabiRelayFor(tbl).TableColResizeUd := user_data;
  if Assigned(callback) then
    tbl.OnColumnResize := @CabiRelayFor(tbl).HandleTableColResize
  else
    tbl.OnColumnResize := nil;
end;

procedure ft_table_on_column_click(table: Pointer; callback: TFtTableColumnClickCallback; user_data: Pointer); cdecl; export;
var
  tbl: TFtTable;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  tbl := TFtTable(table);
  CabiRelayFor(tbl).TableColClickCb := callback;
  CabiRelayFor(tbl).TableColClickUd := user_data;
  if Assigned(callback) then
    tbl.OnColumnClick := @CabiRelayFor(tbl).HandleTableColClick
  else
    tbl.OnColumnClick := nil;
end;

function ft_table_row_at(table: Pointer; x, y: cint32): cint32; cdecl; export;
begin
  Result := -1;
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  Result := cint32(TFtTable(table).ItemAtPosition(x, y));
end;

procedure ft_table_set_drop_highlight(table: Pointer; row_index: cint32); cdecl; export;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  TFtTable(table).DropHighlightRow := row_index;
end;

procedure ft_table_on_start_drag(table: Pointer; callback: TFtTableStartDragCallback; user_data: Pointer); cdecl; export;
begin
  if not Assigned(table) or not (TObject(table) is TFtTable) then Exit;
  CabiRelayFor(TFtWidget(table)).TableStartDragCb := callback;
  CabiRelayFor(TFtWidget(table)).TableStartDragUd := user_data;
  if Assigned(callback) then
    TFtTable(table).OnStartDrag := @CabiRelayFor(TFtWidget(table)).HandleTableStartDrag
  else
    TFtTable(table).OnStartDrag := nil;
end;

{ ──────────────────────── Icon Views ────────────────────────────────── }

function ft_icon_view_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  iv: TFtIconView;
begin
  AdjustChildCoordinates(parent, x, y);
  iv := TFtIconView.Create(TFtWidget(parent));
  iv.X := x;
  iv.Y := y;
  iv.Width := w;
  iv.Height := h;
  if Assigned(parent) and (TObject(parent) is TFtContainer) then
    TFtContainer(parent).UpdateScrollBars();
  Result := Pointer(iv);
end;

function ft_icon_view_add_item(icon_view: Pointer; caption: PAnsiChar; icon: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
  sCap: string;
begin
  Result := -1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if Assigned(caption) then sCap := string(caption) else sCap := '';
  Result := iv.AddItem(sCap, TFloriaImage(icon));
end;

function ft_icon_view_add_item_named(icon_view: Pointer; caption: PAnsiChar; icon_name: PAnsiChar): cint32; cdecl; export;
var
  iv: TFtIconView;
  sCap, sName: string;
begin
  Result := -1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if Assigned(caption) then sCap := string(caption) else sCap := '';
  if Assigned(icon_name) then sName := string(icon_name) else sName := '';
  Result := iv.AddItem(sCap, nil, sName);
end;

procedure ft_icon_view_item_set_icon_name(icon_view: Pointer; index: cint32; icon_name: PAnsiChar); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if (index >= 0) and (index < iv.ItemCount) then
  begin
    if Assigned(icon_name) then
      iv.Items[index].IconName := string(icon_name)
    else
      iv.Items[index].IconName := '';
    iv.Invalidate();
  end;
end;

function ft_icon_view_item_get_icon_name(icon_view: Pointer; index: cint32): PAnsiChar; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := '';
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if (index >= 0) and (index < iv.ItemCount) then
    Result := PAnsiChar(iv.Items[index].IconName);
end;

function ft_icon_view_insert_item(icon_view: Pointer; index: cint32; caption: PAnsiChar; icon: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
  sCap: string;
begin
  Result := -1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if Assigned(caption) then sCap := string(caption) else sCap := '';
  Result := iv.InsertItem(index, sCap, TFloriaImage(icon));
end;

procedure ft_icon_view_delete_item(icon_view: Pointer; index: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.DeleteItem(index);
end;

procedure ft_icon_view_clear(icon_view: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.Clear();
end;

function ft_icon_view_get_item_count(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.ItemCount;
end;

function ft_icon_view_get_item_text(icon_view: Pointer; index: cint32): PAnsiChar; cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  Result := nil;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
  begin
    gLastIconItemCaption := AnsiString(it.Text);
    Result := PAnsiChar(gLastIconItemCaption);
  end;
end;

procedure ft_icon_view_set_item_text(icon_view: Pointer; index: cint32; caption: PAnsiChar); cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
  begin
    if Assigned(caption) then it.Text := string(caption) else it.Text := '';
    iv.Invalidate();
  end;
end;

function ft_icon_view_get_item_subtext(icon_view: Pointer; index: cint32): PAnsiChar; cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  Result := nil;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
  begin
    gLastIconItemSubText := AnsiString(it.SubText);
    Result := PAnsiChar(gLastIconItemSubText);
  end;
end;

procedure ft_icon_view_set_item_subtext(icon_view: Pointer; index: cint32; subtext: PAnsiChar); cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
  begin
    if Assigned(subtext) then it.SubText := string(subtext) else it.SubText := '';
    iv.Invalidate();
  end;
end;

function ft_icon_view_get_item_icon(icon_view: Pointer; index: cint32): Pointer; cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  Result := nil;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
    Result := Pointer(it.Icon);
end;

procedure ft_icon_view_set_item_icon(icon_view: Pointer; index: cint32; icon: Pointer); cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then
  begin
    it.Icon := TFloriaImage(icon);
    iv.Invalidate();
  end;
end;

function ft_icon_view_get_item_tag(icon_view: Pointer; index: cint32): cint32; cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then Result := it.Tag;
end;

procedure ft_icon_view_set_item_tag(icon_view: Pointer; index: cint32; tag: cint32); cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then it.Tag := tag;
end;

function ft_icon_view_get_item_data(icon_view: Pointer; index: cint32): Pointer; cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  Result := nil;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then Result := it.Data;
end;

procedure ft_icon_view_set_item_data(icon_view: Pointer; index: cint32; data: Pointer); cdecl; export;
var
  iv: TFtIconView;
  it: TFtIconViewItem;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  it := iv.Items[index];
  if Assigned(it) then it.Data := data;
end;

function ft_icon_view_get_selected_index(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := -1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.SelectedIndex;
end;

procedure ft_icon_view_set_selected_index(icon_view: Pointer; index: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.SelectedIndex := index;
end;

function ft_icon_view_get_multi_select(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := Ord(iv.MultiSelect);
end;

procedure ft_icon_view_set_multi_select(icon_view: Pointer; enabled: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.MultiSelect := (enabled <> 0);
end;

function ft_icon_view_is_item_selected(icon_view: Pointer; index: cint32): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := Ord(iv.IsItemSelected(index));
end;

procedure ft_icon_view_set_item_selected(icon_view: Pointer; index: cint32; selected: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.SetItemSelected(index, selected <> 0);
end;

procedure ft_icon_view_select_all(icon_view: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.SelectAll();
end;

procedure ft_icon_view_clear_selection(icon_view: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.ClearSelection();
end;

function ft_icon_view_get_selected_count(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.GetSelectedCount();
end;

function ft_icon_view_get_selected_indices(icon_view: Pointer; out_indices: Pcint32; max_count: cint32): cint32; cdecl; export;
var
  iv: TFtIconView;
  arr: TIntegerDynArray;
  i, copyCount: Integer;
begin
  Result := 0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) or not Assigned(out_indices) or (max_count <= 0) then Exit;
  iv := TFtIconView(icon_view);
  arr := iv.GetSelectedIndices();
  copyCount := Min(Length(arr), max_count);
  for i := 0 to copyCount - 1 do
    out_indices[i] := arr[i];
  Result := copyCount;
end;

function ft_icon_view_get_zoom_level(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := Ord(iv.ZoomLevel);
end;

procedure ft_icon_view_set_zoom_level(icon_view: Pointer; level: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  if (level >= Ord(Low(TFtIconZoomLevel))) and (level <= Ord(High(TFtIconZoomLevel))) then
    iv.ZoomLevel := TFtIconZoomLevel(level);
end;

procedure ft_icon_view_zoom_in(icon_view: Pointer); cdecl; export;
begin
  if Assigned(icon_view) and (TObject(icon_view) is TFtIconView) then
    TFtIconView(icon_view).ZoomIn();
end;

procedure ft_icon_view_zoom_out(icon_view: Pointer); cdecl; export;
begin
  if Assigned(icon_view) and (TObject(icon_view) is TFtIconView) then
    TFtIconView(icon_view).ZoomOut();
end;

function ft_icon_view_get_icon_size(icon_view: Pointer): cint32; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 48;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.IconSize;
end;

procedure ft_icon_view_set_icon_size(icon_view: Pointer; size: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.IconSize := size;
end;

function ft_icon_view_get_item_width(icon_view: Pointer): Double; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 96.0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.ItemWidth;
end;

procedure ft_icon_view_set_item_width(icon_view: Pointer; width: Double); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.ItemWidth := width;
end;

function ft_icon_view_get_item_height(icon_view: Pointer): Double; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 104.0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.ItemHeight;
end;

procedure ft_icon_view_set_item_height(icon_view: Pointer; height: Double); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.ItemHeight := height;
end;

function ft_icon_view_get_spacing_x(icon_view: Pointer): Double; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 8.0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.SpacingX;
end;

procedure ft_icon_view_set_spacing_x(icon_view: Pointer; spacing: Double); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.SpacingX := spacing;
end;

function ft_icon_view_get_spacing_y(icon_view: Pointer): Double; cdecl; export;
var
  iv: TFtIconView;
begin
  Result := 8.0;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  Result := iv.SpacingY;
end;

procedure ft_icon_view_set_spacing_y(icon_view: Pointer; spacing: Double); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.SpacingY := spacing;
end;

procedure ft_icon_view_scroll_into_view(icon_view: Pointer; index: cint32); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  iv.ScrollIntoView(index);
end;

procedure ft_icon_view_on_select(icon_view: Pointer; callback: TFtIconSelectCallback; user_data: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  CabiRelayFor(iv).IconSelectCb := callback;
  CabiRelayFor(iv).IconSelectUd := user_data;
  if Assigned(callback) then
    iv.OnSelect := @CabiRelayFor(iv).HandleIconSelect
  else
    iv.OnSelect := nil;
end;

procedure ft_icon_view_on_activate(icon_view: Pointer; callback: TFtIconActivateCallback; user_data: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  CabiRelayFor(iv).IconActivateCb := callback;
  CabiRelayFor(iv).IconActivateUd := user_data;
  if Assigned(callback) then
    iv.OnActivate := @CabiRelayFor(iv).HandleIconActivate
  else
    iv.OnActivate := nil;
end;

procedure ft_icon_view_on_context_menu(icon_view: Pointer; callback: TFtIconContextMenuCallback; user_data: Pointer); cdecl; export;
var
  iv: TFtIconView;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  iv := TFtIconView(icon_view);
  CabiRelayFor(iv).IconContextMenuCb := callback;
  CabiRelayFor(iv).IconContextMenuUd := user_data;
  if Assigned(callback) then
    iv.OnContextMenu := @CabiRelayFor(iv).HandleIconContextMenu
  else
    iv.OnContextMenu := nil;
end;

function ft_icon_view_item_at(icon_view: Pointer; x, y: cint32): cint32; cdecl; export;
begin
  Result := -1;
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  Result := cint32(TFtIconView(icon_view).ItemAtPosition(x, y));
end;

procedure ft_icon_view_set_drop_highlight(icon_view: Pointer; index: cint32); cdecl; export;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  TFtIconView(icon_view).DropHighlightIndex := index;
end;

procedure ft_icon_view_on_start_drag(icon_view: Pointer; callback: TFtIconStartDragCallback; user_data: Pointer); cdecl; export;
begin
  if not Assigned(icon_view) or not (TObject(icon_view) is TFtIconView) then Exit;
  CabiRelayFor(TFtWidget(icon_view)).IconStartDragCb := callback;
  CabiRelayFor(TFtWidget(icon_view)).IconStartDragUd := user_data;
  if Assigned(callback) then
    TFtIconView(icon_view).OnStartDrag := @CabiRelayFor(TFtWidget(icon_view)).HandleIconStartDrag
  else
    TFtIconView(icon_view).OnStartDrag := nil;
end;

{ ──────────────────────── File Dialogs ────────────────────────────────── }

{ Handle-based object API }

function ft_file_dialog_create(dialog_type: cint32): Pointer; cdecl; export;
begin
  try
    Result := Pointer(TFtFileDialog.Create(TFtDialogType(dialog_type)));
  except
    Result := nil;
  end;
end;

procedure ft_file_dialog_set_directory(dlg: Pointer; dir: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
    TFtFileDialog(dlg).Directory := string(dir);
end;

function ft_file_dialog_get_directory(dlg: Pointer): PChar; cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
  begin
    gLastPathBarPath := AnsiString(TFtFileDialog(dlg).Directory);
    Result := PChar(gLastPathBarPath);
  end
  else
    Result := nil;
end;

procedure ft_file_dialog_set_default_name(dlg: Pointer; name: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
    TFtFileDialog(dlg).DefaultName := string(name);
end;

procedure ft_file_dialog_set_filter(dlg: Pointer; filter: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
    TFtFileDialog(dlg).Filter := string(filter);
end;

procedure ft_file_dialog_set_show_hidden(dlg: Pointer; show_hidden: cint32); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
    TFtFileDialog(dlg).ShowHiddenFiles := (show_hidden <> 0);
end;

function ft_file_dialog_show_modal(dlg: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
  begin
    if TFtFileDialog(dlg).Execute() then
      Result := 1;
  end;
end;

function ft_file_dialog_get_selected_path(dlg: Pointer): PChar; cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
  begin
    gLastPathBarPath := AnsiString(TFtFileDialog(dlg).SelectedPath);
    Result := PChar(gLastPathBarPath);
  end
  else
    Result := nil;
end;

procedure ft_file_dialog_destroy(dlg: Pointer); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtFileDialog) then
    TFtFileDialog(dlg).Free();
end;

{ Convenience one-shot functions }

function ft_dialog_open_file(title: PChar; default_dir: PChar; filter: PChar): PChar; cdecl; export;
var
  res: string;
begin
  try
    res := FtDialogOpenFile(string(title), string(default_dir), string(filter));
    gLastPathBarPath := AnsiString(res);
    Result := PChar(gLastPathBarPath);
  except
    Result := nil;
  end;
end;

function ft_dialog_save_file(title: PChar; default_dir: PChar; default_name: PChar; filter: PChar): PChar; cdecl; export;
var
  res: string;
begin
  try
    res := FtDialogSaveFile(string(title), string(default_dir), string(default_name), string(filter));
    gLastPathBarPath := AnsiString(res);
    Result := PChar(gLastPathBarPath);
  except
    Result := nil;
  end;
end;

function ft_dialog_select_folder(title: PChar; default_dir: PChar): PChar; cdecl; export;
var
  res: string;
begin
  try
    res := FtDialogSelectFolder(string(title), string(default_dir));
    gLastPathBarPath := AnsiString(res);
    Result := PChar(gLastPathBarPath);
  except
    Result := nil;
  end;
end;

{ ──────────────────────── Message Dialogs ────────────────────────────── }

function ft_message_dialog_create(title, instruction, message: PChar;
  dialog_type, buttons_type: cint32): Pointer; cdecl; export;
var
  t, ins, m: string;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  try
    Result := Pointer(TFtMessageDialog.Create(t, ins, m,
      TFtMessageDialogSeverity(dialog_type), TFtMessageDialogButtons(buttons_type)));
  except
    Result := nil;
  end;
end;

procedure ft_message_dialog_set_details(dlg: Pointer; details: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
  begin
    if Assigned(details) then
      TFtMessageDialog(dlg).Details := string(details)
    else
      TFtMessageDialog(dlg).Details := '';
  end;
end;

procedure ft_message_dialog_set_verification_text(dlg: Pointer; text: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
  begin
    if Assigned(text) then
      TFtMessageDialog(dlg).VerificationText := string(text)
    else
      TFtMessageDialog(dlg).VerificationText := '';
  end;
end;

procedure ft_message_dialog_set_verification_checked(dlg: Pointer; checked: cint32); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
    TFtMessageDialog(dlg).VerificationChecked := (checked <> 0);
end;

function ft_message_dialog_get_verification_checked(dlg: Pointer): cint32; cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) and TFtMessageDialog(dlg).VerificationChecked then
    Result := 1
  else
    Result := 0;
end;

procedure ft_message_dialog_set_custom_icon_svg(dlg: Pointer; svg: PChar); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
  begin
    if Assigned(svg) then
      TFtMessageDialog(dlg).CustomIconSvg := string(svg)
    else
      TFtMessageDialog(dlg).CustomIconSvg := '';
  end;
end;

procedure ft_message_dialog_add_button(dlg: Pointer; caption: PChar;
  modal_result, is_default, is_destructive: cint32); cdecl; export;
var
  cap: string;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
  begin
    if Assigned(caption) then cap := string(caption) else cap := '';
    TFtMessageDialog(dlg).AddButton(cap, modal_result, (is_default <> 0), (is_destructive <> 0));
  end;
end;

procedure ft_message_dialog_clear_buttons(dlg: Pointer); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
    TFtMessageDialog(dlg).ClearButtons();
end;

function ft_message_dialog_show_modal(dlg: Pointer): cint32; cdecl; export;
begin
  Result := mrCancel;
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
  begin
    try
      Result := TFtMessageDialog(dlg).ShowModal();
    except
      Result := mrCancel;
    end;
  end;
end;

procedure ft_message_dialog_destroy(dlg: Pointer); cdecl; export;
begin
  if Assigned(dlg) and (TObject(dlg) is TFtMessageDialog) then
    TFtMessageDialog(dlg).Free();
end;

function ft_show_message(message, title: PChar): cint32; cdecl; export;
var
  m, t: string;
begin
  if Assigned(message) then m := string(message) else m := '';
  if Assigned(title) then t := string(title) else t := '';
  Result := FtShowMessage(m, t);
end;

function ft_show_info(title, instruction, message: PChar): cint32; cdecl; export;
var
  t, ins, m: string;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  Result := FtShowInfo(t, ins, m);
end;

function ft_show_warning(title, instruction, message: PChar): cint32; cdecl; export;
var
  t, ins, m: string;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  Result := FtShowWarning(t, ins, m);
end;

function ft_show_error(title, instruction, message, details: PChar): cint32; cdecl; export;
var
  t, ins, m, d: string;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  if Assigned(details) then d := string(details) else d := '';
  Result := FtShowError(t, ins, m, d);
end;

function ft_confirm(title, instruction, message: PChar): cint32; cdecl; export;
var
  t, ins, m: string;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  if FtConfirm(t, ins, m) then
    Result := 1
  else
    Result := 0;
end;

function ft_confirm_with_verification(title, instruction, message, verification_text: PChar;
  out_verified: Pcint32): cint32; cdecl; export;
var
  t, ins, m, v: string;
  checked: Boolean;
begin
  if Assigned(title) then t := string(title) else t := '';
  if Assigned(instruction) then ins := string(instruction) else ins := '';
  if Assigned(message) then m := string(message) else m := '';
  if Assigned(verification_text) then v := string(verification_text) else v := '';

  checked := False;
  if Assigned(out_verified) and (out_verified^ <> 0) then
    checked := True;

  if FtConfirmWithVerification(t, ins, m, v, checked) then
    Result := 1
  else
    Result := 0;

  if Assigned(out_verified) then
  begin
    if checked then
      out_verified^ := 1
    else
      out_verified^ := 0;
  end;
end;

{ ──────────────────────── Drawing Area Widget ────────────────────────── }

function ft_drawing_area_create(parent: Pointer; x, y, w, h: cint32): Pointer; cdecl; export;
var
  area: TFtDrawingArea;
begin
  area := TFtDrawingArea.Create(TFtWidget(parent));
  area.SetBounds(x, y, w, h);
  Result := area;
end;

procedure ft_drawing_area_set_cursor(area: Pointer; cursor_type: cint32); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
    TFtDrawingArea(area).Cursor := cursor_type;
end;

function ft_drawing_area_get_cursor(area: Pointer): cint32; cdecl; export;
begin
  Result := FT_CURSOR_DEFAULT;
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
    Result := TFtDrawingArea(area).Cursor;
end;

procedure ft_drawing_area_set_clip_to_bounds(area: Pointer; clip: cint32); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
    TFtDrawingArea(area).ClipToBounds := (clip <> 0);
end;

procedure ft_drawing_area_on_paint(area: Pointer; callback: TFtDrawingPaintCallback; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawPaintCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawPaintUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnPaint := @CabiRelayFor(TFtWidget(area)).HandleDrawPaint
    else
      TFtDrawingArea(area).OnPaint := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_down(area: Pointer; callback: TFtDrawingMouseEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawMouseDownCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawMouseDownUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseDown := @CabiRelayFor(TFtWidget(area)).HandleDrawMouseDown
    else
      TFtDrawingArea(area).OnMouseDown := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_up(area: Pointer; callback: TFtDrawingMouseEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawMouseUpCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawMouseUpUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseUp := @CabiRelayFor(TFtWidget(area)).HandleDrawMouseUp
    else
      TFtDrawingArea(area).OnMouseUp := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_move(area: Pointer; callback: TFtDrawingMouseMoveEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawMouseMoveCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawMouseMoveUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseMove := @CabiRelayFor(TFtWidget(area)).HandleDrawMouseMove
    else
      TFtDrawingArea(area).OnMouseMove := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_wheel(area: Pointer; callback: TFtDrawingWheelEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawWheelCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawWheelUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseWheel := @CabiRelayFor(TFtWidget(area)).HandleDrawWheel
    else
      TFtDrawingArea(area).OnMouseWheel := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_enter(area: Pointer; callback: TFtDrawingMouseMoveEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawEnterCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawEnterUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseEnter := @CabiRelayFor(TFtWidget(area)).HandleDrawEnter
    else
      TFtDrawingArea(area).OnMouseEnter := nil;
  end;
end;

procedure ft_drawing_area_on_mouse_leave(area: Pointer; callback: TFtDrawingMouseMoveEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawLeaveCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawLeaveUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnMouseLeave := @CabiRelayFor(TFtWidget(area)).HandleDrawLeave
    else
      TFtDrawingArea(area).OnMouseLeave := nil;
  end;
end;

procedure ft_drawing_area_on_key_down(area: Pointer; callback: TFtDrawingKeyEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawKeyDownCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawKeyDownUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnKeyDown := @CabiRelayFor(TFtWidget(area)).HandleDrawKeyDown
    else
      TFtDrawingArea(area).OnKeyDown := nil;
    TFtDrawingArea(area).SetFocusable(True);
  end;
end;

procedure ft_drawing_area_on_key_up(area: Pointer; callback: TFtDrawingKeyEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawKeyUpCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawKeyUpUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnKeyUp := @CabiRelayFor(TFtWidget(area)).HandleDrawKeyUp
    else
      TFtDrawingArea(area).OnKeyUp := nil;
  end;
end;

procedure ft_drawing_area_on_resize(area: Pointer; callback: TFtDrawingResizeEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(area) and (TObject(area) is TFtDrawingArea) then
  begin
    CabiRelayFor(TFtWidget(area)).DrawResizeCb := callback;
    CabiRelayFor(TFtWidget(area)).DrawResizeUd := user_data;
    if Assigned(callback) then
      TFtDrawingArea(area).OnResize := @CabiRelayFor(TFtWidget(area)).HandleDrawResize
    else
      TFtDrawingArea(area).OnResize := nil;
  end;
end;

{ ──────────────────────── Measurement Ruler Widget ───────────────────── }

function ft_ruler_create(parent: Pointer; orientation: cint32; x, y, w, h: cint32): Pointer; cdecl; export;
var
  ruler: TFtRuler;
begin
  ruler := TFtRuler.Create(TFtWidget(parent), TFtOrientation(orientation));
  ruler.SetBounds(x, y, w, h);
  Result := ruler;
end;

procedure ft_ruler_set_origin_and_scale(ruler: Pointer; origin, scale: Double); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    TFtRuler(ruler).SetOriginAndScale(origin, scale);
end;

procedure ft_ruler_set_pointer_position(ruler: Pointer; pos: Double); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    TFtRuler(ruler).SetPointerPosition(pos);
end;

procedure ft_ruler_set_unit(ruler: Pointer; unit_kind: cint32); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    TFtRuler(ruler).UnitKind := TFtRulerUnit(unit_kind);
end;

function ft_ruler_get_unit(ruler: Pointer): cint32; cdecl; export;
begin
  Result := 0;
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    Result := Ord(TFtRuler(ruler).UnitKind);
end;

procedure ft_ruler_set_show_pointer(ruler: Pointer; show: cint32); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    TFtRuler(ruler).ShowPointer := (show <> 0);
end;

procedure ft_ruler_set_thickness(ruler: Pointer; thickness: cint32); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
    TFtRuler(ruler).Thickness := thickness;
end;

procedure ft_ruler_on_create_guide(ruler: Pointer; callback: TFtRulerGuideEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(ruler) and (TObject(ruler) is TFtRuler) then
  begin
    CabiRelayFor(TFtWidget(ruler)).RulerGuideCb := callback;
    CabiRelayFor(TFtWidget(ruler)).RulerGuideUd := user_data;
    if Assigned(callback) then
      TFtRuler(ruler).OnCreateGuide := @CabiRelayFor(TFtWidget(ruler)).HandleRulerGuide
    else
      TFtRuler(ruler).OnCreateGuide := nil;
  end;
end;

{ ──────────────────────── Numeric Scrubber Widget ────────────────────── }

function ft_scrubber_create(parent: Pointer; x, y, w, h: cint32; label_text: PChar): Pointer; cdecl; export;
var
  ns: TFtScrubber;
begin
  ns := TFtScrubber.Create(TFtWidget(parent));
  ns.SetBounds(x, y, w, h);
  if Assigned(label_text) then
    ns.LabelText := string(label_text);
  Result := ns;
end;

procedure ft_scrubber_set_value(scrubber: Pointer; value: Double); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    TFtScrubber(scrubber).Value := value;
end;

function ft_scrubber_get_value(scrubber: Pointer): Double; cdecl; export;
begin
  Result := 0.0;
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    Result := TFtScrubber(scrubber).Value;
end;

procedure ft_scrubber_set_range(scrubber: Pointer; min_val, max_val: Double); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    TFtScrubber(scrubber).SetRange(min_val, max_val);
end;

function ft_scrubber_get_min(scrubber: Pointer): Double; cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    Result := TFtScrubber(scrubber).Min
  else
    Result := 0.0;
end;

function ft_scrubber_get_max(scrubber: Pointer): Double; cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    Result := TFtScrubber(scrubber).Max
  else
    Result := 0.0;
end;

procedure ft_scrubber_set_step(scrubber: Pointer; step: Double); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    TFtScrubber(scrubber).Step := step;
end;

procedure ft_scrubber_set_decimals(scrubber: Pointer; decimals: cint32); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
    TFtScrubber(scrubber).Decimals := decimals;
end;

procedure ft_scrubber_set_suffix(scrubber: Pointer; suffix: PChar); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
  begin
    if Assigned(suffix) then
      TFtScrubber(scrubber).Suffix := string(suffix)
    else
      TFtScrubber(scrubber).Suffix := '';
  end;
end;

procedure ft_scrubber_set_prefix(scrubber: Pointer; prefix: PChar); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
  begin
    if Assigned(prefix) then
      TFtScrubber(scrubber).Prefix := string(prefix)
    else
      TFtScrubber(scrubber).Prefix := '';
  end;
end;

procedure ft_scrubber_on_change(scrubber: Pointer; callback: TFtScrubberChangeEvent; user_data: Pointer); cdecl; export;
begin
  if Assigned(scrubber) and (TObject(scrubber) is TFtScrubber) then
  begin
    CabiRelayFor(TFtWidget(scrubber)).ScrubberChangeCb := callback;
    CabiRelayFor(TFtWidget(scrubber)).ScrubberChangeUd := user_data;
    if Assigned(callback) then
      TFtScrubber(scrubber).OnChange := @CabiRelayFor(TFtWidget(scrubber)).HandleScrubberChange
    else
      TFtScrubber(scrubber).OnChange := nil;
  end;
end;

{ ──────────────────────── 2D Camera Engine ───────────────────────────── }

function ft_camera2d_create(min_zoom, max_zoom: Double): Pointer; cdecl; export;
var
  cam: PFtCamera2D;
begin
  New(cam);
  cam^.Init(min_zoom, max_zoom);
  Result := cam;
end;

procedure ft_camera2d_destroy(camera: Pointer); cdecl; export;
begin
  if Assigned(camera) then
    Dispose(PFtCamera2D(camera));
end;

procedure ft_camera2d_reset(camera: Pointer); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.Reset();
end;

procedure ft_camera2d_world_to_screen(camera: Pointer; wx, wy: Double; out_sx, out_sy: PDouble); cdecl; export;
var
  sx, sy: Double;
begin
  if Assigned(camera) then
  begin
    PFtCamera2D(camera)^.WorldToScreen(wx, wy, sx, sy);
    if Assigned(out_sx) then out_sx^ := sx;
    if Assigned(out_sy) then out_sy^ := sy;
  end;
end;

procedure ft_camera2d_screen_to_world(camera: Pointer; sx, sy: Double; out_wx, out_wy: PDouble); cdecl; export;
var
  wx, wy: Double;
begin
  if Assigned(camera) then
  begin
    PFtCamera2D(camera)^.ScreenToWorld(sx, sy, wx, wy);
    if Assigned(out_wx) then out_wx^ := wx;
    if Assigned(out_wy) then out_wy^ := wy;
  end;
end;

procedure ft_camera2d_zoom_at(camera: Pointer; pivot_sx, pivot_sy, delta_factor: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.ZoomAt(pivot_sx, pivot_sy, delta_factor);
end;

procedure ft_camera2d_set_zoom_at(camera: Pointer; pivot_sx, pivot_sy, new_zoom: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.SetZoomAt(pivot_sx, pivot_sy, new_zoom);
end;

procedure ft_camera2d_pan_by(camera: Pointer; delta_sx, delta_sy: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.PanBy(delta_sx, delta_sy);
end;

procedure ft_camera2d_fit_rect(camera: Pointer; wx, wy, ww, wh, view_w, view_h, margin: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.FitRect(wx, wy, ww, wh, view_w, view_h, margin);
end;

function ft_camera2d_get_zoom(camera: Pointer): Double; cdecl; export;
begin
  Result := 1.0;
  if Assigned(camera) then
    Result := PFtCamera2D(camera)^.Zoom;
end;

procedure ft_camera2d_set_zoom(camera: Pointer; zoom: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.Zoom := zoom;
end;

procedure ft_camera2d_get_pan(camera: Pointer; out_pan_x, out_pan_y: PDouble); cdecl; export;
begin
  if Assigned(camera) then
  begin
    if Assigned(out_pan_x) then out_pan_x^ := PFtCamera2D(camera)^.PanX;
    if Assigned(out_pan_y) then out_pan_y^ := PFtCamera2D(camera)^.PanY;
  end;
end;

procedure ft_camera2d_set_pan(camera: Pointer; pan_x, pan_y: Double); cdecl; export;
begin
  if Assigned(camera) then
  begin
    PFtCamera2D(camera)^.PanX := pan_x;
    PFtCamera2D(camera)^.PanY := pan_y;
  end;
end;

function ft_camera2d_get_rotation(camera: Pointer): Double; cdecl; export;
begin
  Result := 0.0;
  if Assigned(camera) then
    Result := PFtCamera2D(camera)^.Rotation;
end;

procedure ft_camera2d_set_rotation(camera: Pointer; deg: Double); cdecl; export;
begin
  if Assigned(camera) then
    PFtCamera2D(camera)^.Rotation := deg;
end;

{ ──────────────────────── Icons & Icon Theming ────────────────────────── }

function ft_icon_get_svg(name: PChar; dark_mode: cint32): PChar; cdecl; export;
var
  svg: string;
begin
  if not Assigned(name) then
  begin
    Result := nil;
    Exit;
  end;
  try
    svg := FtGetIconSvg(string(name), dark_mode <> 0);
    if svg = '' then
      Result := nil
    else
    begin
      gLastIconSvg := AnsiString(svg);
      Result := PChar(gLastIconSvg);
    end;
  except
    Result := nil;
  end;
end;

function ft_icon_get_bitmap(name: PChar; width, height, dark_mode: cint32): Pointer; cdecl; export;
var
  w, h: Integer;
begin
  if not Assigned(name) then
  begin
    Result := nil;
    Exit;
  end;
  w := width;
  if w <= 0 then w := 16;
  h := height;
  if h <= 0 then h := 16;
  try
    Result := Pointer(FtGetIconBitmap(string(name), w, h, dark_mode <> 0));
  except
    Result := nil;
  end;
end;

procedure ft_icon_register(name, svg_light, svg_dark: PChar); cdecl; export;
var
  sDark: string;
begin
  if not Assigned(name) or not Assigned(svg_light) then Exit;
  if Assigned(svg_dark) then
    sDark := string(svg_dark)
  else
    sDark := '';
  try
    FtRegisterIcon(string(name), string(svg_light), sDark);
  except
  end;
end;

function ft_icon_has(name: PChar): cint32; cdecl; export;
begin
  if not Assigned(name) then
  begin
    Result := 0;
    Exit;
  end;
  try
    if FtIconManager().HasIcon(string(name)) then
      Result := 1
    else
      Result := 0;
  except
    Result := 0;
  end;
end;

procedure ft_icon_set_monochrome_colors(light_color, dark_color: PChar); cdecl; export;
var
  sLight, sDark: string;
begin
  sLight := '';
  sDark := '';
  if Assigned(light_color) then sLight := string(light_color);
  if Assigned(dark_color) then sDark := string(dark_color);
  try
    FtIconManager().SetMonochromeColors(sLight, sDark);
  except
  end;
end;

{ ──────────────────────── GPU & Tessellator C-ABI ──────────────────────── }

function ft_gpu_is_available(): cint32; cdecl; export;
begin
  if FtGpuIsAvailable() then Result := 1 else Result := 0;
end;

function ft_batch_create(): Pointer; cdecl; export;
begin
  Result := Pointer(TFtRenderBatch.Create());
end;

procedure ft_batch_destroy(batch: Pointer); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).Free();
end;

procedure ft_batch_clear(batch: Pointer); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).Clear();
end;

procedure ft_batch_get_stats(batch: Pointer; stats: PFtBatchStats); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) and Assigned(stats) then
    stats^ := TFtRenderBatch(batch).GetStats();
end;

procedure ft_batch_emit_rect(batch: Pointer; x, y, w, h: Single; color: cuint32; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).EmitRect(x, y, w, h, color, blend_mode);
end;

procedure ft_batch_emit_textured_rect(batch: Pointer; x, y, w, h, u0, v0, u1, v1: Single;
  tex_id: cuint32; opacity: Single; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).EmitTexturedRect(x, y, w, h, u0, v0, u1, v1, tex_id, opacity, blend_mode);
end;

procedure ft_batch_emit_rounded_rect(batch: Pointer; x, y, w, h, radius: Single;
  fill_color, border_color: cuint32; border_width: Single; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).EmitRoundedRect(x, y, w, h, radius, fill_color, border_color, border_width, blend_mode);
end;

procedure ft_batch_emit_box_shadow(batch: Pointer; x, y, w, h, radius, offset_x, offset_y,
  blur_radius, spread: Single; shadow_color: cuint32; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).EmitBoxShadow(x, y, w, h, radius, offset_x, offset_y, blur_radius, spread, shadow_color, blend_mode);
end;

procedure ft_batch_emit_linear_gradient(batch: Pointer; x, y, w, h: Single;
  color_start, color_end: cuint32; angle_deg: Single; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) then
    TFtRenderBatch(batch).EmitLinearGradient(x, y, w, h, color_start, color_end, angle_deg, blend_mode);
end;

procedure ft_batch_emit_path_mesh(batch, mesh: Pointer; color: cuint32; blend_mode: cint32); cdecl; export;
begin
  if Assigned(batch) and (TObject(batch) is TFtRenderBatch) and
     Assigned(mesh) and (TObject(mesh) is TFtTessMesh) then
    TFtRenderBatch(batch).EmitPathMesh(TFtTessMesh(mesh), color, blend_mode);
end;

function ft_tessmesh_create(): Pointer; cdecl; export;
begin
  Result := Pointer(TFtTessMesh.Create());
end;

procedure ft_tessmesh_destroy(mesh: Pointer); cdecl; export;
begin
  if Assigned(mesh) and (TObject(mesh) is TFtTessMesh) then
    TFtTessMesh(mesh).Free();
end;

procedure ft_tessmesh_clear(mesh: Pointer); cdecl; export;
begin
  if Assigned(mesh) and (TObject(mesh) is TFtTessMesh) then
    TFtTessMesh(mesh).Clear();
end;

procedure ft_tessmesh_get_counts(mesh: Pointer; vertex_count, index_count: Pcint32); cdecl; export;
begin
  if Assigned(mesh) and (TObject(mesh) is TFtTessMesh) then
  begin
    if Assigned(vertex_count) then vertex_count^ := TFtTessMesh(mesh).VertexCount;
    if Assigned(index_count) then index_count^ := TFtTessMesh(mesh).IndexCount;
  end;
end;

function ft_tessellator_create(): Pointer; cdecl; export;
begin
  Result := Pointer(TFtGPUTessellator.Create());
end;

procedure ft_tessellator_destroy(tess: Pointer); cdecl; export;
begin
  if Assigned(tess) and (TObject(tess) is TFtGPUTessellator) then
    TFtGPUTessellator(tess).Free();
end;

procedure ft_tessellator_stroke_polyline(tess, mesh: Pointer; points: PFtPoint2D; count: cint32;
  closed: cint32; stroke_width: Single; join_style, cap_style: cint32;
  miter_limit: Single; aa_fringe: cint32); cdecl; export;
var
  arr: array of TFtPoint2D;
  i: Integer;
begin
  if Assigned(tess) and (TObject(tess) is TFtGPUTessellator) and
     Assigned(mesh) and (TObject(mesh) is TFtTessMesh) and
     Assigned(points) and (count > 0) then
  begin
    SetLength(arr, count);
    for i := 0 to count - 1 do
      arr[i] := points[i];
    TFtGPUTessellator(tess).StrokePolyline(TFtTessMesh(mesh), arr, closed <> 0, stroke_width, join_style, cap_style, miter_limit, aa_fringe <> 0);
  end;
end;

procedure ft_tessellator_stroke_bezier(tess, mesh: Pointer;
  p0x, p0y, p1x, p1y, p2x, p2y, p3x, p3y, stroke_width: Single;
  join_style, cap_style: cint32; miter_limit: Single; aa_fringe: cint32); cdecl; export;
begin
  if Assigned(tess) and (TObject(tess) is TFtGPUTessellator) and
     Assigned(mesh) and (TObject(mesh) is TFtTessMesh) then
    TFtGPUTessellator(tess).StrokeBezier(
      TFtTessMesh(mesh),
      FtPoint2D(p0x, p0y), FtPoint2D(p1x, p1y), FtPoint2D(p2x, p2y), FtPoint2D(p3x, p3y),
      stroke_width, join_style, cap_style, miter_limit, aa_fringe <> 0);
end;

procedure ft_tessellator_fill_polygon(tess, mesh: Pointer; points: PFtPoint2D; count: cint32; aa_fringe: cint32); cdecl; export;
var
  arr: array of TFtPoint2D;
  i: Integer;
begin
  if Assigned(tess) and (TObject(tess) is TFtGPUTessellator) and
     Assigned(mesh) and (TObject(mesh) is TFtTessMesh) and
     Assigned(points) and (count > 0) then
  begin
    SetLength(arr, count);
    for i := 0 to count - 1 do
      arr[i] := points[i];
    TFtGPUTessellator(tess).FillPolygon(TFtTessMesh(mesh), arr, aa_fringe <> 0);
  end;
end;

function ft_renderer_create(): Pointer; cdecl; export;
begin
  Result := Pointer(TFtGPURenderer.Create());
end;

procedure ft_renderer_destroy(renderer: Pointer); cdecl; export;
begin
  if Assigned(renderer) and (TObject(renderer) is TFtGPURenderer) then
    TFtGPURenderer(renderer).Free();
end;

procedure ft_renderer_begin(renderer: Pointer; viewport_w, viewport_h: cint32); cdecl; export;
begin
  if Assigned(renderer) and (TObject(renderer) is TFtGPURenderer) then
    TFtGPURenderer(renderer).BeginFrame(viewport_w, viewport_h);
end;

procedure ft_renderer_end(renderer: Pointer); cdecl; export;
begin
  if Assigned(renderer) and (TObject(renderer) is TFtGPURenderer) then
    TFtGPURenderer(renderer).EndFrame();
end;

function ft_renderer_get_batch(renderer: Pointer): Pointer; cdecl; export;
begin
  if Assigned(renderer) and (TObject(renderer) is TFtGPURenderer) then
    Result := Pointer(TFtGPURenderer(renderer).Batch)
  else
    Result := nil;
end;

function ft_renderer_get_tessellator(renderer: Pointer): Pointer; cdecl; export;
begin
  if Assigned(renderer) and (TObject(renderer) is TFtGPURenderer) then
    Result := Pointer(TFtGPURenderer(renderer).Tessellator)
  else
    Result := nil;
end;

exports
  ft_init,
  ft_main_loop,
  ft_quit,
  ft_window_create,
  ft_egl_is_available,
  ft_backend_enable_egl,
  ft_backend_is_egl_enabled,
  ft_egl_window_create,
  ft_window_is_hardware_accelerated,
  ft_window_set_hardware_accelerated,
  ft_window_set_swap_interval,
  ft_window_make_current,
  ft_window_release_current,
  ft_window_on_gl_draw,
  ft_widget_invalidate,
  ft_window_repaint,
  ft_window_set_title,
  ft_window_set_window_class,
  ft_window_set_borderless,
  ft_window_get_borderless,
  ft_window_set_skip_taskbar,
  ft_window_get_skip_taskbar,
  ft_window_set_window_type,
  ft_window_get_window_type,
  ft_window_set_position,
  ft_window_set_size,
  ft_window_get_position,
  ft_window_set_opacity,
  ft_window_get_opacity,
  ft_window_set_background_opacity,
  ft_window_get_background_opacity,
  ft_window_set_background_blur,
  ft_window_get_background_blur,
  ft_window_set_extended_client_area,
  ft_window_get_extended_client_area,
  ft_window_get_controls_inset,
  ft_window_on_controls_inset_changed,
  ft_window_begin_move,
  ft_window_begin_resize,
  ft_window_show_modal,
  ft_window_set_modal_result,
  ft_window_get_modal_result,
  ft_window_bring_to_front,
  ft_widget_show,
  ft_widget_hide,
  ft_widget_get_visible,
  ft_widget_set_visible,
  ft_widget_is_showing,
  ft_widget_set_focus,
  ft_widget_has_focus,
  ft_widget_set_focusable,
  ft_widget_get_focusable,
  ft_widget_set_accepts_tab,
  ft_widget_get_accepts_tab,
  ft_widget_set_enabled,
  ft_widget_get_enabled,
  ft_widget_set_hint,
  ft_widget_get_hint,
  ft_widget_get_effective_hint,
  ft_widget_set_show_hint,
  ft_widget_get_show_hint,
  ft_set_hint_delay,
  ft_get_hint_delay,
  ft_button_create,
  ft_toggle_button_create,
  ft_button_on_click,
  ft_button_set_toggle,
  ft_button_get_toggle,
  ft_button_set_toggled,
  ft_button_get_toggled,
  ft_button_get_state,
  ft_button_on_hover,
  ft_button_on_press,
  ft_button_on_toggle,
  ft_button_set_corner_radius,
  ft_button_get_corner_radius,
  ft_button_set_shadow,
  ft_button_get_shadow,
  ft_button_set_flat,
  ft_button_get_flat,
  ft_button_set_text,
  ft_button_get_text,
  ft_button_set_icon_file,
  ft_button_set_icon_svg,
  ft_button_set_icon_bitmap,
  ft_button_get_icon_bitmap,
  ft_button_clear_icon,
  ft_button_set_icon_position,
  ft_button_get_icon_position,
  ft_button_set_icon_size,
  ft_button_get_icon_size,
  ft_button_set_icon_gap,
  ft_button_get_icon_gap,
  ft_button_on_paint_icon,
  ft_button_on_paint,
  ft_button_set_alignment,
  ft_button_get_alignment,
  ft_button_set_padding_x,
  ft_button_get_padding_x,
  ft_window_button_create,
  ft_window_button_set_kind,
  ft_window_button_get_kind,
  ft_window_button_set_style,
  ft_window_button_get_style,
  ft_window_button_set_glyph_arm,
  ft_window_button_get_glyph_arm,
  ft_window_button_on_click,
  ft_window_button_on_hover,
  ft_window_button_on_press,
  ft_window_button_set_transition_duration,
  ft_window_button_get_transition_duration,
  ft_window_button_get_hover_progress,
  ft_window_button_draw,
  ft_switch_create,
  ft_switch_set_checked,
  ft_switch_get_checked,
  ft_switch_toggle,
  ft_switch_set_toggled,
  ft_switch_get_toggled,
  ft_switch_get_state,
  ft_switch_on_change,
  ft_switch_on_hover,
  ft_switch_set_corner_radius,
  ft_switch_get_corner_radius,
  ft_switch_set_shadow,
  ft_switch_get_shadow,
  ft_switch_set_text,
  ft_switch_get_text,
  ft_switch_set_transition_duration,
  ft_switch_get_transition_duration,
  ft_system_font_get,
  ft_system_font_set,
  ft_widget_set_font,
  ft_widget_get_font,
  ft_screen_dpi_get,
  ft_screen_dpi_set,
  ft_font_gamma_get,
  ft_font_gamma_set,
  ft_font_create,
  ft_font_ascii_advance,
  ft_font_text_width,
  ft_font_get_metrics,
  ft_theme_set,
  ft_theme_get,
  ft_theme_get_available,
  ft_theme_load_file,
  ft_theme_load_dir,
  ft_theme_set_dark_mode,
  ft_theme_get_dark_mode,
  ft_theme_has_dark_mode,
  ft_theme_is_explicit_dark_mode,
  ft_theme_set_corner_radius,
  ft_theme_get_corner_radius,
  ft_theme_set_shadow,
  ft_theme_get_shadow,
  ft_label_create,
  ft_label_set_text,
  ft_label_get_text,
  ft_label_set_selectable,
  ft_label_get_selectable,
  ft_label_get_selected_text,
  ft_label_select_all,
  ft_label_clear_selection,
  ft_label_copy,
  ft_label_set_alignment,
  ft_label_get_alignment,
  ft_label_set_color,
  ft_label_reset_color,
  ft_label_set_word_wrap,
  ft_label_get_word_wrap,
  ft_label_set_wrap,
  ft_label_get_wrap,
  ft_clipboard_set_text,
  ft_clipboard_get_text,
  ft_text_input_create,
  ft_text_input_set_text,
  ft_text_input_get_text,
  ft_text_input_set_placeholder,
  ft_text_input_get_placeholder,
  ft_text_input_set_readonly,
  ft_text_input_get_readonly,
  ft_text_input_on_change,
  ft_text_input_on_submit,
  ft_text_input_set_corner_radius,
  ft_text_input_get_corner_radius,
  ft_text_input_select_all,
  ft_text_input_clear_selection,
  ft_text_input_get_cursor_pos,
  ft_text_input_set_cursor_pos,
  ft_text_input_set_is_password,
  ft_text_input_get_is_password,
  ft_text_area_create,
  ft_text_area_set_text,
  ft_text_area_get_text,
  ft_text_area_set_placeholder,
  ft_text_area_get_placeholder,
  ft_text_area_set_readonly,
  ft_text_area_get_readonly,
  ft_text_area_on_change,
  ft_text_area_set_corner_radius,
  ft_text_area_get_corner_radius,
  ft_text_area_set_scrollbar_mode,
  ft_text_area_get_scrollbar_mode,
  ft_text_area_get_vscrollbar,
  ft_text_area_get_hscrollbar,
  ft_scroll_bar_create,
  ft_scroll_bar_set_orientation,
  ft_scroll_bar_get_orientation,
  ft_scroll_bar_set_range,
  ft_scroll_bar_set_value,
  ft_scroll_bar_get_value,
  ft_scroll_bar_get_min,
  ft_scroll_bar_get_max,
  ft_scroll_bar_get_page_size,
  ft_scroll_bar_set_step,
  ft_scroll_bar_get_step,
  ft_scroll_bar_on_scroll,
  ft_scroll_bar_set_corner_radius,
  ft_container_create,
  ft_panel_create,
  ft_container_set_scrollbar_mode,
  ft_container_get_scrollbar_mode,
  ft_container_set_content_size,
  ft_container_get_content_size,
  ft_container_set_scroll_pos,
  ft_container_get_scroll_x,
  ft_container_get_scroll_y,
  ft_container_set_corner_radius,
  ft_container_get_corner_radius,
  ft_container_set_backdrop_blur,
  ft_container_get_backdrop_blur,
  ft_container_set_padding,
  ft_container_set_draw_frame,
  ft_container_get_draw_frame,
  ft_container_set_draw_focus_ring,
  ft_container_get_draw_focus_ring,
  ft_container_set_auto_content_size,
  ft_container_get_auto_content_size,
  ft_container_get_vscrollbar,
  ft_container_get_hscrollbar,
  ft_container_on_scroll,
  ft_container_get_client_rect,
  ft_container_get_render_area,
  ft_container_get_inner_radius,
  ft_container_get_effective_corner_radius,
  ft_container_update_scrollbars,
  ft_check_box_create,
  ft_check_box_set_checked,
  ft_check_box_get_checked,
  ft_check_box_toggle,
  ft_check_box_set_text,
  ft_check_box_get_text,
  ft_check_box_set_corner_radius,
  ft_check_box_get_corner_radius,
  ft_check_box_on_change,
  ft_radio_button_create,
  ft_radio_button_set_checked,
  ft_radio_button_get_checked,
  ft_radio_button_set_group,
  ft_radio_button_get_group,
  ft_radio_button_set_text,
  ft_radio_button_get_text,
  ft_radio_button_on_change,
  ft_combo_box_create,
  ft_combo_box_add_item,
  ft_combo_box_clear,
  ft_combo_box_get_item_count,
  ft_combo_box_get_item,
  ft_combo_box_set_selected,
  ft_combo_box_get_selected,
  ft_combo_box_get_selected_text,
  ft_combo_box_set_text,
  ft_combo_box_get_text,
  ft_combo_box_set_placeholder,
  ft_combo_box_get_placeholder,
  ft_combo_box_set_editable,
  ft_combo_box_get_editable,
  ft_combo_box_set_corner_radius,
  ft_combo_box_get_corner_radius,
  ft_combo_box_popup,
  ft_combo_box_on_change,
  ft_segmented_control_create,
  ft_segmented_control_add_segment,
  ft_segmented_control_clear,
  ft_segmented_control_get_count,
  ft_segmented_control_set_selected_index,
  ft_segmented_control_get_selected_index,
  ft_segmented_control_get_selected_text,
  ft_segmented_control_get_segment_text,
  ft_segmented_control_set_segment_text,
  ft_segmented_control_set_items_text,
  ft_segmented_control_set_corner_radius,
  ft_segmented_control_get_corner_radius,
  ft_segmented_control_attach_notebook,
  ft_segmented_control_on_select,
  ft_slider_create,
  ft_slider_set_orientation,
  ft_slider_get_orientation,
  ft_slider_set_range,
  ft_slider_get_min,
  ft_slider_get_max,
  ft_slider_set_value,
  ft_slider_get_value,
  ft_slider_set_step,
  ft_slider_get_step,
  ft_slider_set_thumb_size,
  ft_slider_get_thumb_size,
  ft_slider_on_change,
  ft_progress_bar_create,
  ft_progress_bar_set_orientation,
  ft_progress_bar_get_orientation,
  ft_progress_bar_set_range,
  ft_progress_bar_get_min,
  ft_progress_bar_get_max,
  ft_progress_bar_set_value,
  ft_progress_bar_get_value,
  ft_progress_bar_set_indeterminate,
  ft_progress_bar_get_indeterminate,
  ft_progress_bar_set_show_text,
  ft_progress_bar_get_show_text,
  ft_progress_bar_set_text_format,
  ft_progress_bar_get_text_format,
  ft_progress_bar_set_corner_radius,
  ft_progress_bar_get_corner_radius,
  ft_main_menu_create,
  ft_main_menu_add_menu,
  ft_main_menu_add_item,
  ft_main_menu_item_count,
  ft_main_menu_get_item,
  ft_main_menu_close,
  ft_context_menu_create,
  ft_context_menu_add_item,
  ft_context_menu_add_check_item,
  ft_context_menu_add_separator,
  ft_context_menu_add_submenu,
  ft_context_menu_item_count,
  ft_context_menu_get_item,
  ft_context_menu_show,
  ft_context_menu_close,
  ft_context_menu_clear,
  ft_context_menu_set_corner_radius,
  ft_menu_plate_draw,
  ft_menu_header_draw,
  ft_menu_item_draw,
  ft_menu_separator_draw,
  ft_theme_get_menu_color,
  ft_menu_item_set_text,
  ft_menu_item_get_text,
  ft_menu_item_set_shortcut,
  ft_menu_item_get_shortcut,
  ft_menu_item_set_enabled,
  ft_menu_item_get_enabled,
  ft_menu_item_set_checked,
  ft_menu_item_get_checked,
  ft_menu_item_set_checkable,
  ft_menu_item_get_checkable,
  ft_menu_item_set_submenu,
  ft_menu_item_get_submenu,
  ft_menu_item_on_click,
  ft_menu_item_set_tag,
  ft_menu_item_get_tag,
  ft_widget_set_context_menu,
  ft_widget_get_context_menu,
  ft_window_set_context_menu,
  ft_window_get_context_menu,
  ft_window_set_main_menu,
  ft_window_get_main_menu,
  ft_widget_set_style_class,
  ft_widget_get_style_class,
  ft_widget_set_style_id,
  ft_widget_get_style_id,
  ft_widget_set_style,
  ft_widget_get_style,
  ft_widget_set_opacity,
  ft_widget_get_opacity,
  ft_widget_get_parent_render_area,
  ft_style_load_css_file,
  ft_style_load_css_string,
  ft_style_append_css_string,
  ft_animation_is_running,
  ft_bitmap_create,
  ft_bitmap_load_file,
  ft_bitmap_load_memory,
  ft_bitmap_create_from_rgba,
  ft_bitmap_create_from_bgra,
  ft_bitmap_get_width,
  ft_bitmap_get_height,
  ft_bitmap_get_stride,
  ft_bitmap_get_pixels,
  ft_bitmap_create_scaled,
  ft_bitmap_destroy,
  ft_bitmap_save_to_file,
  ft_image_create,
  ft_image_load_file,
  ft_image_load_memory,
  ft_image_load_svg_file,
  ft_image_load_svg_string,
  ft_image_invalidate_cache,
  ft_image_set_bitmap,
  ft_image_get_bitmap,
  ft_image_set_scale_mode,
  ft_image_get_scale_mode,
  ft_image_set_opacity,
  ft_image_get_opacity,
  ft_image_play,
  ft_image_pause,
  ft_image_stop,
  ft_image_is_playing,
  ft_image_get_frame_count,
  ft_image_get_current_frame,
  ft_image_set_current_frame,
  ft_image_set_autoplay,
  ft_image_get_autoplay,
  ft_image_is_svg_animated,
  ft_bitmap_create_from_svg,
  ft_bitmap_create_from_svg_file,
  ft_canvas_draw_image,
  ft_canvas_draw_image_scaled,
  ft_canvas_draw_image_part,
  ft_canvas_draw_svg,
  ft_canvas_draw_svg_file,
  ft_canvas_push_alpha,
  ft_canvas_pop_alpha,
  ft_canvas_reset_alpha,
  ft_canvas_get_alpha,
  ft_canvas_draw_rect,
  ft_canvas_draw_rounded_rect,
  ft_canvas_draw_rounded_rect_outline,
  ft_canvas_draw_shadow,
  ft_canvas_draw_line,
  ft_canvas_draw_circle,
  ft_canvas_draw_text,
  ft_canvas_draw_text_left,
  ft_canvas_draw_text_centered,
  ft_canvas_push_clip_rect,
  ft_canvas_pop_clip_rect,
  ft_canvas_push_clip_rounded_rect,
  ft_canvas_pop_clip_rounded_rect,
  ft_canvas_reset_clipping,

  // Notebook
  ft_notebook_create,
  ft_notebook_add_tab,
  ft_notebook_remove_tab,
  ft_notebook_clear,
  ft_notebook_get_page_count,
  ft_notebook_get_page,
  ft_notebook_set_active_index,
  ft_notebook_get_active_index,
  ft_notebook_set_tab_height,
  ft_notebook_get_tab_height,
  ft_notebook_on_tab_change,
  ft_notebook_set_max_tab_width,
  ft_notebook_get_max_tab_width,
  ft_notebook_set_min_tab_width,
  ft_notebook_get_min_tab_width,
  ft_notebook_set_scroll_offset,
  ft_notebook_get_scroll_offset,
  ft_notebook_ensure_tab_visible,
  ft_notebook_on_tab_close,
  ft_notebook_tab_at,
  ft_notebook_set_drop_highlight,
  ft_tab_page_set_title,
  ft_tab_page_get_title,
  ft_tab_page_set_closeable,
  ft_tab_page_get_closeable,
  ft_tab_page_set_icon,
  ft_tab_page_get_icon,

  // Splitter
  ft_splitter_create,
  ft_splitter_set_panes,
  ft_splitter_get_pane1,
  ft_splitter_get_pane2,
  ft_splitter_set_orientation,
  ft_splitter_get_orientation,
  ft_splitter_set_pos,
  ft_splitter_get_pos,
  ft_splitter_set_ratio,
  ft_splitter_set_splitter_size,
  ft_splitter_get_splitter_size,
  ft_splitter_set_min_sizes,
  ft_splitter_get_min_pane1_size,
  ft_splitter_get_min_pane2_size,
  ft_splitter_on_position_change,

  // TreeView
  ft_tree_view_create,
  ft_tree_view_add_node,
  ft_tree_view_clear,
  ft_tree_view_get_root,
  ft_tree_view_get_selected_node,
  ft_tree_view_set_selected_node,
  ft_tree_view_set_item_height,
  ft_tree_view_get_item_height,
  ft_tree_view_set_indent_width,
  ft_tree_view_get_indent_width,
  ft_tree_view_on_select,
  ft_tree_view_node_at,
  ft_tree_view_set_drop_highlight,
  ft_tree_node_add_child,
  ft_tree_node_delete_child,
  ft_tree_node_get_child_count,
  ft_tree_node_get_child,
  ft_tree_node_get_parent,
  ft_tree_node_set_text,
  ft_tree_node_get_text,
  ft_tree_node_set_expanded,
  ft_tree_node_get_expanded,
  ft_tree_node_set_icon,
  ft_tree_node_get_icon,
  ft_tree_node_set_icon_selected,
  ft_tree_node_get_icon_selected,
  ft_tree_node_set_is_header,
  ft_tree_node_get_is_header,
  ft_tree_node_set_data,
  ft_tree_node_get_data,
  ft_tree_node_set_tag,
  ft_tree_node_get_tag,

  // Table
  ft_table_create,
  ft_table_add_column,
  ft_table_get_column_count,
  ft_table_set_column_title,
  ft_table_get_column_title,
  ft_table_set_column_width,
  ft_table_get_column_width,
  ft_table_set_column_alignment,
  ft_table_get_column_alignment,
  ft_table_set_column_icon,
  ft_table_get_column_icon,
  ft_table_add_row,
  ft_table_delete_row,
  ft_table_clear,
  ft_table_clear_all,
  ft_table_get_row_count,
  ft_table_set_cell,
  ft_table_get_cell,
  ft_table_set_cell_icon,
  ft_table_get_cell_icon,
  ft_table_set_selected_row,
  ft_table_get_selected_row,
  ft_table_set_multi_select,
  ft_table_get_multi_select,
  ft_table_is_row_selected,
  ft_table_set_row_selected,
  ft_table_select_all,
  ft_table_clear_selection,
  ft_table_get_selected_row_count,
  ft_table_get_selected_rows,
  ft_table_set_header_height,
  ft_table_get_header_height,
  ft_table_set_row_height,
  ft_table_get_row_height,
  ft_table_set_show_gridlines,
  ft_table_get_show_gridlines,
  ft_table_set_zebra_striping,
  ft_table_get_zebra_striping,
  ft_table_on_select,
  ft_table_on_activate,
  ft_table_on_draw_header,
  ft_table_on_draw_cell,
  ft_table_set_allow_column_resize,
  ft_table_get_allow_column_resize,
  ft_table_set_column_resizable,
  ft_table_get_column_resizable,
  ft_table_set_column_min_width,
  ft_table_get_column_min_width,
  ft_table_set_column_max_width,
  ft_table_get_column_max_width,
  ft_table_auto_fit_column,
  ft_table_auto_fit_columns,
  ft_table_on_column_resize,
  ft_table_on_column_click,
  ft_table_row_at,
  ft_table_set_drop_highlight,
  ft_table_on_start_drag,
  ft_table_set_column_sort_order,
  ft_table_get_column_sort_order,

  // IconView
  ft_icon_view_create,
  ft_icon_view_add_item,
  ft_icon_view_add_item_named,
  ft_icon_view_item_set_icon_name,
  ft_icon_view_item_get_icon_name,
  ft_icon_view_insert_item,
  ft_icon_view_delete_item,
  ft_icon_view_clear,
  ft_icon_view_get_item_count,
  ft_icon_view_get_item_text,
  ft_icon_view_set_item_text,
  ft_icon_view_get_item_subtext,
  ft_icon_view_set_item_subtext,
  ft_icon_view_get_item_icon,
  ft_icon_view_set_item_icon,
  ft_icon_view_get_item_tag,
  ft_icon_view_set_item_tag,
  ft_icon_view_get_item_data,
  ft_icon_view_set_item_data,
  ft_icon_view_get_selected_index,
  ft_icon_view_set_selected_index,
  ft_icon_view_get_multi_select,
  ft_icon_view_set_multi_select,
  ft_icon_view_is_item_selected,
  ft_icon_view_set_item_selected,
  ft_icon_view_select_all,
  ft_icon_view_clear_selection,
  ft_icon_view_get_selected_count,
  ft_icon_view_get_selected_indices,
  ft_icon_view_get_zoom_level,
  ft_icon_view_set_zoom_level,
  ft_icon_view_zoom_in,
  ft_icon_view_zoom_out,
  ft_icon_view_get_icon_size,
  ft_icon_view_set_icon_size,
  ft_icon_view_get_item_width,
  ft_icon_view_set_item_width,
  ft_icon_view_get_item_height,
  ft_icon_view_set_item_height,
  ft_icon_view_get_spacing_x,
  ft_icon_view_set_spacing_x,
  ft_icon_view_get_spacing_y,
  ft_icon_view_set_spacing_y,
  ft_icon_view_scroll_into_view,
  ft_icon_view_on_select,
  ft_icon_view_on_activate,
  ft_icon_view_on_context_menu,
  ft_icon_view_item_at,
  ft_icon_view_set_drop_highlight,
  ft_icon_view_on_start_drag,

  // PathBar
  ft_path_bar_create,
  ft_path_bar_set_path,
  ft_path_bar_get_path,
  ft_path_bar_set_mode,
  ft_path_bar_get_mode,
  ft_path_bar_on_navigate,
  ft_path_bar_on_mode_change,
  ft_path_bar_get_input,
  ft_path_bar_set_show_edit_button,
  ft_path_bar_get_show_edit_button,
  ft_path_bar_set_root_display_name,
  ft_path_bar_get_root_display_name,
  ft_path_bar_set_corner_radius,
  ft_path_bar_get_corner_radius,
  ft_path_bar_segment_at,
  ft_path_bar_get_segment_path,
  ft_path_bar_set_drop_highlight,

  // UrlEntry
  ft_url_bar_create,
  ft_url_bar_set_url,
  ft_url_bar_get_url,
  ft_url_bar_set_security_state,
  ft_url_bar_get_security_state,
  ft_url_bar_set_bookmarked,
  ft_url_bar_get_bookmarked,
  ft_url_bar_set_show_security_chip,
  ft_url_bar_get_show_security_chip,
  ft_url_bar_set_show_security_badge_text,
  ft_url_bar_get_show_security_badge_text,
  ft_url_bar_set_show_bookmark_button,
  ft_url_bar_get_show_bookmark_button,
  ft_url_bar_set_auto_prefix_https,
  ft_url_bar_get_auto_prefix_https,
  ft_url_bar_set_corner_radius,
  ft_url_bar_get_corner_radius,
  ft_url_bar_set_editing,
  ft_url_bar_get_editing,
  ft_url_bar_on_submit,
  ft_url_bar_on_security_click,
  ft_url_bar_on_bookmark_click,
  ft_url_bar_on_action_click,
  ft_url_bar_get_input,

  // File Dialogs
  ft_file_dialog_create,
  ft_file_dialog_set_directory,
  ft_file_dialog_get_directory,
  ft_file_dialog_set_default_name,
  ft_file_dialog_set_filter,
  ft_file_dialog_set_show_hidden,
  ft_file_dialog_show_modal,
  ft_file_dialog_get_selected_path,
  ft_file_dialog_destroy,
  ft_dialog_open_file,
  ft_dialog_save_file,
  ft_dialog_select_folder,

  // Icons & Icon Theming
  ft_icon_get_svg,
  ft_icon_get_bitmap,
  ft_icon_register,
  ft_icon_has,
  ft_icon_set_monochrome_colors,

  // Window grab & native handle
  ft_window_grab_input,
  ft_window_ungrab_input,
  ft_window_grab_popup_input,
  ft_window_on_popup_dismiss,
  ft_window_get_native_handle,

  // Screen & Backend
  ft_screen_get_width,
  ft_screen_get_height,
  ft_register_event_filter,
  ft_set_tick_callback,
  ft_set_timer,
  ft_backend_get_connection,
  ft_backend_get_screen,
  ft_backend_get_key_symbols,

  // Window Strut & Widget lifecycle
  ft_window_set_strut_partial,
  ft_widget_set_bounds,
  ft_widget_get_bounds,
  ft_widget_get_x,
  ft_widget_get_y,
  ft_widget_get_width,
  ft_widget_get_height,
  ft_widget_destroy,
  ft_widget_is_valid,
  ft_widget_on_destroy,

  // Window GPU & Direct Mode
  ft_window_set_direct_gpu_mode,
  ft_window_on_mouse_down,
  ft_window_on_mouse_up,
  ft_window_on_mouse_move,
  ft_window_on_key,
  ft_get_keyboard_modifiers,
  ft_window_on_resize,
  ft_window_on_close,
  ft_window_on_drop_enter,
  ft_window_on_drop_over,
  ft_window_on_drop_leave,
  ft_window_on_drop_data,
  ft_window_begin_drag_uris,

  // Floria GPU Core & Batch
  ft_gpu_is_available,
  ft_batch_create,
  ft_batch_destroy,
  ft_batch_clear,
  ft_batch_get_stats,
  ft_batch_emit_rect,
  ft_batch_emit_textured_rect,
  ft_batch_emit_rounded_rect,
  ft_batch_emit_box_shadow,
  ft_batch_emit_linear_gradient,
  ft_batch_emit_path_mesh,

  // Floria GPU Tessellator & Vector Geometry
  ft_tessmesh_create,
  ft_tessmesh_destroy,
  ft_tessmesh_clear,
  ft_tessmesh_get_counts,
  ft_tessellator_create,
  ft_tessellator_destroy,
  ft_tessellator_stroke_polyline,
  ft_tessellator_stroke_bezier,
  ft_tessellator_fill_polygon,

  // Floria GPU High-Level Renderer
  ft_renderer_create,
  ft_renderer_destroy,
  ft_renderer_begin,
  ft_renderer_end,
  ft_renderer_get_batch,
  ft_renderer_get_tessellator,

  // Micro-Flexbox Layouts
  ft_flex_box_create,
  ft_hbox_create,
  ft_vbox_create,
  ft_floating_bar_create,
  ft_floating_bar_set_anchor,
  ft_floating_bar_get_anchor,
  ft_floating_bar_set_margins,
  ft_floating_bar_get_margins,
  ft_floating_bar_set_auto_anchor,
  ft_floating_bar_get_auto_anchor,
  ft_floating_bar_update_anchor,
  ft_spacer_create,
  ft_flex_box_set_direction,
  ft_flex_box_get_direction,
  ft_flex_box_set_wrap,
  ft_flex_box_get_wrap,
  ft_flex_box_set_justify_content,
  ft_flex_box_get_justify_content,
  ft_flex_box_set_align_items,
  ft_flex_box_get_align_items,
  ft_flex_box_set_gap,
  ft_flex_box_get_gap,
  ft_flex_box_update_layout,
  ft_widget_set_flex_grow,
  ft_widget_get_flex_grow,
  ft_widget_set_flex_shrink,
  ft_widget_get_flex_shrink,
  ft_widget_set_flex_basis,
  ft_widget_get_flex_basis,
  ft_widget_set_align_self,
  ft_widget_get_align_self,
  ft_widget_set_margin,
  ft_widget_set_margin_all,
  ft_window_set_layout,

  // Flexbox Splitter
  ft_flex_box_add_splitter,
  ft_flex_splitter_create,

  // 2D Grid Layout
  ft_grid_create,
  ft_grid_set_column_count,
  ft_grid_set_row_count,
  ft_grid_get_column_count,
  ft_grid_get_row_count,
  ft_grid_set_gaps,
  ft_grid_set_column_fixed,
  ft_grid_set_column_flex,
  ft_grid_set_column_auto,
  ft_grid_set_row_fixed,
  ft_grid_set_row_flex,
  ft_grid_set_row_auto,
  ft_grid_set_column_template,
  ft_grid_set_row_template,
  ft_grid_add_widget,
  ft_grid_update_layout,

  // Form Grid
  ft_form_grid_create,
  ft_form_grid_add_row,
  ft_form_grid_add_row_widgets,
  ft_form_grid_add_spanned,
  ft_form_grid_add_section,

  // Size Groups
  ft_size_group_create,
  ft_size_group_destroy,
  ft_size_group_add_widget,
  ft_size_group_remove_widget,
  ft_size_group_synchronize,

  // Widget Grid Cell
  ft_widget_set_grid_cell,
  ft_widget_get_grid_col,
  ft_widget_get_grid_row,
  ft_widget_get_grid_col_span,
  ft_widget_get_grid_row_span,

  // Message Dialogs & Alerts
  ft_message_dialog_create,
  ft_message_dialog_set_details,
  ft_message_dialog_set_verification_text,
  ft_message_dialog_set_verification_checked,
  ft_message_dialog_get_verification_checked,
  ft_message_dialog_set_custom_icon_svg,
  ft_message_dialog_add_button,
  ft_message_dialog_clear_buttons,
  ft_message_dialog_show_modal,
  ft_message_dialog_destroy,
  ft_show_message,
  ft_show_info,
  ft_show_warning,
  ft_show_error,
  ft_confirm,
  ft_confirm_with_verification,

  // Drawing Area
  ft_drawing_area_create,
  ft_drawing_area_set_cursor,
  ft_drawing_area_get_cursor,
  ft_drawing_area_set_clip_to_bounds,
  ft_drawing_area_on_paint,
  ft_drawing_area_on_mouse_down,
  ft_drawing_area_on_mouse_up,
  ft_drawing_area_on_mouse_move,
  ft_drawing_area_on_mouse_wheel,
  ft_drawing_area_on_mouse_enter,
  ft_drawing_area_on_mouse_leave,
  ft_drawing_area_on_key_down,
  ft_drawing_area_on_key_up,
  ft_drawing_area_on_resize,

  // Measurement Ruler
  ft_ruler_create,
  ft_ruler_set_origin_and_scale,
  ft_ruler_set_pointer_position,
  ft_ruler_set_unit,
  ft_ruler_get_unit,
  ft_ruler_set_show_pointer,
  ft_ruler_set_thickness,
  ft_ruler_on_create_guide,

  // Numeric Scrubber
  ft_scrubber_create,
  ft_scrubber_set_value,
  ft_scrubber_get_value,
  ft_scrubber_set_range,
  ft_scrubber_get_min,
  ft_scrubber_get_max,
  ft_scrubber_set_step,
  ft_scrubber_set_decimals,
  ft_scrubber_set_suffix,
  ft_scrubber_set_prefix,
  ft_scrubber_on_change,

  // 2D Camera Engine
  ft_camera2d_create,
  ft_camera2d_destroy,
  ft_camera2d_reset,
  ft_camera2d_world_to_screen,
  ft_camera2d_screen_to_world,
  ft_camera2d_zoom_at,
  ft_camera2d_set_zoom_at,
  ft_camera2d_pan_by,
  ft_camera2d_fit_rect,
  ft_camera2d_get_zoom,
  ft_camera2d_set_zoom,
  ft_camera2d_get_pan,
  ft_camera2d_set_pan,
  ft_camera2d_get_rotation,
  ft_camera2d_set_rotation;

begin
  SetExceptionMask([exInvalidOp, exDenormalized, exZeroDivide, exOverflow, exUnderflow, exPrecision]);
end.
