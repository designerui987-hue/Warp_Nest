# License & Redistribution Compliance Matrix (Project Chimera — Phase 7)

**Governing Policy:** `AGENTS.md` Principles #2, #3, #5, #7.

---

| Component | Source / Origin | License | Allowed in WarpNest? | Notes & Evidence (`VERIFIED`) |
| --- | --- | --- | --- | --- |
| **Upstream Wine / Wine-Staging** | `winehq.org` | LGPL-2.1+ | **YES** | WarpNest pins `wine-staging-11.21` via SHA-256 in `runtimes/manifest.json`. |
| **CodeWeavers CrossOver FOSS Wine** | `codeweavers.com/crossover/source` | LGPL-2.1+ | **YES** (source/build compliance required) | Must provide corresponding LGPL source/offers if redistributed. |
| **DXMT (`d3d11`, `dxgi`, `winemetal`)** | `github.com/3Shain/dxmt` | MIT / LGPL | **YES** | Open-source D3D11-over-Metal. |
| **DXVK (`d3d9`, `d3d10`, `d3d11`)** | `github.com/doitsujin/dxvk` | zlib/libpng | **YES** | Open-source D3D-over-Vulkan. |
| **MoltenVK (`libMoltenVK.dylib`)** | `github.com/KhronosGroup/MoltenVK` | Apache-2.0 | **YES** | Open-source Vulkan-over-Metal. |
| **GStreamer** | `gstreamer.freedesktop.org` | LGPL-2.0+ | **YES** | Multimedia decoding framework. |
| **Sparkle / bsdiff / PFMoveApplication / Python** | Listed in `CrossOver.app/Contents/Resources/ThirdPartyLicenses.txt` | MIT / BSD-2-Clause / Public Domain / PSF | **YES** (if attribution preserved) | Observed in `ThirdPartyLicenses.txt`. |
| **Apple GPTK / `D3DMetal.framework` (`lib64/apple_gptk`)** | Apple Inc. (bundled in CrossOver 26.3) | Proprietary (Non-Redistributable) | **NO — FORBIDDEN** | `AGENTS.md` #7: Never copy or redistribute `apple_gptk` / `D3DMetal.framework`. |
| **CrossOver GUI, Python Scripts, Activation / Licensing** | CodeWeavers Inc. | Proprietary | **NO — FORBIDDEN** | Never copy, decompile for circumvention, or bypass CrossOver trial/activation. |
