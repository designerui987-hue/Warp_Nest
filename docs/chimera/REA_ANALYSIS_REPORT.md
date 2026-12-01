# REA & Static Binary Analysis Report (Project Chimera — Phase 1/2)

**Status of External RE Toolchains:**
- **REA MCP (`morluto/rea`)**: `BLOCKED` — `rea` CLI and REA MCP server are not installed or connected on the host.
- **Ghidra**: `BLOCKED` — `ghidra` is not installed on the host.
- **Reference Repositories (`hemkum/ossover`, `rudolphh/stepover`)**: `UNVERIFIED` — Web search returned no active public GitHub repositories matching those names.
- **Native macOS Analysis (`otool`, `nm`, `strings`, `file`, `codesign`)**: `VERIFIED` — Used directly on `/Applications/CrossOver.app` and `/Volumes/Personal/WarpNest/engines/wine-default`.

---

## 1. Symbol & Linkage Comparison (`VERIFIED`)

### 1.1 `ntdll.so` Synchronization Symbols
| Binary | Observed Sync Strings / Symbols | Status |
| --- | --- | --- |
| CrossOver 26.3 `x86_64-unix/ntdll.so` | `WINEMSYNC`, `msync.c`, `msync_init`, `msync_wait_objs`, `msync_close`, `wine-%lx-msync` | `VERIFIED` |
| WarpNest `wine-staging-11.21` `x86_64-unix/ntdll.so` | `sync.c`, `release_inproc_sync`, `get_server_inproc_sync`, `cache_inproc_sync` (upstream inproc sync; **no `WINEMSYNC` / `WINEESYNC`**) | `VERIFIED` |

### 1.2 `winemac.so` Metal & Remote Layer Symbols
| Binary | Observed Strings / Symbols | Status |
| --- | --- | --- |
| CrossOver 26.3 `winemac.so` | `macdrv_create_metal_device`, `macdrv_view_create_metal_view`, `macdrv_view_get_metal_layer`, `WineMetalView`, `d3dmetal_client_surface`, `vkCreateMetalSurfaceEXT`, `contentViewMaskLayer` | `VERIFIED` |
| WarpNest `wine-staging-11.21` `winemac.so` | `WM_MACDRV_CREATE_REMOTE_LAYER context_id %u`, `WM_MACDRV_RELEASE_REMOTE_LAYER context_id %u`, `addCALayerHostViewWithContextId:`, `removeCALayerHostView:`, `macdrv_client_surface_acquire_metal_swapchain`, `vkCreateMetalSurfaceEXT` | `VERIFIED` |

### 1.3 `libMoltenVK.dylib` Frameworks (`VERIFIED`)
`otool -L` on CrossOver's `lib64/libMoltenVK.dylib` shows standard Apple public framework linkage:
- `IOSurface.framework`
- `CoreGraphics.framework`
- `AppKit.framework`
- `IOKit.framework`
- `Metal.framework`
- `Foundation.framework`
- `QuartzCore.framework`
- `libc++.1.dylib`, `libSystem.B.dylib`, `libobjc.A.dylib`

## 2. Unresolved Questions (`BLOCKED` pending Ghidra/REA or CrossOver Source Tarball)

1. Exact internal implementation of `d3dmetal_client_surface` inside CrossOver 26.3 `winemac.so` (unavailable without FOSS source tarball diff or Ghidra).
2. Whether CodeWeavers' `msync.c` in CrossOver 26.3 differs from upstream Wine 11.x `ntsync`/inproc sync semantics for Steam's multi-process IPC locks (`INFERRED` yes, because macOS lacks Linux `/dev/ntsync`).
