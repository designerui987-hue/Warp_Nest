# Steam Differential Report (Project Chimera — Phase 3)

**Scope:** Read-only comparison of CrossOver 26.3 `Steam` bottle configuration vs. WarpNest `SteamBottle` and `Sources/WarpCore/WarpIntegrations/SteamBridge/`.  
**Privacy & Security:** No Steam credentials, `loginusers.vdf`, or auth tokens were read or recorded (`VERIFIED`).

---

## 1. Bottle & Registry Configuration Comparison (`VERIFIED`)

| Setting | CrossOver 26.3 `Steam` Bottle | WarpNest (`SteamBottle` / `SteamBridge`) | Notes |
| --- | --- | --- | --- |
| **Bottle Sync Env** | `"WINEMSYNC" = "1"` in `cxbottle.conf` | Standard Wine server sync (no `WINEMSYNC` in `wine-staging-11.21`) | `VERIFIED` |
| **Mac Driver Gamma** | `[Software\Wine\Mac Driver] "AllowSetGamma"=dword:00000000` | Not applied in `SteamRecoveryManager` | `VERIFIED` |
| **Systray** | `[Software\Wine\Systray] "Hidden"=dword:00000001` | Not applied | `VERIFIED` |
| **Direct3D** | `[Software\Wine\Direct3D] "cb_access_map_w"=dword:00000001` | Not applied | `VERIFIED` |
| **Per-Exe UI Overrides** | Handled via CrossOver bottle templates / WineD3D for UI | `SteamRecoveryManager.applyPerExecutableSteamUIOverrides` sets `steam.exe` and `steamwebhelper.exe` `d3d11`, `dxgi`, `d3d10core`, `d3d9` -> `builtin` | `VERIFIED` |
| **Sandbox Policy** | Standard Chromium CEF flags unless overridden | `SteamIntegration.recommendedSteamArguments(includeNoSandbox: false)` keeps `-no-sandbox` disabled by default; `CEFRenderMode` supports `--disable-gpu` cleanly | `VERIFIED` |
| **Bottle Isolation** | `~/Library/Application Support/CrossOver/Bottles/Steam` | `/Volumes/Personal/WarpNest/bottles/SteamBottle` (never touches `~/Library/Application Support/Steam`) | `VERIFIED` |

## 2. Key Takeaways (`VERIFIED` / `INFERRED`)

1. **Upstream Wine 11.21 Remote Layer (`VERIFIED`)**: WarpNest's `wine-staging-11.21` `winemac.so` already contains `WM_MACDRV_CREATE_REMOTE_LAYER` and `addCALayerHostViewWithContextId:`, closing the historical CEF child-window compositing gap without needing proprietary CrossOver binaries.
2. **Missing Wine Registry Defaults (`VERIFIED`)**: Applying `AllowSetGamma=0` and `Systray\Hidden=1` in WarpNest's bottle creation/recovery flow is safe, reversible, and matches CrossOver's non-proprietary macOS UX hardening.
3. **AppDefaults Isolation (`VERIFIED`)**: `SteamRecoveryManager.swift` already isolates `steam.exe` and `steamwebhelper.exe` to Wine builtin Direct3D so games inside the same bottle can independently use DXMT or DXVK.
