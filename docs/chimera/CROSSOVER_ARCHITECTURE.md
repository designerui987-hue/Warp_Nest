# CrossOver Architecture Report (Project Chimera — Phase 1)

**Target Host:** Apple M5 MacBook Air (`arm64`, macOS `27.2`, Build `26B123`, `16.0 GB` RAM)  
**Target Bundle:** `/Applications/CrossOver.app` (`com.codeweavers.CrossOver`, version `26.3`, build `26.3.0.39832`)  
**Inspection Mode:** Read-only inspection via `plutil`, `file`, `otool`, `nm`, `strings`, `codesign`, `ls`.

---

## 1. Bundle & Binary Architecture (`VERIFIED`)

| Component | Path (under `/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/`) | Format / Architecture | Notes |
| --- | --- | --- | --- |
| Main App | `../../MacOS/CrossOver` | macOS App (`LSMinimumSystemVersion: 10.15`) | GUI, Python runtime, Sparkle updater |
| Wine Wrapper | `bin/wine` | Perl script | Dispatches to `wineloader` / bottle environment |
| Wine Loader | `bin/wineloader` (resolves to `CrossOver-Hosted Application/wineloader`) | `Mach-O 64-bit x86_64` | Links `/usr/lib/libSystem.B.dylib`; executes under Rosetta 2 |
| Wine Server | `bin/wineserver` | `Mach-O 64-bit x86_64` | Bottle-scoped IPC/object server |
| Wine Version | `wineloader --version` | `wine-11.0-8726-g2e2f5fca349` | CodeWeavers CrossOver 26.3 fork |
| Arch Directories | `lib/wine/{i386-windows, x86_64-unix, x86_64-windows}` | PE32 / Mach-O x86_64 / PE32+ | Standard Wine WoW64 layout |
| MoltenVK | `lib64/libMoltenVK.dylib` | `Mach-O 64-bit x86_64` | Links `IOSurface`, `Metal`, `QuartzCore`, `AppKit`, `IOKit`, `CoreGraphics` |
| GStreamer | `lib64/gstreamer-1.0` | x86_64 multimedia plugins | Media Foundation / video decoding backend |

## 2. Graphics Translation & Proprietary Boundaries (`VERIFIED`)

CrossOver 26.3 ships four distinct graphics layers under `Contents/SharedSupport/CrossOver/`:
1. **DXMT (`lib/dxmt/`)**:
   - `x86_64-unix/winemetal.so`
   - `x86_64-windows/`: `d3d10core.dll`, `d3d11.dll`, `dxgi.dll`, `nvapi64.dll`, `nvngx.dll`, `winemetal.dll`
   - `i386-windows/`: 32-bit equivalents.
   - **Boundary:** Open-source MIT/LGPL-compatible D3D11-over-Metal translation.
2. **DXVK (`lib/dxvk/`)**:
   - `x86_64-windows/` & `i386-windows/`: `d3d9.dll`, `d3d10.dll`, `d3d10_1.dll`, `d3d10core.dll`, `d3d11.dll`
   - **Boundary:** Open-source zlib-licensed D3D9/10/11-over-Vulkan (backed by `libMoltenVK.dylib`).
3. **WineMac Driver (`lib/wine/x86_64-unix/winemac.so`)**:
   - Links `AppKit`, `Carbon`, `CoreVideo`, `Metal`, `OpenGL`, `QuartzCore`, `Security`.
   - Exports `___wine_unix_call_funcs`, `___wine_unix_call_wow64_funcs`, `_macdrv_functions`.
4. **Apple GPTK / D3DMetal (`lib64/apple_gptk/{external, wine}`)**:
   - **Boundary:** **PROPRIETARY (`DO NOT COPY`)**. Subject to Apple Game Porting Toolkit non-redistribution license. WarpNest must never bundle or redistribute `apple_gptk` / `D3DMetal.framework`.

## 3. Synchronization & Rosetta Integration (`VERIFIED`)

- **MSync (`WINEMSYNC`)**: `strings` on `lib/wine/x86_64-unix/ntdll.so` confirms `WINEMSYNC`, `msync.c`, `msync_init`, `msync_wait_objs`, `msync_close`, and `Server is running with WINEMSYNC but this process is not...`. CrossOver bottles enable `"WINEMSYNC" = "1"` in `cxbottle.conf`.
- **Rosetta 2**: All Wine host binaries (`wineloader`, `wineserver`, `libMoltenVK.dylib`, `.so` unix libs) are `x86_64` Mach-O, executing under macOS Rosetta 2 translation on Apple Silicon (`arm64`).
- **Entitlements**: `codesign -d --entitlements :-` on `CrossOver.app` and `wineloader` reports an invalid/empty entitlements blob under standard inspection (`warning: binary contains an invalid entitlements blob`). No special private macOS entitlements are relied upon for user-space Wine execution (`INFERRED`).
