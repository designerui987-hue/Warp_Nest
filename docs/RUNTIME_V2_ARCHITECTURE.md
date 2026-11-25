# WarpNest Runtime V2 Architecture (CodeWeavers Open-Source Wine + Matched Backends)

**Status**: `BLOCKED` (Tested `WS12WineCX24.0.7_7.tar.xz` — missing external `@rpath/libinotify.0.dylib`; self-contained `wine-staging-11.21` restored with pinned SHA-256)

---

## 0. Live Runtime V2 Ingestion Test Result (2026-11-26)
- Downloaded `Sikarugir-App/Engines` `WS12WineCX24.0.7_7.tar.xz` and verified SHA-256 `203f9e9fd6c2cc77e6525d798a434ced326145db34a356355e05659d3445fd1c`.
- `wine --version` reported `wine-9.0 (SikarugirCX 24.0.7)`, **but** `wineserver` failed at runtime with:
  ```text
  dyld: Library not loaded: @rpath/libinotify.0.dylib
    Referenced from: engines/wine-default/bin/wineserver
  ```
  because Sikarugir engine tarballs are not self-contained (they rely on Sikarugir's external wrapper `Frameworks/` directory).
- Upgraded `WineEngine.validate()` and `scripts/fetch_runtime.sh` to check `wineserver -h` in addition to `wine --version`, and restored the self-contained `wine-staging-11.21-osx64.tar.xz` (`sha256: d7bcd5abf4df27aae397a7898aef074fea4a2e0b51e0a55aa9659517bbf9d452`).
- Building CodeWeavers `crossover-sources` from source on this host is blocked by missing build dependencies (`brew`, `x86_64-w64-mingw32-gcc`, `cmake`, `pkg-config`).

---

## 1. Why Runtime V2 Is Needed
Stock upstream Wine Staging 11.21 (`Gcenx/macOS_Wine_builds`) passes all 7 Win32/Direct3D `warpctl test` stages on Apple M5, but fails to composite Steam's CEF `Sign in to Steam` window (`0.0%` non-dark pixels) and fails WineD3D D3D11 ANGLE initialization (`EGL_NOT_INITIALIZED`).

---

## 2. Matched Component Versions & Licenses

| Component | Target Version / Source | License | Role |
|-----------|-------------------------|---------|------|
| **Wine Core** | CodeWeavers CrossOver open-source Wine (`crossover-sources` `winemac.drv` + cross-process surface patches) | `GNU LGPL-2.1-or-later` | Native Cocoa `winemac.drv` + CEF compositor compatibility |
| **DXMT** | `0.80` (`3Shain/dxmt`) | `LGPL-2.1 / MIT` | Direct3D 10/11 -> Metal (`winemetal.so` + `d3d11.dll` + `dxgi.dll`) |
| **DXVK** | `2.5.3` / `DXVK-Mac 3.x` | `zlib / libpng` | Direct3D 8/9/10/11 -> Vulkan -> MoltenVK |
| **MoltenVK** | `1.4.0` (`KhronosGroup/MoltenVK`) | `Apache-2.0` | Vulkan 1.4 -> Metal 3.1 ICD (`libMoltenVK.dylib`) |
| **D3DMetal (Optional)** | Apple GPTK | Proprietary Evaluation | **Never redistributed**; local user ingest only |

---

## 3. Reproducible Build & Verification Requirements
1. Pin exact upstream git commit / tarball SHA-256 in `runtimes/manifest.json`.
2. Build in an isolated staging prefix, verify `wine --version` behaviorally, and run `SteamVerificationLadder` Steps 1–9 before promoting to `engines/wine-default`.
3. Comply with LGPL-2.1 by publishing any Wine source modifications and keeping `WarpNestApp` dynamically/process-isolated.
