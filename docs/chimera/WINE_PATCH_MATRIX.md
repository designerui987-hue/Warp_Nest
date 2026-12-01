# Wine Source & Patch Differential Matrix (Project Chimera — Phase 2)

**CrossOver Runtime:** `wine-11.0-8726-g2e2f5fca349` (`VERIFIED`)  
**WarpNest Runtime:** `wine-11.21 (Staging)` (`VERIFIED`, pinned in `runtimes/manifest.json` with SHA-256 `d7bcd5abf4df27aae397a7898aef074fea4a2e0b51e0a55aa9659517bbf9d452`)  
**Upstream CrossOver FOSS Source Page:** `https://www.codeweavers.com/crossover/source` (`VERIFIED` via web search; local source tarball not downloaded in this read-only phase)

---

## 1. Feature & Patch Matrix

| Subsystem | CrossOver 26.3 (`wine-11.0-8726`) | WarpNest (`wine-staging-11.21`) | Impact & Status |
| --- | --- | --- | --- |
| **Mach-Semaphore Sync (`WINEMSYNC`)** | Present (`msync.c`, `WINEMSYNC=1`) | Absent (has Linux-oriented `inproc_sync` stubs) | `VERIFIED` — High-contention games & Steam IPC benefit from Mach-semaphore MSync on macOS. |
| **Cross-Process `CALayerHost` / Metal Compositing** | `WineMetalView`, `macdrv_view_create_metal_view`, `d3dmetal_client_surface` | `WM_MACDRV_CREATE_REMOTE_LAYER`, `addCALayerHostViewWithContextId:`, `macdrv_client_surface_acquire_metal_swapchain` | `VERIFIED` — Upstream Wine 11.21 already includes remote `CALayerHost` compositing for CEF/multi-process child windows. |
| **Mac Driver Gamma** | `AllowSetGamma = 0` in bottle `user.reg` | Default Wine Staging setting | `VERIFIED` — Prevents full-screen gamma-ramp flicker/corruption on macOS displays. |
| **Direct3D `cb_access_map_w`** | `"cb_access_map_w"=dword:00000001` in `[Software\Wine\Direct3D]` | Not set by default | `VERIFIED` — CrossOver sets writable constant-buffer mapping flag for WineD3D compatibility. |
| **Systray Handling** | `[Software\Wine\Systray] "Hidden"=dword:00000001` | Default Wine tray window | `VERIFIED` — Suppresses redundant Windows systray window in macOS menu/dock space. |
| **Proprietary D3DMetal (`apple_gptk`)** | Bundled in `lib64/apple_gptk` | Excluded by policy (`AGENTS.md` #7) | `VERIFIED` — Must remain excluded; WarpNest uses DXMT + DXVK/MoltenVK. |
