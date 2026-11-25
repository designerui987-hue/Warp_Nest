# Controlled Steam Experiment Matrix

**Runtime**: `wine-11.21 (Staging)` (Gcenx `macOS_Wine_builds` `x86_64` WoW64)  

| Exp | Bottle | Session ID | Config | Expected | Actual Outcome | Rollback |
|-----|--------|------------|--------|----------|----------------|----------|
| **A** | `SteamExpBottle` | `214EC19F` | Current official `SteamSetup.exe`, `gpu-default` | Bootstrap & launch | Installed `Steam.exe`; `Steam` bootstrap dialog (`394x129`) rendered (`99.3%` non-dark) while downloading client update. | Clean stop via `warpctl steam stop` |
| **B** | `SteamBottle` | `C81189B2` | `wined3d-opengl`, `gpu-default` | ANGLE D3D11 init | `EGL_NOT_INITIALIZED` -> GLES2 fallback -> `SwapChain9` `EGL_BAD_ALLOC`; `Sign in to Steam` `BLACK_SCREEN`. | Clean stop |
| **C** | `SteamBottle` | `8149/310BBEB6` | `Direct3D\renderer=vulkan`, `gpu-default` | WineD3D Vulkan ANGLE | Identical `EGL_NOT_INITIALIZED` / `EGL_BAD_ALLOC`; Window `1181` `OnScreen: true`, `0.0%` non-dark. | Deleted `renderer` reg key |
| **D** | `SteamExpBottle` | `ABC00BA2` | Current official Steam, `disable-gpu` | Software CEF UI | `Steam` bootstrap dialog (`394x129`) active while package download completes. | Clean stop |
| **E** | `SteamBottle` | `AB74C15F` | `disable-gpu` + experimental `webhelper` wrapper (`--host-resolver-rules`) | Forwarded flags & UI | Wrapper forwarded `--host-resolver-rules` to `NetworkService` (`webhelper.txt`), but `winemac.drv` still showed `0.0%` non-dark. | Restored `steamwebhelper.original.exe` via `steam repair` |
