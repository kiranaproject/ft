# Floria Toolkit Architecture

Floria Toolkit (`Ft`, `libft.so`) exposes a C ABI (`include/ft.h`) over the native Object Pascal desktop GUI implementation in `florialib` (`floria-toolkit` module), pairing first-party CPU vector graphics (`Floria.Canvas.CPU`) and optional EGL/GLES2 acceleration with CSS theming.

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│             Client Applications / Language Hosts             │
│                 (C, C++, Python, Rust, Zig, Go)             │
└──────────────────────────────┬──────────────────────────────┘
                               │ C ABI (include/ft.h)
┌──────────────────────────────┴──────────────────────────────┐
│     C FFI Layer in floria-toolkit (ft.pas, callbacks)       │
└──────────────────────────────┬──────────────────────────────┘
                               │
┌──────────────────────────────┴──────────────────────────────┐
│           Native Widget Toolkit (florialib/floria-toolkit)  │
├──────────────────────────────┬──────────────────────────────┤
│    Widget Engine             │    CSS & Theming Engine      │
│    - floria.toolkit.widget.* │    - floria.toolkit.css      │
│    - buttons, containers,    │    - floria.toolkit.theme    │
│      tabs, tables, images,   │    - floria.toolkit.animation│
│      menus, dialogs, xdnd    │      + ft_themes/ft_icons.res│
├──────────────────────────────┴──────────────────────────────┤
│          Window Abstraction (floria.toolkit.window)         │
│          - TFtCustomWindow, focus, dirty rect, clipboard    │
├─────────────────────────────────────────────────────────────┤
│   2D Vector Graphics Engine (florialib CPU + GPU Modules)   │
│   - Analytic Scanlines & Curves (Floria.Raster.*, Canvas.CPU│
│   - Gaussian/Box Blur (Floria.Image.Blur) & Font/BiDi       │
│   - EGL / GLES2 Hardware Canvas (Floria.Canvas.GL)          │
├─────────────────────────────────────────────────────────────┤
│               Platform Backends & Event Loop                │
│   ┌───────────────────────────────┬──────────┬──────────┐   │
│   │ X11/XCB (Floria.Toolkit.      │ WinAPI   │ Cocoa    │   │
│   │ Backend.X11 / Backend.EGL)    │ (Planned)│ (Planned)│   │
│   └───────────────────────────────┴──────────┴──────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## Core Components

### 1. Dual Graphics Pipeline: EGL GPU Acceleration & Native CPU Rasterizer
Floria Toolkit uses a polymorphic 2D graphics pipeline provided by `florialib`:
- **Hardware-Accelerated GPU Canvas (`TFtCanvasGL`)**:
  - Backed by dynamic **EGL 1.4/1.5** and **OpenGL ES 2.0** bindings (`Floria.GL`, `Floria.GPU.Context`).
  - Draw-call batching (`TFloriaRenderBatch`) streaming vertices to GPU VBOs with AOT precompiled GLSL shaders (`Floria.GPU.Shaders`), SDF rounded rectangles/borders/shadows, and path tessellation.
- **First-Party CPU Software Reference Engine (`TFtCanvasCPU` / `TFloriaCanvasCPU`)**:
  - Pure Object Pascal 24.8 fixed-point analytic scanline rasterizer (`Floria.Raster.*`) with zero AggPas/`fpgui-framework` dependency.
  - Subpixel antialiasing for vector curves, gradients, strokes, and text.
  - Multi-pass box/Gaussian blurs (`Floria.Image.Blur`) and elevation shadows.
  - Deterministic pixel output across headless CI, virtual machines, and systems without GPU drivers.
- **Clipping & Asset Rendering**:
  - Clip stacks (`PushClipRect`, `PushRoundedClip`), dynamic FreeType/HarfBuzz font rendering (`Floria.Font`, `Floria.Text.*`), and SVG vector decoding (`Floria.SVG.*`).

### 2. Window Abstraction Layer (`Floria.Toolkit.Window`)
`TFtCustomWindow` (`TFtWindow`) decouples widgets and menus from platform backends:
- **Encapsulated Surfaces**: Supports software `TFtCanvasCPU` and hardware `TFtCanvasGL`.
- **Modal Event Loop**: `ShowModal` and `ft_window_show_modal` run isolated event loops for dialogs.
- **Dirty Rectangle Tracking**: Selective region invalidation (`InvalidateRect`) limits re-rasterization and blit regions.
- **Focus & Selection Management**: Keyboard traversal (`FocusNext`), active popup coordination, and clipboard / primary selection APIs.
- **Desktop Shell & EWMH Protocols**: Strut reservations (`_NET_WM_STRUT_PARTIAL`), pointer grabs (`GrabInput`, `GrabPopupInput`), and event filters.

### 3. X11/XCB Backend & Event Loop (`Floria.Toolkit.Backend.X11`, `TFtX11Window`)
- **Native X11/XCB Integration**: `TFtX11Window` implements XCB window creation, XSHM/GC surface presentation, and input translation.
- **Deadline-Driven Event Loop**: Runs due tasks, sleeps until the next frame or timer deadline, or blocks in `poll()` when idle. Frame ticks (`ft_set_tick_callback`), timers (`ft_set_timer`), and animations run independently with remainder-based pacing.
- **Compositor Integration**: EWMH window types, window opacity, and `_KDE_NET_WM_BLUR_BEHIND_REGION` blur hints.

### 4. CSS & Theming Engine (`Floria.Toolkit.CSS`, `Floria.Toolkit.Theme`)
- **Standards-Based Parser**: Uses `Floria.CSS` from `florialib` to parse `.css` stylesheets.
- **Style Resolution & Specificity**: Evaluates element, class, ID, and pseudo-class selectors with CSS variable fallback.
- **Dirty-Flag Invalidation**: Cached resolved styles recompute when `InvalidateStyle()` is called.

### 5. Transition & Animation Engine (`Floria.Toolkit.Animation`)
- **Property Transitions**: Interpolates color, radius, border, and shadow changes across `linear`, `ease`, `ease-in`, `ease-out`, and `ease-in-out` curves.

### 6. C FFI Layer (`ft.pas`, `ft.cabi.callbacks.pas`, `include/ft.h`)
- **Append-Only ABI**: `ft.pas` and `ft.cabi.callbacks.pas` export C-callable functions using fixed C types (`int32_t`, `double`, `const char*`, C callback pointers) and opaque handles (`FtWidget`, `FtMenuItem`).
- **Foreign Language Interop**: Shared library `libft.so` supports C, C++, Python (`ctypes`), Rust, Zig, and Go; Object Pascal projects use `florialib`'s `floria-toolkit` module directly without going through `libft.so`.

---

## Further Reading

- **[Design Rationale & Architectural Invariants](design-rationale.md)**
- **[Theming & CSS Architecture](theming.md)**
- **[Widget Catalog & Custom Widgets](widgets.md)**
- **[Full C API Reference](api-reference.md)**
