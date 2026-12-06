# Floria Toolkit (`Ft`) — C ABI Shared Library

Standalone C ABI shared library (`libft.so`, `include/ft.h`) providing language-interoperability bindings (C, C++, Python, Rust, Zig, Go) over the native Object Pascal widget toolkit in [florialib](https://github.com/kiranaproject/florialib) (`floria-toolkit` module).

- **Object Pascal applications** link statically against `florialib`'s `floria-toolkit` module (and optional `floria-ftml`) rather than `libft.so` or the retired `ftpas` bindings.
- **C and FFI applications** link against `libft.so` via [`include/ft.h`](include/ft.h) or load it dynamically at runtime (e.g., Python `ctypes`).

> **Why "Floria"?**  
> The name **Floria** pays tribute to Free Pascal creator **Florian Klämpfl**.  
> The short moniker is **`Ft`**, pronounced **"Feat"**.

---

## Capabilities

- **GPU & First-Party CPU Vector Rendering**:
  - Dual rendering architecture powered by `florialib`: **EGL / OpenGL ES 2.0** hardware pipeline (`TFtCanvasGL` / `TFtHardwareCanvas`, dynamic vertex batching, AOT shaders, SDF pills and drop shadows) alongside first-party Object Pascal CPU rasterization (`Floria.Canvas.CPU`, `Floria.Raster.*`).
  - Deterministic software fallback rendering for virtual machines, headless CI, and systems without 3D drivers.
  - Subpixel antialiasing for vector curves, FreeType glyphs, and surfaces.
  - Two-pass Gaussian/box blurs and drop shadows with configurable offsets, blur, and opacity.
  - Subpixel gamma-corrected font rendering and display DPI scaling.
  - Pure Pascal bitmap decoding and scalable vector SVG rendering (`TFtImage`).
- **CSS Theming Engine**:
  - Standards-based `.css` stylesheets powered by `Floria.CSS` from `florialib`.
  - `:root` CSS custom properties (`var(--token)`) with cascading and baseline defaults fallback.
  - Bundled themes (embedded in `ft_themes.res` inside `florialib/floria-toolkit` and mirrored in [`themes/`](themes/)): **Amamizu (雨水)**, **Default**, **Nord**, **Dracula**, **Gruvbox**, **GTK2**, and **Classic**.
  - Runtime **Light & Dark mode** toggling and multi-window broadcasting.
  - Element selectors, class selectors (`.dark`), ID selectors (`#id`), and pseudo-classes (`:hover`, `:active`, `:focus`, `:checked`, `:disabled`).
- **CSS Transitions & Animation**:
  - Frame-paced 60 FPS state transitions with cubic-bezier easing (`ease`, `ease-in`, `ease-out`, `ease-in-out`, `linear`).
- **Desktop Widgets**:
  - **Window (`TFtWindow`)**: Top-level window abstraction with double-buffered rendering, modal event loops (`ft_window_show_modal`), dirty rectangle tracking, and native X11/XCB (`TFtX11Window`) + optional EGL (`TFtEGLWindow`) presentation.
  - **Window Button (`TFtWindowButton`)**: Titlebar and tab caption buttons (Close, Minimize, Maximize/Restore, Custom) with OS styles (Mac, GTK, Windows), radial hover transitions, standalone rendering export (`ft_window_button_draw`), and dark mode adaptation.
  - **Button & Toggle Button**: Push and latching buttons with SVG/bitmap icons and release-within-bounds primary action semantics.
  - **Switch (`TFtSwitch`)**: Toggle switch with circular thumb slider, pill geometry (`border-radius: 9999px`), and accent highlights.
  - **URL Omnibox (`TFtUrlBar`)**: Address bar with SSL padlock / security badge, bookmark action button, HTTPS auto-prefixing, and selection controls.
  - **Breadcrumb PathBar (`TFtPathBar`)**: Dual-mode file system navigation bar with clickable path pills, dropdown menu, and text input editing toggle.
  - **File Dialog (`TFtFileDialog`)**: Modal file chooser and folder picker with quick-access bookmarks, directory tree browsing, filename filtering, and double-click activation (`ft_dialog_open_file`, `ft_dialog_save_file`, `ft_dialog_select_folder`).
  - **CheckBox, RadioButton, ComboBox, SegmentedControl, Slider, ProgressBar**: Desktop form and progress controls with keyboard traversal and mouse tracking.
  - **Text / Label (`TFtText` / `TFtLabel`), TextInput, TextArea**: Selectable labels, single-line text input, and scrollable multi-line text area.
  - **Notebook & Tabs (`TFtNotebook`, `TFtTabs`), Splitter (`TFtSplitter`), TreeView (`TFtTreeView`), Table (`TFtTable`, `TFtGrid`), IconView (`TFtIconView`), ScrollBar, Container**: Dense desktop layouts, hierarchical views, virtualized tables, and clipped scrolled viewports.
- **Native X11 & WM Integration**:
  - X11/XCB event dispatch, EWMH window management (`_NET_WM_WINDOW_TYPE_DOCK`), and desktop struts (`_NET_WM_STRUT_PARTIAL`).
  - Pointer grab APIs (`ft_window_grab_input`, `ft_window_ungrab_input`), process-wide event filters (`ft_register_event_filter`), frame ticks (`ft_set_tick_callback`), timers (`ft_set_timer`), XDnD drag-and-drop, and native handle access (`ft_window_get_native_handle`, `ft_window_get_egl_display`).
- **Internationalization, BiDi & Script Shaping**:
  - UTF-8 Unicode text rendering (Latin, Cyrillic, Greek, CJK, Thai, Indic/Devanagari, Arabic, Hebrew), UAX #9 BiDi visual reordering, and dynamic HarfBuzz shaping.
- **Append-Only C ABI**:
  - Shared library (`libft.so`) exposing opaque handles (`FtWidget`, `FtMenuItem`) and fixed C types via `include/ft.h`.

---

## Documentation

Documentation is available in the [`docs/`](docs/) directory:

- **[C API Reference](docs/api-reference.md)**: Function listings, signatures, and descriptions for exported C ABI functions.
- **[Theming & CSS Guide](docs/theming.md)**: Writing CSS stylesheets, selectors, properties, transitions, and dark mode.
- **[Widgets Architecture](docs/widgets.md)**: Widget hierarchy, coordinate systems, container clipping, and behavior invariants.
- **[Architecture & Internals](docs/architecture.md)**: Overview of the `florialib` graphics/widget stack, X11/EGL backends, animation scheduler, and C FFI boundary.
- **[Design Rationale & Invariants](docs/design-rationale.md)**: Desktop-first scope, X11/XCB priority, ABI stability policy, and compositor integration invariants.

---

## Visual Showcase

### Creative Viewport, Rulers & Interactive Canvas
![Creative Viewport and Rulers Showcase](docs/screenshots/floria_creative_canvas.gif)
*Infinite 2D vector workspace with native subpixel horizontal & vertical rulers (`TFtRuler`), camera zoom & pan navigation, dynamic number scrubbers (`TFtScrubber`) with live mouse scrubbing and cursor cues, interactive vector shapes, and instant CSS dark mode switching.*

### Hardware-Accelerated GPU Vector Core & Stress Test
![GPU Vector Core Stress Test Showcase](docs/screenshots/floria_gpu_vector_stress_test.gif)
*Direct EGL hardware rendering pipeline (`TFtHardwareCanvas`, GLES2 batching) managing 10,000+ interactive particles at 200+ FPS, real-time GPU tessellator for cubic Bezier ribbons, analytic antialiased polygon stars, and interactive vortex attractors.*

### Advanced Desktop Widgets
![Advanced Desktop Widgets Showcase](docs/screenshots/floria_desktop_widgets.gif)
*Multi-tab Notebook with close buttons and glowing halos, dual-pane Splitters with live dragging, hierarchical TreeView with expander arrows, and multi-column Data Table with selection and zebra striping.*

### Form Controls & Meters
![Form Controls & Meters Showcase](docs/screenshots/floria_form_controls.gif)
*Interactive CheckBoxes, RadioButtons, ComboBox dropdowns, live Slider dragging, and smooth 60 FPS indeterminate progress bar.*

### Window Main Menu & Pop-up Context Menus
![Window Main Menu & Pop-up Menu Showcase](docs/screenshots/floria_menus.gif)
*Window Main Menu bar with hover sweep tracking, cascading submenus with subtle vector chevrons, checkmarks, dynamic theming, and floating context menus.*

### Reusable Containers & Scrolled Viewports
![Reusable Container Showcase](docs/screenshots/floria_containers.gif)
*`TFtContainer` hosting child widgets with relative layout, dynamic render area conformance, auto scrollbars, and viewport scissor clipping.*

### Themes & Dynamic CSS Transitions
![Themes & CSS Transitions Showcase](docs/screenshots/floria_themes.gif)
*Pure CSS theming engine with runtime hot-swapping between Default, Dark Mode, Dracula, Nord, Gruvbox, GTK2, and Classic themes.*

### 60 FPS CSS Transitions & Animations
![CSS Transitions and Animations Showcase](docs/screenshots/floria_css_animation.gif)
*Smooth 60 FPS CSS transition engine showcasing color morphing, border radius morphing (rectangle to pill), pulsating border outlines, cubic-bezier timing functions, and dynamic inline style transitions with zero CPU usage when idle.*

### Multilingual Typography, BiDi & Script Shaping
![Multilingual Typography, BiDi and Script Shaping Showcase](docs/screenshots/floria_multilingual.png)
*Full UTF-8 internationalization featuring CJK (Japanese, Simplified & Traditional Chinese, Korean), Thai, Indic (Hindi), and Right-to-Left (RTL) Bidirectional text layout with contextual Arabic cursive shaping and Hebrew bracket mirroring.*

---

## Quickstart

### C Example

```c
#include "ft.h"
#include <stdio.h>

static void on_btn_click(FtWidget widget, void* user_data) {
    printf("Button clicked! Data: %s\n", (const char*)user_data);
}

static void on_dark_toggle(FtWidget widget, int32_t checked, void* user_data) {
    ft_theme_set_dark_mode(checked);
}

int main(void) {
    ft_init();

    FtWidget win = ft_window_create(500, 320, "Floria Toolkit Quickstart");

    FtWidget btn = ft_button_create(win, 30, 40, 200, 44, "Click Me");
    ft_button_on_click(btn, on_btn_click, (void*)"SampleData");

    FtWidget sw = ft_switch_create(win, 30, 110, 200, 26, "Dark Mode");
    ft_switch_set_checked(sw, ft_theme_get_dark_mode());
    ft_switch_on_toggle(sw, on_dark_toggle, NULL);

    ft_widget_show(win);
    ft_main_loop();
    ft_quit();
    return 0;
}
```

### Python Example (`ctypes`)

```python
import ctypes

ft = ctypes.CDLL("./target/libft.so")
ft.ft_init()

win = ft.ft_window_create(400, 250, b"Python Floria App")
btn = ft.ft_button_create(win, 50, 50, 180, 40, b"Click Me")

# Hot-swap to Dracula theme with Dark Mode
ft.ft_theme_set(b"dracula")
ft.ft_theme_set_dark_mode(1)

ft.ft_widget_show(win)
ft.ft_main_loop()
ft.ft_quit()
```

---

## Building & Compiling

#### Prerequisites
- **Free Pascal Compiler** (`fpc` 3.2.0+) and **PasBuild**
- **GCC** or **Clang** (for C examples)
- **Python 3** (for Python examples)
- **X11 / XCB Development Libraries** (`libX11`, `libxcb`)
- **EGL & OpenGL ES 2.0** (`libEGL`, `libGLESv2` for hardware acceleration)
- **`florialib:0.0.1-SNAPSHOT`** installed in `~/.pasbuild/repository/` (via `florialib/build.sh install`, including the `floria-toolkit` module)

### 1. Build the Shared Library (`libft.so`)

```bash
./build.sh
# or
pasbuild compile
```
Run C-ABI tests (`TestRunner` loading `target/libft.so` dynamically):
```bash
./build.sh test
# or
pasbuild test
```

### 2. Build & Run C Examples

```bash
./build.sh examples
# or
./build_examples.sh

# Run any example binary built in target/
./target/example_c_main
./target/example_c_amamizu_showcase
./target/example_c_egl_gpu_showcase
./target/example_c_gpu_vector_stress_test
./target/example_c_url_entry
./target/example_c_pathbar
./target/example_c_file_dialog
./target/example_c_advanced_desktop_widgets
./target/example_c_window_button
./target/example_c_form_controls
./target/example_c_menus
./target/example_c_widget_context_menus
./target/example_c_containers
./target/example_c_container_render_area
./target/example_c_css_button
./target/example_c_css_animation
./target/example_c_chinese
./target/example_c_multilingual
```

### 3. Run Python Examples

```bash
python3 examples/python/app.py
python3 examples/python/fastfetch_ui.py
python3 examples/python/blur_showcase.py
python3 examples/python/terminal_transparency.py
```

---

## Directory Layout

```
floria-toolkit/
├── docs/                     # Detailed documentation & guides
│   ├── api-reference.md      # Full C API Reference
│   ├── theming.md            # CSS theming & transitions guide
│   ├── widgets.md            # Widget catalog & architecture
│   ├── architecture.md       # Graphics pipe & backend design
│   └── design-rationale.md   # Architectural invariants & design rationale
├── include/
│   └── ft.h                  # C/C++ API header
├── src/main/pascal/
│   ├── ft.pas                # Shared library entry point and C ABI exports (delegating to Floria.Toolkit.*)
│   ├── ft.cabi.callbacks.pas # C function-pointer callback trampolines for Object Pascal events
│   └── ft.lpr                # Lazarus project source
├── src/test/pascal/
│   └── TestRunner.pas        # C-ABI shared-library tests (loads target/libft.so via dynlibs)
├── themes/                   # Mirrored CSS theme stylesheets (embedded in florialib ft_themes.res)
├── examples/
│   ├── c/                    # C demo applications (*.c)
│   └── python/               # Python ctypes applications (*.py)
└── project.xml               # PasBuild package manifest (depends on florialib)
```

Note: The native Object Pascal toolkit implementation (`Floria.Toolkit.*`), widget units (`floria.toolkit.widget.*.pas`), SVG icon assets, and bundled CSS theme `.res` bundles now live in `florialib/floria-toolkit`.

---

## Roadmap

High-priority initiatives include:

- **Graphics Backends (`TFtCanvas`)**: Extending GPU vector backends (OpenGL / Vulkan) alongside the first-party CPU reference engine (`Floria.Canvas.CPU` / `Floria.Raster.*`).
- **X11 Desktop Environment & Window Manager (DE/WM)**: Expanding ICCCM/EWMH integration, styled titlebars (`TFtWindowButton`), panels, docks, taskbars, and compositing, with future Windows (Win32) and macOS (Cocoa) backends.
- **Standard Dialogs & Modals**: File Chooser, Directory Selector, Color Picker, and Alert/Confirmation dialogs (`ft_message_dialog_*`).
- **Typography & i18n**: HarfBuzz shaping, UAX #9 BiDi support, and IME integration (`ibus` / `fcitx5`).
- **System Integration**: Cross-application drag-and-drop (XDnD) and desktop notifications.

See [ROADMAP.md](ROADMAP.md) for detailed technical milestones.

---

## License & Commercial Use

Floria Toolkit is open-source software licensed under the **[Mozilla Public License 2.0 (MPL-2.0)](LICENSE)**.  
Copyright (c) Floria Project / Dio Affriza.

### Developer & Linking Freedom (Static and Dynamic Linking)

Unlike viral copyleft licenses (such as GPL) or restrictive library licenses (such as LGPL with strict static linking caveats), the **MPL 2.0 is a file-level copyleft license specifically chosen to empower application developers**:

- **Static and Dynamic Linking Allowed**: You may freely link Floria Toolkit into your applications—either **statically** (e.g. bundled directly into a standalone binary) or **dynamically** (as a shared library `libft.so` / `libft.dll` / `libft.dylib`).
- **Keep Your Application Proprietary or Open Source**: The MPL 2.0 explicitly treats your application code as a "Larger Work". You are **not required** to release or open-source your own application code, business logic, or proprietary assets.
- **File-Level Copyleft**: The copyleft requirements apply solely to the source files of Floria Toolkit itself. If you modify any existing Floria Toolkit source files (`src/main/pascal/*`), you must make those modified Floria source files available under the MPL 2.0. Any new, separate files you author for your application remain entirely under your own license terms.
- **Commercial & Proprietary Friendly**: Floria Toolkit is fully suited for commercial products, closed-source enterprise software, indie games, open-source projects, and desktop environments alike.

### Support This Project

If you find this project useful and want to support its ongoing development, consider buying me a coffee! Your support helps me dedicate more time to maintaining the project, fixing bugs, and adding new features.

[![Ko-fi](https://img.shields.io/badge/Ko--fi-Buy%20Me%20a%20Coffee-F16061?style=for-the-badge&logo=ko-fi&logoColor=white)](https://Ko-fi.com/afumi)
[![PayPal](https://img.shields.io/badge/PayPal-Donate-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://paypal.me/afuriza)


