# WarpNest Runtime V2 Architecture (CodeWeavers Open-Source Wine + Matched Backends)

**Status**: `DESIGNED` (Required to unblock Steam CEF surface rendering on macOS)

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
