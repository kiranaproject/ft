# Floria Toolkit (`Ft`) - C API Reference

This document provides a comprehensive reference for the Floria Toolkit C ABI exported by `libft.so` and declared in [`include/ft.h`](../include/ft.h).

---

## Table of Contents
1. [Core Lifecycle](#core-lifecycle)
2. [Main Loop Pacing & Periodic Work](#main-loop-pacing--periodic-work)
3. [Window Management](#window-management)
4. [Widget Focus & Keyboard Navigation](#widget-focus--keyboard-navigation)
5. [Push Button & Toggle Button](#push-button--toggle-button)
6. [Toggle Switch](#toggle-switch)
7. [CheckBox](#checkbox)
8. [RadioButton](#radiobutton)
9. [ComboBox (Dropdown Select)](#combobox-dropdown-select)
10. [Slider](#slider)
11. [ProgressBar](#progressbar)
12. [Text / Label](#text--label)
13. [Entry (Single-Line Input)](#entry-single-line-input)
14. [TextArea (Multi-Line Text)](#textarea-multi-line-text)
15. [ScrollBar](#scrollbar)
16. [Container (Scrollable Viewport)](#container-scrollable-viewport)
17. [Window Main Menu](#window-main-menu)
18. [Pop-up & Context Menus](#pop-up--context-menus)
19. [Menu Items](#menu-items)
20. [Context Menu & Window Attachment](#context-menu--window-attachment)
21. [Table & DataGrid](#table--datagrid)
22. [Clipboard Management](#clipboard-management)
23. [Theme Management](#theme-management)
24. [CSS Styling & Animation](#css-styling--animation)
25. [Typography & Screen DPI](#typography--screen-dpi)
26. [URL Omnibox (`TFtUrlBar`)](#url-omnibox)
27. [Breadcrumb PathBar (`TFtPathBar`)](#breadcrumb-pathbar)
28. [Native Modal File Dialog (`TFtFileDialog`)](#native-modal-file-dialog)
29. [Desktop Integration, Struts & Event Filters](#desktop-integration-struts--event-filters)
30. [Hardware Acceleration & EGL](#hardware-acceleration--egl)

---

## Core Lifecycle

| Function | Description |
|---|---|
| `void ft_init(void)` | Initializes the toolkit backend, font subsystem, CSS sheet, and theme manager. |
| `void ft_main_loop(void)` | Enters the event dispatch loop. Blocks until all normal windows close or `ft_quit()` is called. |
| `void ft_quit(void)` | Terminates the main loop and cleans up toolkit resources. |

---

## Main Loop Pacing & Periodic Work

The main loop is **deadline-driven, not polling**. Each iteration runs whatever is due, then sleeps
until the next thing that needs it — or blocks indefinitely in `poll()` if nothing is scheduled.

Three independent sources can ask for the CPU, each at its own rate:

| Source | Rate | Use for |
|---|---|---|
| CSS transitions / animations | Every frame, only while active | Hover fades, progress bars, meter easing |
| `ft_set_tick_callback` | Every frame, unconditionally | GL/GPU render loops, games, continuous simulation |
| `ft_set_timer` | Your interval, independent of frame rate | Clocks, status polling, periodic refresh |

The loop sleeps until the **earlier** of the next frame boundary and the next timer deadline.

### Choosing between a tick and a timer

This distinction matters more than it looks. A tick callback forces the loop to wake every frame —
which is correct for animation and wasteful for anything slow. A clock that changes once a second
should not cost 60 wake-ups a second to discover 59 no-ops.

```c
/* WRONG for slow work: wakes 60x/second to find nothing to do */
static void on_tick(void* ud) {
    update_clock();          /* changes once per second */
}
ft_set_tick_callback(on_tick, NULL);

/* RIGHT: wakes 1x/second, and the loop blocks in between */
static void on_timer(void* ud) {
    update_clock();
}
ft_set_timer(1000, on_timer, NULL);
```

Measured on a desktop shell panel doing exactly this: driving it from a 60 Hz tick cost **0.021
cores** at idle; the same work on a 250 ms timer cost **0.010**. With a timer and no tick callback
registered, the process sits at **0.000 cores** because the loop blocks in `poll()` between fires.

| Function | Description |
|---|---|
| `void ft_set_tick_callback(FtTickCallback callback, void* user_data)` | Registers a callback invoked **once per frame** (nominally 60 Hz) for as long as the loop runs. Intended for GPU render loops and continuous animation. Pass `NULL` to remove. The loop never idles while a tick callback is installed. |
| `void ft_set_timer(int32_t interval_ms, FtTickCallback callback, void* user_data)` | Registers a callback invoked every `interval_ms` milliseconds, **independent of the frame rate**. Only one timer is supported; a second call replaces the first. `interval_ms <= 0` or a `NULL` callback disables it. |
| `void ft_register_event_filter(FtEventFilterFunc filter)` | Installs a process-wide filter that sees every X11 event before the toolkit dispatches it. Return `1` from the filter to consume the event. Signature: `int32_t (*)(void* event)`. |

`FtTickCallback` is `void (*)(void* user_data)`.

### Scheduling guarantees

These are worth knowing if you rely on timing accuracy:

- **No drift.** Timer deadlines advance from the *previous* deadline, not from "now", so a callback
  that takes 5 ms out of a 100 ms interval does not silently stretch the interval to 105 ms.
- **No catch-up bursts.** If the process stalls for longer than a whole interval, the timer
  resynchronises rather than firing repeatedly to make up the lost ticks. A burst is worse than a
  skipped tick for work that is not urgent.
- **Frame pacing is remainder-based.** The loop sleeps for what is *left* of the frame, not a whole
  frame on top of the work already done. A frame that takes 16 ms runs at 60 fps, not 31.
- **Idle means blocked.** With no tick callback and no active animation, `poll()` blocks with no
  timeout. An idle application consumes no CPU.

### Not covered by this API

There is no uncapped mode and no external frame source. Both the frame rate and `poll()` timeout
assume a fixed ~60 Hz cadence:

- **High-refresh displays (>60 Hz)** will be paced at 60 Hz. `ft_window_set_swap_interval(win, 0)`
  disables vsync, but the loop's own frame pacing still applies.
- **Embedding a browser engine** (CEF, Chromium) needs the opposite of a timer: the browser's
  compositor must be able to say "render *this* frame *now*", phase-locked with our present. A timer
  cannot express that, and getting it wrong shows up as judder even when both sides nominally run at
  60 Hz.

---

## Window Management

| Function | Description |
|---|---|
| `FtWidget ft_window_create(int32_t w, int32_t h, const char* title)` | Creates and returns a top-level native window. |
| `void ft_window_set_title(FtWidget win, const char* title)` | Sets the window title string (EWMH UTF-8 and legacy WM_NAME). |
| `void ft_window_set_borderless(FtWidget win, int32_t borderless)` | Enables (`1`) or disables (`0`) window manager decorations and titlebar. |
| `int32_t ft_window_get_borderless(FtWidget win)` | Returns `1` if the window is borderless, `0` otherwise. |
| `void ft_window_set_skip_taskbar(FtWidget win, int32_t skip)` | Toggles whether window is hidden from taskbar and pager (`_NET_WM_STATE_SKIP_TASKBAR`). |
| `int32_t ft_window_get_skip_taskbar(FtWidget win)` | Returns `1` if skipped from taskbar, `0` otherwise. |
| `void ft_window_set_window_type(FtWidget win, int32_t type)` | Sets EWMH window type (`FT_WINDOW_TYPE_NORMAL`, `DIALOG`, `POPUP_MENU`, `DROPDOWN_MENU`, `TOOLTIP`, `UTILITY`). |
| `int32_t ft_window_get_window_type(FtWidget win)` | Returns current EWMH window type. |
| `void ft_window_set_position(FtWidget win, int32_t x, int32_t y)` | Explicitly moves window to screen coordinates `(x, y)`. |
| `void ft_window_get_position(FtWidget win, int32_t* x, int32_t* y)` | Queries root screen coordinates of the window. |
| `void ft_widget_show(FtWidget widget)` | Maps and displays the widget/window on screen. |
| `void ft_widget_hide(FtWidget widget)` | Unmaps and hides the widget/window. |

---

## Widget Focus & Keyboard Navigation

| Function | Description |
|---|---|
| `void ft_widget_set_focus(FtWidget widget)` | Programmatically assigns keyboard focus to widget (draws theme focus ring). |
| `int32_t ft_widget_has_focus(FtWidget widget)` | Returns `1` if widget currently holds keyboard focus, `0` otherwise. |
| `void ft_widget_set_focusable(FtWidget widget, int32_t focusable)` | Enables or disables focus reception. Drops focus if currently focused. |
| `int32_t ft_widget_get_focusable(FtWidget widget)` | Returns `1` if widget is focusable, `0` otherwise. |

### Built-in Keyboard Controls
- **`Tab` / `Shift+Tab`**: Forward / backward focus traversal through all focusable widgets with cyclic wrapping.
- **`Space`**: Presses down on keypress, activates on key release (Button, Toggle Button) or toggles state (Switch).
- **`Return` / `Enter`**: Immediately activates button click or switch toggle.
- **`Left Arrow` / `Right Arrow`**: Direct control on focused switches (Left = OFF, Right = ON).
- **`Ctrl+A` / `Escape`**: Select all or clear selection on selectable text widgets.

---

## Push Button & Toggle Button

| Function | Description |
|---|---|
| `FtWidget ft_button_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* caption)` | Creates a standard push button. |
| `FtWidget ft_toggle_button_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* caption)` | Creates a toggleable button. |
| `void ft_button_set_toggle(FtWidget btn, int32_t can_toggle)` | Enables (`1`) or disables (`0`) toggle mode on a button. |
| `void ft_button_set_toggled(FtWidget btn, int32_t toggled)` | Sets toggle state (`0` = untoggled, `1` = toggled). |
| `int32_t ft_button_get_toggled(FtWidget btn)` | Queries whether button is currently toggled. |
| `int32_t ft_button_get_state(FtWidget btn)` | Returns interaction state (`FT_BUTTON_STATE_NORMAL`, `HOVERED`, `PRESSED`). |
| `void ft_button_on_click(FtWidget btn, FtClickCallback cb, void* user_data)` | Registers click callback (`void (*)(FtWidget, void*)`). |
| `void ft_button_on_hover(FtWidget btn, FtHoverCallback cb, void* user_data)` | Registers mouse enter/leave callback (`void (*)(FtWidget, int32_t hovered, void*)`). |
| `void ft_button_on_press(FtWidget btn, FtPressCallback cb, void* user_data)` | Registers mouse button down/up callback (`void (*)(FtWidget, int32_t pressed, void*)`). |
| `void ft_button_on_toggle(FtWidget btn, FtToggleCallback cb, void* user_data)` | Registers toggle state change callback (`void (*)(FtWidget, int32_t toggled, void*)`). |
| `void ft_button_set_corner_radius(FtWidget btn, double radius)` | Sets per-widget corner radius (`-1.0` inherits theme). |
| `void ft_button_set_shadow(FtWidget btn, int32_t enabled)` | Sets per-widget shadow (`-1` inherits theme, `0` = off, `1` = on). |
| `void ft_button_set_caption(FtWidget btn, const char* caption)` | Dynamically updates the button caption text. |
| `const char* ft_button_get_caption(FtWidget btn)` | Returns the current button caption string. |
| `void ft_button_set_icon_file(FtWidget btn, const char* filepath)` | Loads an icon from file (PNG, BMP, JPG, or scalable vector SVG). |
| `void ft_button_set_icon_svg(FtWidget btn, const char* svg_content)` | Renders an icon directly from an inline SVG XML string. |
| `void ft_button_set_icon_bitmap(FtWidget btn, FtBitmap bmp, int32_t owns_bitmap)` | Sets an icon from an existing `FtBitmap` handle. |
| `FtBitmap ft_button_get_icon_bitmap(FtWidget btn)` | Retrieves the underlying icon bitmap handle (`NULL` if none). |
| `void ft_button_clear_icon(FtWidget btn)` | Removes the active icon and frees owned resources. |
| `void ft_button_set_icon_position(FtWidget btn, int32_t position)` | Configures icon placement (`FT_BUTTON_ICON_LEFT`, `RIGHT`, `TOP`, `ONLY`). |
| `int32_t ft_button_get_icon_position(FtWidget btn)` | Returns current icon position mode. |
| `void ft_button_set_icon_size(FtWidget btn, int32_t width, int32_t height)` | Overrides icon display dimensions in pixels (`0` = auto). |
| `void ft_button_get_icon_size(FtWidget btn, int32_t* width, int32_t* height)` | Retrieves configured icon dimensions. |
| `void ft_button_set_icon_gap(FtWidget btn, int32_t gap)` | Sets gap spacing in pixels between icon and caption (default: `6`). |
| `int32_t ft_button_get_icon_gap(FtWidget btn)` | Returns gap spacing between icon and caption. |
| `void ft_button_on_paint_icon(FtWidget btn, FtButtonPaintCallback cb, void* user_data)` | Registers custom vector icon drawing callback (`(button, canvas, x, y, w, h, state, user_data)`). |
| `void ft_button_on_paint(FtWidget btn, FtButtonPaintCallback cb, void* user_data)` | Registers custom button overlay drawing callback (`(button, canvas, x, y, w, h, state, user_data)`). |

---

## Toggle Switch

| Function | Description |
|---|---|
| `FtWidget ft_switch_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* caption)` | Creates a modern toggle switch widget. |
| `void ft_switch_set_checked(FtWidget sw, int32_t checked)` | Sets checked state (`1` = ON, `0` = OFF). |
| `int32_t ft_switch_get_checked(FtWidget sw)` | Returns `1` if checked, `0` if unchecked. |
| `void ft_switch_toggle(FtWidget sw)` | Inverts the switch state. |
| `void ft_switch_on_toggle(FtWidget sw, FtSwitchCallback cb, void* user_data)` | Registers toggle callback (`void (*)(FtWidget, int32_t checked, void*)`). |
| `void ft_switch_set_corner_radius(FtWidget sw, double radius)` | Sets per-widget track corner radius. |
| `void ft_switch_set_shadow(FtWidget sw, int32_t enabled)` | Sets per-widget drop shadow. |
| `void ft_switch_set_caption(FtWidget sw, const char* caption)` | Sets adjacent label text. |
| `const char* ft_switch_get_caption(FtWidget sw)` | Gets adjacent label text. |

---

## CheckBox

| Function | Description |
|---|---|
| `FtWidget ft_checkbox_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* caption)` | Creates a checkbox widget with caption. |
| `void ft_checkbox_set_checked(FtWidget cb, int32_t checked)` | Sets checked state (`1` = checked, `0` = unchecked). |
| `int32_t ft_checkbox_get_checked(FtWidget cb)` | Returns `1` if checked, `0` if unchecked. |
| `void ft_checkbox_toggle(FtWidget cb)` | Inverts checked state. |
| `void ft_checkbox_set_caption(FtWidget cb, const char* caption)` | Updates the checkbox caption label. |
| `const char* ft_checkbox_get_caption(FtWidget cb)` | Gets current checkbox caption label. |
| `void ft_checkbox_set_corner_radius(FtWidget cb, double radius)` | Sets corner radius of check plate (`-1.0` inherits theme). |
| `double ft_checkbox_get_corner_radius(FtWidget cb)` | Gets corner radius. |
| `void ft_checkbox_on_toggle(FtWidget cb, FtCheckCallback callback, void* user_data)` | Registers toggle callback (`void (*)(FtWidget, int32_t checked, void*)`). |

---

## RadioButton

| Function | Description |
|---|---|
| `FtWidget ft_radio_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* caption)` | Creates a radio button with caption. |
| `void ft_radio_set_checked(FtWidget rb, int32_t checked)` | Selects radio button and automatically unchecks other options in the group. |
| `int32_t ft_radio_get_checked(FtWidget rb)` | Returns `1` if selected, `0` if not selected. |
| `void ft_radio_set_group(FtWidget rb, int32_t group_id)` | Assigns integer group ID for mutual exclusivity. |
| `int32_t ft_radio_get_group(FtWidget rb)` | Gets group ID. |
| `void ft_radio_set_caption(FtWidget rb, const char* caption)` | Sets caption label text. |
| `const char* ft_radio_get_caption(FtWidget rb)` | Gets caption label text. |
| `void ft_radio_on_toggle(FtWidget rb, FtRadioCallback callback, void* user_data)` | Registers toggle callback (`void (*)(FtWidget, int32_t checked, void*)`). |

---

## ComboBox (Dropdown Select)

| Function | Description |
|---|---|
| `FtWidget ft_combobox_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h)` | Creates a dropdown select combobox. |
| `int32_t ft_combobox_add_item(FtWidget cb, const char* item)` | Appends an item to the list; returns new item index. |
| `void ft_combobox_clear(FtWidget cb)` | Clears all items. |
| `int32_t ft_combobox_get_item_count(FtWidget cb)` | Returns number of items. |
| `const char* ft_combobox_get_item(FtWidget cb, int32_t index)` | Gets item string at index. |
| `void ft_combobox_set_selected(FtWidget cb, int32_t index)` | Selects item by index. |
| `int32_t ft_combobox_get_selected(FtWidget cb)` | Returns currently selected index (`-1` if none). |
| `const char* ft_combobox_get_selected_text(FtWidget cb)` | Returns currently selected text string. |
| `void ft_combobox_set_text(FtWidget cb, const char* text)` | Sets display text string. |
| `const char* ft_combobox_get_text(FtWidget cb)` | Gets current display text. |
| `void ft_combobox_set_placeholder(FtWidget cb, const char* placeholder)` | Sets placeholder when nothing is selected. |
| `const char* ft_combobox_get_placeholder(FtWidget cb)` | Gets placeholder text. |
| `void ft_combobox_set_editable(FtWidget cb, int32_t editable)` | Toggles editable text entry mode. |
| `int32_t ft_combobox_get_editable(FtWidget cb)` | Queries whether combobox is editable. |
| `void ft_combobox_set_corner_radius(FtWidget cb, double radius)` | Sets corner radius of combobox plate. |
| `double ft_combobox_get_corner_radius(FtWidget cb)` | Gets corner radius. |
| `void ft_combobox_popup(FtWidget cb)` | Programmatically pops open the dropdown list. |
| `void ft_combobox_on_change(FtWidget cb, FtComboChangeCallback callback, void* user_data)` | Registers selection change callback (`void (*)(FtWidget, int32_t index, const char* text, void*)`). |

---

## Slider

| Function | Description |
|---|---|
| `FtWidget ft_slider_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, int32_t orientation)` | Creates a slider (`FT_SLIDER_HORIZONTAL` or `FT_SLIDER_VERTICAL`). |
| `void ft_slider_set_orientation(FtWidget sl, int32_t orientation)` | Sets orientation (`0` = Horizontal, `1` = Vertical). |
| `int32_t ft_slider_get_orientation(FtWidget sl)` | Gets orientation. |
| `void ft_slider_set_range(FtWidget sl, double min, double max)` | Sets minimum and maximum value bounds. |
| `double ft_slider_get_min(FtWidget sl)` | Gets minimum bound. |
| `double ft_slider_get_max(FtWidget sl)` | Gets maximum bound. |
| `void ft_slider_set_value(FtWidget sl, double value)` | Sets current slider position value. |
| `double ft_slider_get_value(FtWidget sl)` | Gets current slider value. |
| `void ft_slider_set_step(FtWidget sl, double step)` | Sets discrete step increment (`0.0` for continuous). |
| `double ft_slider_get_step(FtWidget sl)` | Gets step increment. |
| `void ft_slider_set_thumb_size(FtWidget sl, double thumb_size)` | Sets diameter of draggable thumb handle. |
| `double ft_slider_get_thumb_size(FtWidget sl)` | Gets thumb handle diameter. |
| `void ft_slider_on_change(FtWidget sl, FtSliderChangeCallback callback, void* user_data)` | Registers value change callback (`void (*)(FtWidget, double value, void*)`). |

---

## ProgressBar

| Function | Description |
|---|---|
| `FtWidget ft_progressbar_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, int32_t orientation)` | Creates a progress bar (`FT_PROGRESS_HORIZONTAL` or `FT_PROGRESS_VERTICAL`). |
| `void ft_progressbar_set_orientation(FtWidget pb, int32_t orientation)` | Sets orientation (`0` = Horizontal, `1` = Vertical). |
| `int32_t ft_progressbar_get_orientation(FtWidget pb)` | Gets orientation. |
| `void ft_progressbar_set_range(FtWidget pb, double min, double max)` | Sets range bounds. |
| `double ft_progressbar_get_min(FtWidget pb)` | Gets minimum bound. |
| `double ft_progressbar_get_max(FtWidget pb)` | Gets maximum bound. |
| `void ft_progressbar_set_value(FtWidget pb, double value)` | Sets current progress value. |
| `double ft_progressbar_get_value(FtWidget pb)` | Gets current progress value. |
| `void ft_progressbar_set_indeterminate(FtWidget pb, int32_t indeterminate)` | Toggles indeterminate mode (`1` = animated 60 FPS sweep, `0` = determinate). |
| `int32_t ft_progressbar_get_indeterminate(FtWidget pb)` | Queries whether in indeterminate mode. |
| `void ft_progressbar_set_show_text(FtWidget pb, int32_t show_text)` | Toggles percentage text readout inside progress bar. |
| `int32_t ft_progressbar_get_show_text(FtWidget pb)` | Queries whether percentage text is shown. |
| `void ft_progressbar_set_text_format(FtWidget pb, const char* format)` | Sets custom format string (e.g. `"%.0f%%"`). |
| `const char* ft_progressbar_get_text_format(FtWidget pb)` | Gets current format string. |
| `void ft_progressbar_set_corner_radius(FtWidget pb, double radius)` | Sets corner radius of progress track plate. |
| `double ft_progressbar_get_corner_radius(FtWidget pb)` | Gets corner radius. |

---

## Text / Label

| Function | Description |
|---|---|
| `FtWidget ft_text_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* text)` | Creates a text / label widget. |
| `void ft_text_set_text(FtWidget txt, const char* text)` | Sets the text string. |
| `const char* ft_text_get_text(FtWidget txt)` | Retrieves current text string. |
| `void ft_text_set_selectable(FtWidget txt, int32_t selectable)` | Enables or disables mouse text selection (`1` = selectable, `0` = static label). |
| `int32_t ft_text_get_selectable(FtWidget txt)` | Queries whether text can be selected. |
| `const char* ft_text_get_selected_text(FtWidget txt)` | Returns currently selected substring. |
| `void ft_text_select_all(FtWidget txt)` | Selects all characters. |
| `void ft_text_clear_selection(FtWidget txt)` | Clears active selection. |
| `void ft_text_copy(FtWidget txt)` | Copies selected text to the system clipboard. |
| `void ft_text_set_alignment(FtWidget txt, int32_t align)` | Sets text alignment (`FT_TEXT_ALIGN_LEFT`, `CENTER`, `RIGHT`). |
| `int32_t ft_text_get_alignment(FtWidget txt)` | Gets current text alignment. |
| `void ft_text_set_color(FtWidget txt, double r, double g, double b)` | Sets custom text color override. |
| `void ft_text_reset_color(FtWidget txt)` | Resets text color to follow theme. |
| `void ft_text_set_word_wrap(FtWidget txt, int32_t word_wrap)` | Enables (`1`) or disables (`0`) multiline word wrapping. |
| `int32_t ft_text_get_word_wrap(FtWidget txt)` | Queries whether word wrapping is enabled. |
| `void ft_text_set_wrap(FtWidget txt, int32_t wrap)` | Alias for `ft_text_set_word_wrap`. |
| `int32_t ft_text_get_wrap(FtWidget txt)` | Alias for `ft_text_get_word_wrap`. |

---

## Entry (Single-Line Input)
*Equivalent to `GtkEntry` in GTK and `QLineEdit` in Qt.*

| Function | Description |
|---|---|
| `FtWidget ft_text_input_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* text)` | Creates a single-line text input box. |
| `void ft_text_input_set_text(FtWidget entry, const char* text)` | Sets entry text. |
| `const char* ft_text_input_get_text(FtWidget entry)` | Retrieves entry text. |
| `void ft_text_input_set_placeholder(FtWidget entry, const char* placeholder)` | Sets grayed-out placeholder hint. |
| `const char* ft_text_input_get_placeholder(FtWidget entry)` | Retrieves placeholder string. |
| `void ft_text_input_set_readonly(FtWidget entry, int32_t readonly_mode)` | Enables (`1`) or disables (`0`) read-only mode. |
| `int32_t ft_text_input_get_readonly(FtWidget entry)` | Returns `1` if read-only, `0` otherwise. |
| `void ft_text_input_on_change(FtWidget entry, FtTextChangeCallback cb, void* user_data)` | Registers text modification callback (`void (*)(FtWidget, const char*, void*)`). |
| `void ft_text_input_on_submit(FtWidget entry, FtTextSubmitCallback cb, void* user_data)` | Registers Enter/Return submit callback (`void (*)(FtWidget, const char*, void*)`). |
| `void ft_text_input_set_corner_radius(FtWidget entry, double radius)` | Sets per-widget corner radius. |

---

## TextArea (Multi-Line Text)
*Equivalent to `GtkTextView` in GTK and `QTextEdit` / `QPlainTextEdit` in Qt.*

| Function | Description |
|---|---|
| `FtWidget ft_textarea_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* text)` | Creates a multi-line text area widget. |
| `void ft_textarea_set_text(FtWidget ta, const char* text)` | Sets multi-line text string (supports `\n`). |
| `const char* ft_textarea_get_text(FtWidget ta)` | Retrieves complete multi-line text. |
| `void ft_textarea_set_placeholder(FtWidget ta, const char* placeholder)` | Sets placeholder hint shown when empty. |
| `const char* ft_textarea_get_placeholder(FtWidget ta)` | Retrieves placeholder string. |
| `void ft_textarea_set_readonly(FtWidget ta, int32_t readonly_mode)` | Enables (`1`) or disables (`0`) read-only mode. |
| `int32_t ft_textarea_get_readonly(FtWidget ta)` | Returns `1` if read-only, `0` otherwise. |
| `void ft_textarea_on_change(FtWidget ta, FtTextChangeCallback cb, void* user_data)` | Registers text modification callback. |
| `void ft_textarea_set_corner_radius(FtWidget ta, double radius)` | Sets per-widget corner radius. |
| `void ft_textarea_set_scrollbar_mode(FtWidget ta, int32_t mode)` | Sets scrollbar policy (`FT_SCROLLBAR_MODE_NONE`, `HORIZONTAL_ONLY`, `VERTICAL_ONLY`, `AUTO_BOTH`). |
| `int32_t ft_textarea_get_scrollbar_mode(FtWidget ta)` | Returns current scrollbar policy. |
| `FtWidget ft_textarea_get_vscrollbar(FtWidget ta)` | Returns the internal vertical scrollbar. |
| `FtWidget ft_textarea_get_hscrollbar(FtWidget ta)` | Returns the internal horizontal scrollbar. |

---

## ScrollBar

| Function | Description |
|---|---|
| `FtWidget ft_scrollbar_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, int32_t orientation)` | Creates a scrollbar (`0` = Horizontal, `1` = Vertical). |
| `void ft_scrollbar_set_orientation(FtWidget sb, int32_t orientation)` | Sets orientation (`0` = Horizontal, `1` = Vertical). |
| `int32_t ft_scrollbar_get_orientation(FtWidget sb)` | Returns current orientation. |
| `void ft_scrollbar_set_range(FtWidget sb, double min, double max, double page_size)` | Configures range limits and proportional thumb page size. |
| `void ft_scrollbar_set_value(FtWidget sb, double value)` | Sets current position (clamped between min and max). |
| `double ft_scrollbar_get_value(FtWidget sb)` | Retrieves current position value. |
| `double ft_scrollbar_get_min(FtWidget sb)` | Retrieves minimum range limit. |
| `double ft_scrollbar_get_max(FtWidget sb)` | Retrieves maximum range limit. |
| `double ft_scrollbar_get_page_size(FtWidget sb)` | Retrieves viewport page size. |
| `void ft_scrollbar_set_step(FtWidget sb, double step)` | Sets small step size for wheel/clicks. |
| `double ft_scrollbar_get_step(FtWidget sb)` | Retrieves small step size. |
| `void ft_scrollbar_on_scroll(FtWidget sb, FtScrollCallback cb, void* user_data)` | Registers live scroll callback (`void (*)(FtWidget, double, void*)`). |
| `void ft_scrollbar_set_corner_radius(FtWidget sb, double radius)` | Sets corner radius override for thumb. |

---

## Container (Scrollable Viewport)
*Equivalent to `GtkScrolledWindow` in GTK and `QScrollArea` in Qt.*

| Function | Description |
|---|---|
| `FtWidget ft_container_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h)` | Creates a reusable container / viewport box. |
| `void ft_container_set_scrollbar_mode(FtWidget container, int32_t mode)` | Sets scrollbar policy (`0`=None, `1`=Horiz, `2`=Vert, `3`=Auto Both). |
| `int32_t ft_container_get_scrollbar_mode(FtWidget container)` | Returns current scrollbar policy. |
| `void ft_container_set_content_size(FtWidget container, double w, double h)` | Explicitly sets virtual content dimensions. |
| `void ft_container_get_content_size(FtWidget container, double* w, double* h)` | Retrieves virtual content dimensions. |
| `void ft_container_set_scroll_pos(FtWidget container, double sx, double sy)` | Scrolls container to specific coordinates. |
| `double ft_container_get_scroll_x(FtWidget container)` | Returns horizontal scroll offset. |
| `double ft_container_get_scroll_y(FtWidget container)` | Returns vertical scroll offset. |
| `void ft_container_set_corner_radius(FtWidget container, double radius)` | Sets per-container corner radius. |
| `double ft_container_get_corner_radius(FtWidget container)` | Returns container corner radius. |
| `void ft_container_set_padding(FtWidget container, double pad_x, double pad_y)` | Sets inner padding around child widgets. |
| `void ft_container_set_draw_frame(FtWidget container, int32_t draw_frame)` | Toggles background frame rendering (`1`=on, `0`=off). |
| `int32_t ft_container_get_draw_frame(FtWidget container)` | Returns `1` if background plate is drawn. |
| `void ft_container_set_draw_focus_ring(FtWidget container, int32_t draw_ring)` | Toggles focus ring around container. |
| `int32_t ft_container_get_draw_focus_ring(FtWidget container)` | Queries whether focus ring is enabled. |
| `void ft_container_set_auto_content_size(FtWidget container, int32_t auto_sz)` | Automatically expands content area to fit all children. |
| `int32_t ft_container_get_auto_content_size(FtWidget container)` | Queries auto content sizing state. |
| `FtWidget ft_container_get_vscrollbar(FtWidget container)` | Returns vertical scrollbar widget. |
| `FtWidget ft_container_get_hscrollbar(FtWidget container)` | Returns horizontal scrollbar widget. |
| `void ft_container_on_scroll(FtWidget container, FtScrollCallback cb, void* user_data)` | Registers scroll callback. |
| `void ft_container_get_client_rect(FtWidget container, double* x, double* y, double* w, double* h)` | Computes inner client viewport area excluding scrollbars. |
| `void ft_container_update_scrollbars(FtWidget container)` | Recalculates scrollbar ranges, visibility, and layout. |

---

## Window Main Menu

| Function | Description |
|---|---|
| `FtWidget ft_main_menu_create(FtWidget window)` | Creates a main menu bar attached to the window. |
| `FtWidget ft_main_menu_add_menu(FtWidget main_menu, const char* caption)` | Adds a top-level menu column (e.g. `"File"`) and returns its popup menu. |
| `FtMenuItem ft_main_menu_add_item(FtWidget main_menu, const char* caption, FtWidget popup)` | Attaches an existing popup menu as a top-level item. |
| `int32_t ft_main_menu_item_count(FtWidget main_menu)` | Returns number of top-level menus. |
| `FtMenuItem ft_main_menu_get_item(FtWidget main_menu, int32_t index)` | Retrieves top-level menu item at index. |
| `void ft_main_menu_close(FtWidget main_menu)` | Closes any open dropdown menu. |

---

## Pop-up & Context Menus

| Function | Description |
|---|---|
| `FtWidget ft_context_menu_create(FtWidget parent)` | Creates a standalone popup menu. |
| `FtMenuItem ft_context_menu_add_item(FtWidget popup, const char* caption, FtMenuCallback cb, void* user_data)` | Appends an interactive menu item with callback. |
| `FtMenuItem ft_context_menu_add_check_item(FtWidget popup, const char* caption, int32_t checked, FtMenuCallback cb, void* user_data)` | Appends a toggleable checkmark item. |
| `FtMenuItem ft_context_menu_add_separator(FtWidget popup)` | Appends a horizontal separator line. |
| `FtMenuItem ft_context_menu_add_submenu(FtWidget popup, const char* caption, FtWidget submenu)` | Appends a cascading child submenu (`▶`). |
| `int32_t ft_context_menu_item_count(FtWidget popup)` | Returns item count in menu. |
| `FtMenuItem ft_context_menu_get_item(FtWidget popup, int32_t index)` | Retrieves menu item at index. |
| `void ft_context_menu_show(FtWidget popup, int32_t x, int32_t y)` | Opens popup menu at window coordinates `(x, y)`. |
| `void ft_context_menu_close(FtWidget popup)` | Closes popup menu and all active submenus. |
| `void ft_context_menu_clear(FtWidget popup)` | Removes all items from the popup menu. |
| `void ft_context_menu_set_corner_radius(FtWidget popup, double radius)` | Sets corner radius override for menu plate. |

---

## Menu Items

| Function | Description |
|---|---|
| `void ft_menu_item_set_caption(FtMenuItem item, const char* caption)` | Sets item text (use `"-"` for separator). |
| `const char* ft_menu_item_get_caption(FtMenuItem item)` | Gets item text. |
| `void ft_menu_item_set_shortcut(FtMenuItem item, const char* shortcut)` | Sets right-aligned shortcut hint (e.g. `"Ctrl+S"`). |
| `const char* ft_menu_item_get_shortcut(FtMenuItem item)` | Gets shortcut hint. |
| `void ft_menu_item_set_enabled(FtMenuItem item, int32_t enabled)` | Enables (`1`) or disables (`0`) menu item. |
| `int32_t ft_menu_item_get_enabled(FtMenuItem item)` | Returns `1` if enabled, `0` if disabled. |
| `void ft_menu_item_set_checked(FtMenuItem item, int32_t checked)` | Sets checked state (`1` = checked, `0` = unchecked). |
| `int32_t ft_menu_item_get_checked(FtMenuItem item)` | Returns checked state. |
| `void ft_menu_item_set_checkable(FtMenuItem item, int32_t checkable)` | Enables or disables checkable mode. |
| `int32_t ft_menu_item_get_checkable(FtMenuItem item)` | Returns `1` if item can toggle check state. |
| `void ft_menu_item_set_submenu(FtMenuItem item, FtWidget submenu)` | Attaches a cascading child `TFtContextMenu`. |
| `FtWidget ft_menu_item_get_submenu(FtMenuItem item)` | Returns attached child submenu or `NULL`. |
| `void ft_menu_item_on_click(FtMenuItem item, FtMenuCallback cb, void* user_data)` | Registers item click handler. |
| `void ft_menu_item_set_tag(FtMenuItem item, int64_t tag)` | Attaches user integer/pointer tag. |
| `int64_t ft_menu_item_get_tag(FtMenuItem item)` | Retrieves user tag. |

---

## Context Menu & Window Attachment

| Function | Description |
|---|---|
| `void ft_widget_set_context_menu(FtWidget widget, FtWidget popup_menu)` | Attaches right-click context menu to any widget. |
| `FtWidget ft_widget_get_context_menu(FtWidget widget)` | Returns attached context menu of widget. |
| `void ft_window_set_context_menu(FtWidget window, FtWidget popup_menu)` | Attaches default right-click context menu to window. |
| `FtWidget ft_window_get_context_menu(FtWidget window)` | Returns attached context menu of window. |
| `void ft_window_set_main_menu(FtWidget window, FtWidget main_menu)` | Sets active top-level main menu on window. |
| `FtWidget ft_window_get_main_menu(FtWidget window)` | Returns main menu of window. |

---

## Table & DataGrid

| Function | Description |
|---|---|
| `FtTable ft_table_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h)` | Creates a table / datagrid widget. |
| `int32_t ft_table_add_column(FtTable table, const char* title, double width, int32_t alignment)` | Appends a column and returns column index. |
| `int32_t ft_table_get_column_count(FtTable table)` | Returns number of columns. |
| `void ft_table_set_column_title(FtTable table, int32_t col_idx, const char* title)` | Sets column header title. |
| `const char* ft_table_get_column_title(FtTable table, int32_t col_idx)` | Retrieves column header title. |
| `void ft_table_set_column_width(FtTable table, int32_t col_idx, double width)` | Sets column width in pixels. |
| `double ft_table_get_column_width(FtTable table, int32_t col_idx)` | Retrieves column width. |
| `void ft_table_set_column_align(FtTable table, int32_t col_idx, int32_t alignment)` | Sets column text alignment. |
| `int32_t ft_table_get_column_align(FtTable table, int32_t col_idx)` | Retrieves column text alignment. |
| `void ft_table_set_column_icon(FtTable table, int32_t col_idx, FtBitmap icon)` | Sets column header icon. |
| `FtBitmap ft_table_get_column_icon(FtTable table, int32_t col_idx)` | Retrieves column header icon. |
| `int32_t ft_table_add_row(FtTable table)` | Appends an empty row and returns row index. |
| `void ft_table_delete_row(FtTable table, int32_t row_idx)` | Deletes row at index. |
| `void ft_table_clear_rows(FtTable table)` | Deletes all rows while retaining columns. |
| `void ft_table_clear_all(FtTable table)` | Clears all rows and columns. |
| `int32_t ft_table_get_row_count(FtTable table)` | Returns current row count. |
| `void ft_table_set_cell(FtTable table, int32_t row, int32_t col, const char* value)` | Sets cell text content. |
| `const char* ft_table_get_cell(FtTable table, int32_t row, int32_t col)` | Retrieves cell text content. |
| `void ft_table_set_cell_icon(FtTable table, int32_t row, int32_t col, FtBitmap icon)` | Sets cell icon image. |
| `FtBitmap ft_table_get_cell_icon(FtTable table, int32_t row, int32_t col)` | Retrieves cell icon image. |
| `void ft_table_set_selected_row(FtTable table, int32_t row)` | Selects row at index (`-1` to deselect). |
| `int32_t ft_table_get_selected_row(FtTable table)` | Returns index of selected row or `-1`. |
| `void ft_table_set_multi_select(FtTable table, int32_t enabled)` | Enables (`1`) or disables (`0`) multi-row selection. |
| `int32_t ft_table_get_multi_select(FtTable table)` | Returns `1` if multi-row selection is enabled, `0` otherwise. |
| `int32_t ft_table_is_row_selected(FtTable table, int32_t row_idx)` | Returns `1` if row is selected, `0` otherwise. |
| `void ft_table_set_row_selected(FtTable table, int32_t row_idx, int32_t selected)` | Sets selection state of individual row. |
| `void ft_table_select_all(FtTable table)` | Selects all rows (when `multi_select` enabled). |
| `void ft_table_clear_selection(FtTable table)` | Deselects all rows. |
| `int32_t ft_table_get_selected_row_count(FtTable table)` | Returns total count of currently selected rows. |
| `int32_t ft_table_get_selected_rows(FtTable table, int32_t* out_indices, int32_t max_count)` | Populates buffer with indices of selected rows and returns count. |
| `void ft_table_set_header_height(FtTable table, double height)` | Sets header row height. |
| `double ft_table_get_header_height(FtTable table)` | Retrieves header row height. |
| `void ft_table_set_row_height(FtTable table, double height)` | Sets table row height. |
| `double ft_table_get_row_height(FtTable table)` | Retrieves table row height. |
| `void ft_table_set_show_gridlines(FtTable table, int32_t show)` | Toggles gridline separators. |
| `int32_t ft_table_get_show_gridlines(FtTable table)` | Queries gridline visibility. |
| `void ft_table_set_zebra_striping(FtTable table, int32_t enabled)` | Toggles alternating row zebra striping. |
| `int32_t ft_table_get_zebra_striping(FtTable table)` | Queries zebra striping state. |
| `void ft_table_on_select_row(FtTable table, FtTableRowSelectCallback callback, void* user_data)` | Registers row selection callback. |
| `void ft_table_on_draw_header(FtTable table, FtTableDrawHeaderCallback callback, void* user_data)` | Registers custom owner-draw header callback. |
| `void ft_table_on_draw_cell(FtTable table, FtTableDrawCellCallback callback, void* user_data)` | Registers custom owner-draw cell callback. |

---

## Clipboard Management

| Function | Description |
|---|---|
| `void ft_clipboard_set_text(const char* text)` | Stores UTF-8 text in the system clipboard and X11 selection. |
| `const char* ft_clipboard_get_text(void)` | Retrieves text from system clipboard. |

---

## Theme Management

| Function | Description |
|---|---|
| `int32_t ft_theme_set(const char* name)` | Switches active theme (`"default"`, `"nord"`, `"dracula"`, `"gruvbox"`, `"gtk2"`, `"classic"`). |
| `const char* ft_theme_get(void)` | Returns the name of the currently active theme. |
| `const char* ft_theme_get_available(void)` | Returns comma-separated list of available themes. |
| `void ft_theme_set_dark_mode(int32_t enabled)` | Sets dark mode state (`1` = dark, `0` = light). |
| `int32_t ft_theme_get_dark_mode(void)` | Returns `1` if dark mode is active, `0` otherwise. |
| `int32_t ft_theme_has_dark_mode(const char* theme_name)` | Queries if a theme supports dark mode. |
| `void ft_theme_set_corner_radius(double radius)` | Sets global theme corner radius (`-1.0` for theme default). |
| `double ft_theme_get_corner_radius(void)` | Returns current global corner radius. |
| `void ft_theme_set_shadow(int32_t enabled)` | Enables (`1`) or disables (`0`) drop shadows globally. |
| `int32_t ft_theme_get_shadow(void)` | Returns `1` if shadows are enabled, `0` otherwise. |
| `int32_t ft_theme_load_file(const char* filepath)` | Loads a `.css` stylesheet theme directly from disk. |
| `int32_t ft_theme_load_dir(const char* dirpath)` | Scans and registers all `.css` theme files in a directory. |

---

## CSS Styling & Animation

| Function | Description |
|---|---|
| `void ft_widget_set_style_class(FtWidget widget, const char* style_class)` | Assigns CSS class name(s) (space-separated, e.g. `"danger rounded"`). |
| `const char* ft_widget_get_style_class(FtWidget widget)` | Returns assigned CSS class names. |
| `void ft_widget_set_style_id(FtWidget widget, const char* style_id)` | Assigns CSS ID selector (e.g. `"submit-btn"`). |
| `const char* ft_widget_get_style_id(FtWidget widget)` | Returns assigned CSS ID selector. |
| `void ft_widget_set_style(FtWidget widget, const char* inline_css)` | Sets inline CSS declaration string (e.g. `"background-color: #10b981; color: #fff;"`). |
| `const char* ft_widget_get_style(FtWidget widget)` | Retrieves current inline CSS string. |
| `int32_t ft_style_load_css_file(const char* filepath)` | Loads and parses an external CSS file into the global stylesheet. |
| `int32_t ft_style_load_css_string(const char* css_string)` | Parses and appends raw CSS rules into the global stylesheet. |
| `int32_t ft_animation_is_running(void)` | Returns `1` if active transitions/animations are animating, `0` if idle. |

---

## Typography & Screen DPI

| Function | Description |
|---|---|
| `const char* ft_system_font_get(void)` | Returns active system font description. |
| `void ft_system_font_set(const char* font_desc)` | Sets font family, size, and weight (e.g. `"Ubuntu-12.0:bold"`). |
| `void ft_widget_set_font(FtWidget widget, const char* font_desc)` | Sets per-widget font description override. |
| `double ft_screen_dpi_get(void)` | Returns detected or configured screen DPI. |
| `void ft_screen_dpi_set(double dpi)` | Overrides screen DPI for resolution scaling. |
| `double ft_font_gamma_get(void)` | Returns subpixel font antialiasing gamma value. |
| `void ft_font_gamma_set(double gamma)` | Sets subpixel font gamma value. |

---

## URL Omnibox (`TFtUrlBar`)

| Function | Description |
|---|---|
| `FtWidget ft_url_bar_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* initial_url)` | Creates a Google Chrome-style URL entry with pill borders and icons. |
| `void ft_url_bar_set_url(FtWidget url_entry, const char* url)` | Sets displayed URL text. |
| `const char* ft_url_bar_get_url(FtWidget url_entry)` | Retrieves current URL string. |
| `void ft_url_bar_set_security_state(FtWidget url_entry, int32_t security_state)` | Sets security state (`FT_URL_SECURITY_SECURE`, `INSECURE`, `INTERNAL`, `FILE`). |
| `int32_t ft_url_bar_get_security_state(FtWidget url_entry)` | Returns active security state. |
| `void ft_url_bar_set_bookmarked(FtWidget url_entry, int32_t bookmarked)` | Updates bookmark star state (`1` = bookmarked, `0` = not bookmarked). |
| `int32_t ft_url_bar_get_bookmarked(FtWidget url_entry)` | Returns `1` if currently bookmarked. |
| `void ft_url_bar_set_show_security_chip(FtWidget url_entry, int32_t show_chip)` | Toggles leading security icon chip visibility. |
| `int32_t ft_url_bar_get_show_security_chip(FtWidget url_entry)` | Returns `1` if security chip is visible. |
| `void ft_url_bar_set_show_bookmark_button(FtWidget url_entry, int32_t show_button)` | Toggles trailing bookmark star button visibility. |
| `int32_t ft_url_bar_get_show_bookmark_button(FtWidget url_entry)` | Returns `1` if bookmark button is visible. |
| `void ft_url_bar_set_auto_prefix_https(FtWidget url_entry, int32_t auto_prefix)` | When enabled (`1`), automatically prepends `https://` if protocol omitted. |
| `int32_t ft_url_bar_get_auto_prefix_https(FtWidget url_entry)` | Returns `1` if auto-prefixing is enabled. |
| `void ft_url_bar_set_corner_radius(FtWidget url_entry, double radius)` | Customizes outer pill corner radius. |
| `double ft_url_bar_get_corner_radius(FtWidget url_entry)` | Returns configured corner radius. |
| `void ft_url_bar_on_submit(FtWidget url_entry, FtUrlBarSubmitCallback callback, void* user_data)` | Registers callback invoked when user presses Enter to navigate. |
| `void ft_url_bar_on_security_click(FtWidget url_entry, FtUrlBarSecurityClickCallback callback, void* user_data)` | Registers callback when clicking the security chip/lock icon. |
| `void ft_url_bar_on_bookmark_click(FtWidget url_entry, FtUrlBarBookmarkClickCallback callback, void* user_data)` | Registers callback when clicking the bookmark button. |
| `FtWidget ft_url_bar_get_input(FtWidget url_entry)` | Returns underlying text entry handle. |

---

## Breadcrumb PathBar (`TFtPathBar`)

| Function | Description |
|---|---|
| `FtWidget ft_path_bar_create(FtWidget parent, int32_t x, int32_t y, int32_t w, int32_t h, const char* initial_path)` | Creates a Nautilus-style breadcrumb path navigation bar. |
| `void ft_path_bar_set_path(FtWidget pathbar, const char* path)` | Sets current filesystem path (e.g. `"/home/user/Documents"`). |
| `const char* ft_path_bar_get_path(FtWidget pathbar)` | Retrieves current path string. |
| `void ft_path_bar_set_mode(FtWidget pathbar, int32_t mode)` | Switches mode (`FT_PATHBAR_MODE_BREADCRUMB` or `FT_PATHBAR_MODE_EDIT`). |
| `int32_t ft_path_bar_get_mode(FtWidget pathbar)` | Returns active pathbar mode. |
| `void ft_path_bar_on_navigate(FtWidget pathbar, FtPathBarNavigateCallback callback, void* user_data)` | Registers callback when user navigates to a new directory path. |
| `void ft_path_bar_on_mode_change(FtWidget pathbar, FtPathBarModeChangeCallback callback, void* user_data)` | Registers callback when switching between breadcrumbs and edit mode. |
| `FtWidget ft_path_bar_get_input(FtWidget pathbar)` | Returns underlying text entry handle used in edit mode. |
| `void ft_path_bar_set_show_edit_button(FtWidget pathbar, int32_t show_button)` | Toggles edit pencil/checkmark button visibility. |
| `int32_t ft_path_bar_get_show_edit_button(FtWidget pathbar)` | Returns `1` if edit button is visible. |
| `void ft_path_bar_set_root_display_name(FtWidget pathbar, const char* display_name)` | Sets custom label for filesystem root pill (default: `"/"`). |
| `const char* ft_path_bar_get_root_display_name(FtWidget pathbar)` | Retrieves root display name. |
| `void ft_path_bar_set_corner_radius(FtWidget pathbar, double radius)` | Sets corner radius of pathbar frame. |
| `double ft_path_bar_get_corner_radius(FtWidget pathbar)` | Returns configured corner radius. |

---

## Native Modal File Dialog (`TFtFileDialog`)

| Function | Description |
|---|---|
| `FtFileDialog ft_file_dialog_create(int32_t dialog_type)` | Creates file dialog (`FT_FILE_DIALOG_OPEN`, `SAVE`, or `SELECT_FOLDER`). |
| `void ft_file_dialog_set_directory(FtFileDialog dlg, const char* dir)` | Sets initial browsing directory. |
| `const char* ft_file_dialog_get_directory(FtFileDialog dlg)` | Returns current browsing directory. |
| `void ft_file_dialog_set_default_name(FtFileDialog dlg, const char* name)` | Sets default suggested filename in save mode. |
| `void ft_file_dialog_set_filter(FtFileDialog dlg, const char* filter)` | Sets pipe-separated extension filters (e.g. `"C Source (*.c)|*.c|All Files (*.*)|*.*"`). |
| `void ft_file_dialog_set_show_hidden(FtFileDialog dlg, int32_t show_hidden)` | Toggles display of hidden files and directories. |
| `int32_t ft_file_dialog_show_modal(FtFileDialog dlg)` | Executes modal dialog loop. Returns `1` if confirmed, `0` if cancelled. |
| `const char* ft_file_dialog_get_selected_path(FtFileDialog dlg)` | Returns full path of selected file or directory. |
| `void ft_file_dialog_destroy(FtFileDialog dlg)` | Destroys dialog instance and frees allocated resources. |
| `const char* ft_dialog_open_file(const char* title, const char* default_dir, const char* filter)` | Convenience one-shot modal open file dialog. |
| `const char* ft_dialog_save_file(const char* title, const char* default_dir, const char* default_name, const char* filter)` | Convenience one-shot modal save file dialog. |
| `const char* ft_dialog_select_folder(const char* title, const char* default_dir)` | Convenience one-shot modal folder selection dialog. |

---

## Desktop Integration, Struts & Event Filters

| Function | Description |
|---|---|
| `void ft_window_set_window_type(FtWidget window, int32_t window_type)` | Sets EWMH window type (`FT_WINDOW_TYPE_NORMAL`, `DOCK`, `DIALOG`, `TOOLBAR`, `POPUP_MENU`). |
| `void ft_window_set_strut_partial(FtWidget window, ...)` | Configures `_NET_WM_STRUT_PARTIAL` desktop edge reservation for docks and panels. |
| `void ft_window_grab_input(FtWidget window)` | Grabs X11 pointer input for popup menus, modal dialogs, and interactive drags. |
| `void ft_window_ungrab_input(FtWidget window)` | Releases active pointer grab. |
| `void* ft_window_get_native_handle(FtWidget window)` | Returns native X11 `Window` handle (XID). |
| `int32_t ft_window_show_modal(FtWidget window)` | Displays window modally, disabling parent input and blocking until dismissed. |
| `void ft_window_button_draw(void* canvas, double bx, double by, double bw, double bh, int32_t kind, int32_t style, int32_t state, int32_t dark_mode, double glyph_arm, double hover_progress)` | Renders standalone window titlebar caption button directly onto canvas. |

> **Note:** for frame ticks, periodic work, and process-wide X11 event filtering, see
> [Main Loop Pacing & Periodic Work](#main-loop-pacing--periodic-work). Those are process-scoped
> (`ft_set_tick_callback`, `ft_set_timer`, `ft_register_event_filter`), not per-window.

---

## Hardware Acceleration & EGL

| Function | Description |
|---|---|
| `int32_t ft_window_is_hardware_accelerated(FtWidget window)` | Returns `1` if window is running on EGL/OpenGL ES 2.0 hardware pipeline. |
| `void ft_window_set_swap_interval(FtWidget window, int32_t interval)` | Sets presentation swap interval (`0` = uncapped VSync off, `1` = standard 60 FPS VSync). |
| `int32_t ft_gpu_is_available(void)` | Probes if EGL and OpenGL ES 2.0 drivers are supported on current host. |
| `int32_t ft_egl_is_available(void)` | Returns `1` if an EGL display can be initialized on the current session. |
| `void ft_backend_enable_egl(int32_t enable)` | Forces the EGL backend on or off (overrides the `FT_RENDERER` environment variable). |
| `int32_t ft_backend_is_egl_enabled(void)` | Returns `1` if the EGL backend is currently active. |
| `FtWidget ft_egl_window_create(int32_t w, int32_t h, const char* title)` | Creates a window bound to a dedicated EGL surface for direct GPU rendering. |

> **Note:** `EGLDisplay`, `EGLSurface` and `EGLContext` handles are not exposed across the C ABI.
> Use the `ft_window_on_gl_draw` callback to draw, and `ft_window_make_current` /
> `ft_window_release_current` to control the GL context.
