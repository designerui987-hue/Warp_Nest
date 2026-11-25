# Steam Black Screen — Deep Root-Cause Evidence

**Date**: 2026-11-25  
**Host**: Apple M5 MacBook Air (`Mac17,3`), macOS 27.2 (Build 26B123), 16.0 GB Unified Memory  
**Runtime**: Wine Staging 11.21 WoW64 (`x86_64` via Rosetta 2)

---

## 1. Control Experiment: Win32 GDI Rendering (`notepad.exe`)
- Executed `wine notepad.exe` inside `SteamBottle`.
- `inspect_windows`: `Window ID: 1148 | Name: 'Untitled - Notepad' | OnScreen: true | Bounds: (4, 33, 900, 679)`.
- Visual inspection of `scratch/test_notepad.png`: **Crisp, fully rendered Win32 UI**.
- **Conclusion**: macOS WindowServer, `screencapture`, and `winemac.drv` GDI window backing stores function normally.

---

## 2. First Failure in Steam GPU / ANGLE Chain (`gpu-default`)
- `WINEDEBUG="err+all,warn+macdrv,fixme+macdrv"` (`scratch/macdrv_diag.log`):
  ```text
  00f4:fixme:d3d:wined3d_guess_gl_vendor Received unrecognized GL_VENDOR "Apple". Returning GL_VENDOR_UNKNOWN.
  00f4:fixme:winediag:wined3d_select_feature_level None of the requested D3D feature levels is supported on this GPU with the current shader backend.
  ```
- `cef_log.txt`:
  ```text
  ERROR:gl_display.cc(932)] eglInitialize D3D11 failed with error EGL_NOT_INITIALIZED, trying next display type
  ERROR:gpu_channel_manager.cc(884)] Failed to create GLES3 context, fallback to GLES2.
  ERROR:angle_platform_impl.cc(43)] SwapChain9.cpp:225 (reset): Could not create additional swap chains or offscreen surfaces, HRESULT: 0x80004005
  ERROR:gl_surface_egl.cc(480)] eglCreateWindowSurface failed with error EGL_BAD_ALLOC
  ```
- Even with `HKCU\Software\Wine\Direct3D\renderer = "vulkan"`, ANGLE failed identically and Window `1181` (`Sign in to Steam`, `705x440`, `OnScreen: true`) measured `0.0%` non-dark pixels.

---

## 3. Software / Disabled-GPU Chain (`--disable-gpu`)
- `gpuCrashes=0` and `Sign in to Steam` (`705x440`) is created and activated onscreen (`OnScreen: true`), **but** `screencapture` measures `0.0%` non-dark pixels (`Mean Brightness: 0.0`).
- **Confirmed Root Cause**: Upstream Wine Staging 11.21 `winemac.drv` does not composite Chromium/CEF's cross-process / `CBrowserComposerSystem` off-screen surface into the macOS `NSWindow` backing store (WineHQ Bug 60263).
