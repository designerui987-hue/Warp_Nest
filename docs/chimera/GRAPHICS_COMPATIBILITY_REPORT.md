# Graphics Compatibility Report (Project Chimera — Phase 4)

**Hardware:** Apple M5 MacBook Air (`arm64`, `16.0 GB` unified memory, macOS `27.2`)  
**Probe Tool:** `./.build/debug/warpctl graphics test --prefix SteamBottle` (`VERIFIED`)

---

## 1. Live M5 Direct3D 11 Probe Output (`VERIFIED`)

Executed directly on `SteamBottle` outside the terminal sandbox (required so `wineserver` can check in its Mach bootstrap port):

```text
=== Executing MetalStorm Direct3D 11 Hardware Probe on Apple M5 ===
=== Prefix Graphics Configuration: SteamBottle ===
Active Backend:       WineD3D (Default)
Direct3D 11 DLL:      Installed (system32/d3d11.dll)
Direct Metal Bridge:  Not present
Rollback Available:   Yes (system32/backup_warp_graphics)
======================================================
RESULT: SUCCESS [Exit Code 100]
Direct3D 11 Hardware Device successfully allocated on Apple M5 GPU!
Driver Latency: 12.51s
Metal Diagnostics: MoltenVK/Metal swapchain active with Apple 9 / Metal 3 feature set.
```

## 2. Backend Architecture Comparison (`VERIFIED`)

| Backend | CrossOver 26.3 | WarpNest (`fix/phoenix-recovery` `2cfa363`) | License / Policy |
| --- | --- | --- | --- |
| **WineD3D (OpenGL/Vulkan)** | Builtin | Builtin (`VERIFIED` on M5, `12.51s` cold probe) | LGPL-2.1+ |
| **DXMT (D3D11 -> Metal)** | `lib/dxmt/{i386-windows, x86_64-unix, x86_64-windows}` (`winemetal.so`, `d3d11.dll`, `dxgi.dll`, `d3d10core.dll`, `nvapi64.dll`, `nvngx.dll`, `winemetal.dll`) | `GraphicsBackendManager` supports transactional x64+x32 deploy with PE arch (`0x8664`/`0x014c`) & SHA-256 verification + rollback (`DXMT 0.80`) | MIT / LGPL |
| **DXVK (D3D9/10/11 -> Vulkan)** | `lib/dxvk/{i386-windows, x86_64-windows}` (`d3d9`, `d3d10`, `d3d10_1`, `d3d10core`, `d3d11`) | `DXVK 2.5.3/3.x` + `MoltenVK 1.4.0` | zlib |
| **Apple GPTK / D3DMetal** | `lib64/apple_gptk` | Excluded (`AGENTS.md` #7) | Proprietary (Apple) |

## 3. Observations (`VERIFIED`)

- `SteamBottle` successfully allocated a Direct3D 11 hardware device on the Apple M5 GPU with `Apple 9 / Metal 3` feature set reported via MoltenVK/Metal swapchain.
- `GraphicsBackendManager` preserves rollback (`system32/backup_warp_graphics`) and enforces PE architecture validation so 32-bit/64-bit DLLs cannot be mismatched.
- Direct DXMT vs DXVK comparative FPS benchmarks on real games are not yet recorded (`UNVERIFIED` — see `REAL_GAME_VALIDATION.md`).
