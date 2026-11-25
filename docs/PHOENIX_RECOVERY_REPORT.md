# Operation Phoenix Recovery — Final Report

**Branch**: `fix/phoenix-recovery`  
**Host**: Apple M5 MacBook Air (`Mac17,3`), macOS 27.2 (Build 26B123), 16.0 GB Unified Memory  
**Runtime**: `wine-11.21 (Staging)` (`x86_64` via Rosetta 2)  

---

## Summary
- **Confirmed Root Causes**:
  1. `gpu-default` ANGLE D3D11 fails (`wined3d_select_feature_level` -> `EGL_NOT_INITIALIZED`) and D3D9 fallback fails (`SwapChain9.cpp:225` `EGL_BAD_ALLOC`).
  2. `--disable-gpu` produces `0` GPU crashes and `Sign in to Steam` (`705x440`) becomes `OnScreen: true`, but `winemac.drv` in stock Wine Staging 11.21 receives `0.0%` non-dark pixels (cross-process / CEF compositor surface limitation, WineHQ Bug 60263).
  3. Win32 GDI control (`notepad.exe`) renders normally (`900x679`), isolating the defect to CEF/ANGLE presentation.
- **P0 Defects Fixed**: All 12 (`P0-001` through `P0-012`) remediated in source and scripts.
- **Login UI & First Game**: Login UI is **not** yet rendering non-black pixels (`BLOCKED`); first real Windows game is `PENDING_MANUAL` / `BLOCKED` on Runtime V2 (`CodeWeavers` open-source Wine `winemac.drv` build).
- **Automated Tests**: `swift test` passed **36/36 tests in 9 suites** (`0.335s`).
