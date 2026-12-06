# Floria Toolkit Design Rationale

This document captures the architectural decisions, design invariants, and lessons learned during the engineering of Floria Toolkit (`Ft`). It serves as an authoritative reference for contributors and developers extending the toolkit.

---

## Table of Contents
1. [Core Philosophy & Stability Guarantees](#1-core-philosophy--stability-guarantees)
   - [Desktop-First Priority: No Tablet/Hybrid Compromises](#11-desktop-first-priority-no-tablethybrid-compromises)
   - [First-Class X11 Commitment](#12-first-class-x11-commitment)
   - [Avoiding the GTK Churn: The Windows API Standard of Stability](#13-avoiding-the-gtk-churn-the-windows-api-standard-of-stability)
   - [Zero Heavy Runtime Dependencies](#14-zero-heavy-runtime-dependencies)
   - [Subpixel Vector Fidelity & Clean Separation](#15-subpixel-vector-fidelity--clean-separation)
2. [Native Windowing & Compositor Cleanliness](#2-native-windowing--compositor-cleanliness)
3. [Window Abstraction Layer (`TFtWindow`)](#3-window-abstraction-layer-tftwindow)
4. [Graphics Engine: First-Party CPU Rasterizer and EGL Pipeline](#4-graphics-engine-first-party-cpu-rasterizer-and-egl-pipeline)
5. [CSS Engine, Specificity & Semantic Theming](#5-css-engine-specificity--semantic-theming)
6. [Rendering Pipeline & Partial Invalidation](#6-rendering-pipeline--partial-invalidation)
   - [Zero CPU Waste at Idle](#zero-cpu-waste-at-idle)
   - [Virtualized Data Grids & The "Cell Stamp" Flyweight Pattern](#virtualized-data-grids--the-cell-stamp-flyweight-pattern)
7. [Universal C ABI & Language Bindings](#7-universal-c-abi--language-bindings)
8. [Modularity & Linker Invariants](#8-modularity--linker-invariants)

---

## 1. Core Philosophy & Stability Guarantees

Floria Toolkit (`Ft`) is engineered to solve fundamental frustrations in modern desktop and cross-platform GUI development:

### 1.1 Desktop-First Priority: No Tablet/Hybrid Compromises
Modern UI design trends have repeatedly compromised desktop productivity by chasing unified phone/tablet "hybrid" interfaces. This trend has introduced oversized touch padding, drastically reduced information density, hidden or disappearing scrollbars, awkward hamburger menus, modal drawer navigations, and tablet gestures that handicap desktop mouse-and-keyboard workflows.

Floria Toolkit is **unapologetically desktop-first**:
- **High Information Density**: Built specifically for data-rich desktop applications requiring compact data grids, hierarchical trees, docking splitters, toolbars, and notebook tabs.
- **Precision Cursor Ergonomics**: Engineered for high-precision mouse pointer interactions, pixel-perfect hover states, instant tooltips, standard context menus, and mouse wheel navigation.
- **Comprehensive Keyboard Navigation**: Deep support for keyboard accessibility, including standard tab traversal (`FocusNext`), mnemonic accelerators, menu shortcuts, and directional navigation.
- **Traditional Desktop Paradigms**: Real menu bars, dockable toolbars, persistent scrollbars, status bars, and coordinated multi-window workflows are foundational, first-class features.

### 1.2 First-Class X11 Commitment
While providing a clean window abstraction layer for future backends (WinAPI, Cocoa), **X11/XCB is treated as a premier, first-class citizen**—not a legacy burden slated for deprecation or treated with hostile neglect.

X11 has decades of proven stability, battle-tested network transparency, robust remote display protocols, comprehensive window management standards (ICCCM/EWMH), and an enormous installed base across technical, engineering, scientific, and enterprise environments. Floria Toolkit natively targets modern XCB (`libxcb`) with microsecond event dispatch, zero bloated intermediate libraries, and full support for EWMH window types, native window hints, and compositor blur protocols (`_KDE_NET_WM_BLUR_BEHIND_REGION`).

### 1.3 Avoiding the GTK Churn: The Windows API Standard of Stability
The Linux desktop development ecosystem has suffered from severe fragmentation and developer fatigue driven by the incessant churn, behavioral shifts, and architectural resets between GTK2, GTK3, and GTK4:
- **Frequent ABI & API Breakage**: Minor and major releases frequently altered function signatures, removed public APIs, broke language bindings, and required continuous application refactoring.
- **Disruption of Theming & Conventions**: Theme engines and CSS rules were repeatedly invalidated between point releases. Established desktop conventions (such as notification tray icons, submenus, standard file dialogs, and native window frame integration) were deprecated or stripped in favor of forced Client-Side Decorations (CSD).
- **The Windows API Standard**: In contrast, the classic Microsoft Windows API (Win32) established the industry standard for long-term binary stability: software compiled against Win32 decades ago continues to run, link, and render reliably on modern operating systems.
- **Floria Toolkit's Stability Invariant**: Floria Toolkit adopts the **Windows API standard of stability**. Our C ABI (`include/ft.h`, `libft.so`) is designed to be permanent, dependable, and strictly backward-compatible:
  - **No ABI churn**: We do not break binary or API compatibility every two minor releases.
  - **Opaque Handle Architecture**: All public entities ([`FtWidget`](../include/ft.h), [`FtMenuItem`](../include/ft.h)) are opaque handles. Internal Pascal classes, memory layouts, and virtual method tables remain hidden behind the C boundary.
  - **Append-Only Evolution**: New features and parameters are introduced through new, additive functions without altering or removing existing symbols.
  - **Reliable Long-Term Platform**: Developers writing software in C, C++, Python, Rust, Zig, Go, or Pascal can rely on `libft.so` as a rock-solid, permanent foundation that will not break underneath them.

### 1.4 Zero Heavy Runtime Dependencies
Unlike Web/Electron/Chromium wrappers (which consume hundreds of megabytes of memory and introduce noticeable event loop latency) or monolithic C++ frameworks (with fragile compiler-specific ABIs and gigabyte-scale toolchains), Floria Toolkit compiles down to a compact, standalone native shared object (`libft.so` / `libft.dll`) using modern Free Pascal. It starts up in microseconds and maintains a near-zero idle CPU and memory footprint.

### 1.5 Subpixel Vector Fidelity & Clean Separation
All curves, rounded corners, text glyphs, and elevation shadows are rendered with first-party analytic scanline vector rasterization (`Floria.Canvas.CPU` and `Floria.Raster.*`) or optional EGL/GLES2 shaders (`Floria.Canvas.GL`). Widget mechanics (layout, focus traversal, event routing) are decoupled from visual styling (CSS stylesheet engine) and windowing backends.

---

## 2. Native Windowing & Compositor Cleanliness

### The Problem: Double Shadows and Clipped Corners
Top-level popup menus (`TFtContextMenu`), dropdown menus, and hint/tooltip windows (`TFtHintWindow`) are native operating system windows (e.g., setting `_NET_WM_WINDOW_TYPE_POPUP_MENU` and `_NET_WM_WINDOW_TYPE_TOOLTIP` in X11/XCB). 

When a toolkit renders internal software drop shadows (`Canvas.DrawShadow`) or software rounded corners (`Canvas.DrawRoundedRect`) inside these window buffers:
1. **Double Shadows**: Modern window managers and compositors (Picom, KWin, Mutter, Windows DWM, macOS WindowServer) automatically generate elevation shadows for windows based on their EWMH type. Drawing a software shadow inside the buffer creates a dark, muddy "double shadow" effect.
2. **Corner Clipping & Visual Artifacts**: Drawing a rounded rectangle inside a rectangular window buffer leaves the four outer corners visible (often as black or background-colored triangles) unless complex 32-bit ARGB shape masks are configured.
3. **Fragile User Hacks**: Users are forced to write fragile compositor configuration rules (e.g. `shadow-exclude = [ "_NET_WM_WINDOW_TYPE_TOOLTIP" ]` or custom `corner-radius-rules` in `picom.conf`).

### The Invariant: Flat Rectangular Plates for Native Popups
All native top-level popup surfaces (`TFtContextMenu`, `TFtHintWindow`, `ftwtTooltip`, `ftwtPopupMenu`, `ftwtDropdownMenu`) **must render as clean flat rectangular plates**:
- **Zero Software Radius**: Pass `CustomRadius := 0.0`.
- **Zero Software Shadow**: Omit calls to `Canvas.DrawShadow`.
- **Clean 1px Border Outline**: Draw a flat filled rectangle with a 1px border outline (`Canvas.DrawRect` + `Canvas.DrawRoundedRectOutline(X, Y, W, H, 0.0, 1.0, ...)`).
- **Let the Compositor Work**: Allow the user's window manager and compositor to natively handle window-level corner radius, elevation drop shadows, and blur behind regions according to their system preferences.

### The Invariant: Popup Windows Render on the Software Path (WM-29)
Popup-menu windows created by `TFtContextMenu.Create` are forced onto the software rendering path (`TFtEGLWindow.IsHardwareAccelerated := False`), even when the EGL backend is active. This is deliberate, not an oversight to be "optimized" back to EGL.

A popup menu is a short-lived override-redirect window, created lazily and destroyed often. On the EGL path its teardown (`CleanupGLPipeline` + `eglDestroySurface` / `eglDestroyContext`) corrupts the Composite-redirected backing storage of the *other* EGL windows in the same process: measurably, destroying a task's context menu blanked the shellsama bottom panel under any compositor (wmsama and Marco alike), while `eglSwapBuffers` on the panel kept returning `EGL_TRUE`. Menus are small and drawn once per open, so software rendering costs nothing and eliminates the entire failure class. See `wmsama/docs/roadmap.md` WM-29 for the full investigation.

---

## 3. Window Abstraction Layer (`TFtWindow`)

### Decoupling Widgets from Platform Backends
`TFtCustomWindow` / `TFtWindow` (implemented in `florialib`'s `Floria.Toolkit.Window` unit) abstracts platform backends (`Floria.Toolkit.Backend.X11`, `Floria.Toolkit.Backend.EGL`) away from widget implementations:
- **Encapsulated Surface Management**: `TFtCustomWindow` holds the double-buffered software surface (`FPixelBuffer`) and CPU canvas (`FCanvas: TFtCanvasCPU`).
- **Standardized Focus & Popup Grab**: Focus traversal (`FocusNext`), focused widget notification, and grabbed popup dismissal logic reside in `TFtCustomWindow`, independent of platform events.
- **Factory Registration Pattern**: Native backends register their implementation class (`FtRegisterWindowClass()`), instantiated via `FtCreateWindow()`.
- **Platform Hook Methods**: Backends implement virtual methods (`Show()`, `Hide()`, `Repaint()`, `Resize()`, `SetPosition()`, `ClientToScreen()`, `ClaimClipboard()`, `SetHardwareAccelerated()`, etc.).

---

## 4. Graphics Engine: First-Party CPU Rasterizer and EGL Pipeline

### Subpixel Vector Accuracy & Drop Shadows
Floria Toolkit uses `florialib`'s pure Object Pascal CPU rasterizer (`Floria.Canvas.CPU`, `Floria.Raster.*`, `Floria.Font.FreeType`) and optional GPU backend (`Floria.Canvas.GL`):
- **Subpixel Antialiasing**: Evaluates 24.8 fixed-point coverage values along vector boundaries.
- **2D Drop Shadows**: Employs multi-pass separable blurs (`Floria.Image.Blur`) and SDF analytical box shadows (`Floria.GPU.*`).
- **Zero-Driver Reliability**: `Floria.Canvas.CPU` operates with zero 3D driver or external AggPas dependencies, ensuring deterministic rendering in headless CI runners, containers, remote X11/VNC sessions, and virtual machines.

---

## 5. CSS Engine, Specificity & Semantic Theming

### Pure CSS Architecture (`Floria.CSS`)
Stylesheets are written in standard `.css` syntax and parsed directly into abstract syntax trees. Key rules govern theme resolution:
1. **Border Inheritance Guards**:
   In `ApplyBaselineDefaults`, never assign a baseline border color unless the widget style already has an active border width (`AStyle.HasBorderWidth and (AStyle.BorderWidth > 0.0)`). Non-bordered elements (like labels or flat containers) must not be forced to render outlines.
2. **Pure Token Blocks for `.dark`**:
   When declaring dark mode rules via `:root.dark, .dark`, restrict the block strictly to custom property definitions (`--token: #...;`). Never attach general element rules (like `background-color: var(--window-bg)`) inside `.dark`, as class specificity `(0, 1, 0)` will override base element selectors (`button`, `container`, etc.).
3. **Semantic Tokens Over Arithmetic Dimming**:
   Never apply fixed arithmetic multipliers (e.g., `Color * 0.6`) to darken or lighten text for disabled states. On light themes, multiplying dark text makes it darker and blacker instead of muted. Always query semantic tokens (`--text-disabled`, `--disabled-text-color`) and resolve `:disabled` pseudo-class styles.

---

## 6. Rendering Pipeline & Partial Invalidation

### Zero CPU Waste at Idle
Floria Toolkit is engineered to achieve 60 FPS fluidity when animated while dropping to 0% CPU consumption when idle:
- **Partial Invalidation**: Indeterminate progress bars, glowing buttons, and hover transitions only invalidate the bounding box of the active widget (`InvalidateRect`). The event loop blits only the damaged dirty region to the display.
- **Paced Event Loop**: The backend loop runs whatever is due, then sleeps until the next deadline — the earlier of the next frame boundary and the next timer deadline — or blocks in `poll()` / `epoll()` indefinitely when nothing is scheduled. Frame pacing waits for the *remainder* of the frame, so work already done is not paid for twice.
- **Update Rate Is Not Frame Rate**: Slow periodic work (a clock, status polling) uses `ft_set_timer` at its own interval rather than a per-frame tick callback. Driving a 1 Hz clock from a 60 Hz callback costs 60 wake-ups a second to discover 59 no-ops; measured at 0.021 cores versus 0.010 on a timer, and 0.000 with no tick callback at all because the loop blocks between fires.
- **Hierarchical Scissor Clipping**: Nested containers maintain a scissor rectangle stack in `TFtCanvasCPU`. Child widgets outside container viewports are clipped mathematically without overdraw.

### Virtualized Data Grids & The "Cell Stamp" Flyweight Pattern
When rendering massive datasets (such as hundreds of thousands or millions of tabular rows):
- **0% Idle CPU Waste**: The grid does not poll or run continuous background render loops. It updates visible bounds only when scroll offsets change, window resizes occur, or explicit data mutations are signaled.
- **Visible Bounds Virtualization**: The grid never instantiates, measures, or tracks offscreen data cells. It strictly projects the row and column slice intersecting the current viewport based on scroll position (`ScrollX`, `ScrollY`).
- **Reusable "Cell Stamp" Flyweight Layout**: Rather than instantiating thousands of heavy `FtWidget` instances for every cell in a dataset, the grid utilizes a single reusable "Cell Stamp" layout and paints the data dynamically as the user scrolls. This maintains flat $O(1)$ memory overhead, eliminates allocation churn, and guarantees microsecond responsiveness even with 1,000,000+ data rows.

---

## 7. Universal C ABI & Language Bindings

### Clean FFI Interoperability
All toolkit capabilities are exposed across a standard C dynamic library ABI (`libft.so` / `libft.dll` / `include/ft.h`):
- **Opaque Pointers**: Widgets and menu items are passed as opaque handles (`FtWidget`, `FtMenuItem`), completely shielding foreign runtimes from internal Free Pascal object layouts and VMT tables.
- **C-Compatible Types**: All function signatures use fixed-width integer and floating-point primitives (`int32_t`, `double`, `const char*`).

### Python `ctypes` Binding Invariants
When authoring Python bindings:
- **Explicit UTF-8 Conversions**: Non-ASCII characters must never be placed inside raw byte literals (e.g. `b"..."` causes `SyntaxError`). Use a dedicated `to_bytes()` helper function.
- **Callback Retention**: Always store `CFUNCTYPE` instances in a persistent Python reference structure (e.g. `g_callbacks.append(cb)`). Otherwise, Python's garbage collector frees the closure while the C event loop holds the function pointer, leading to segmentation faults.
- **Explicit Float Casting**: Pass floating-point values explicitly as `ctypes.c_double(val)` to preserve 64-bit IEEE precision across the ABI.

---

## 8. Modularity & Linker Invariants

### Smart-Linking and Image Codecs
- **Explicit Codec Unit Import**: When utilizing `Floria.Image.Core` or image widgets (`TFtImage`, `ft_image_*`), consumer units (`ft.pas`, `floria.toolkit.widget.images.pas`, `TestRunner.pas`) must explicitly list the desired codec units (`Floria.Image.PNG`, `Floria.Image.BMP`, `Floria.Image.JPEG`, `Floria.Image.GIF`, `Floria.Image.WebP`) in their `uses` clause.
- **Preventing Codec Pruning**: Pascal image codecs register their handlers dynamically in their unit `initialization` blocks. If the consumer does not explicitly import the codec units, Free Pascal's smart-linker strips them as dead code, triggering runtime `"Unsupported or unrecognized image format"` errors.
- **PasBuild Descriptor Invariant**: The single, authoritative configuration file for PasBuild is `project.xml`. No JSON or YAML config exists.
