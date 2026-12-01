# Real Game & Runtime Validation Matrix (Project Chimera — Phase 4/8)

**Host:** Apple M5 MacBook Air (`arm64`, macOS `27.2`, `16.0 GB` RAM)  
**WarpNest Commit:** `fix/phoenix-recovery` (`2cfa363`)

---

| Check / Workload | Environment | Outcome | Status Label | Evidence / Notes |
| --- | --- | --- | --- | --- |
| **Swift Unit & Integration Suite (`swift test`)** | WarpNest `fix/phoenix-recovery` (`2cfa363`) | `36/36` tests passed in `9` suites | `VERIFIED` | Re-verified in final step before Chimera branch commit. |
| **MetalStorm D3D11 Hardware Probe (`warpctl graphics test --prefix SteamBottle`)** | `wine-staging-11.21`, WineD3D (Default), Apple M5 | Exit Code `100` (`SUCCESS`), `12.51s`, `Apple 9 / Metal 3` feature set | `VERIFIED` | Requires execution outside terminal sandbox so `wineserver` can register Mach port. |
| **Steam Client Interactive Login & CEF Rendering** | `SteamBottle` | Pending interactive user login / visual verification | `UNVERIFIED` | Requires user credentials; never automated or fabricated. |
| **DXMT vs. DXVK Real-Game FPS Benchmark** | Real Windows Steam game on M5 | Not yet executed | `UNVERIFIED` | No real game workload run during this read-only Chimera investigation; `BenchmarkLaboratory` will record real `p50`/`p95`/`p99` once executed. |
| **REA MCP / Ghidra Deep Disassembly** | Host toolchain | `rea not found`, `ghidra not found` | `BLOCKED` | Native `otool`/`nm`/`strings`/`codesign` used instead. |
