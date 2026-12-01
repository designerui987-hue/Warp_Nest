# WarpNest Gap Analysis (Project Chimera — Phase 5)

**Audited Codebase:** `/Volumes/Personal/WarpNest` (branch `fix/phoenix-recovery`, commit `2cfa363`, `36/36` Swift tests passing)  
**Comparison Baseline:** CrossOver `26.3` (`wine-11.0-8726-g2e2f5fca349`)

---

## 1. Architectural Strengths Already Verified (`VERIFIED`)

- **Protocol-Based Engine Abstraction**: `WineEngine` implements `CompatibilityEngineProtocol` (`Sources/WarpCore/WarpEngine/WineEngine.swift`), keeping the Wine backend replaceable (`AGENTS.md` #9).
- **Deadlock-Free Process Supervision**: `SteamProcessSupervisor` (`Sources/WarpCore/WarpIntegrations/SteamBridge/SteamProcessSupervisor.swift`) drains `stdout`/`stderr` concurrently via `readabilityHandler` and tracks bottle-scoped PIDs without global `pkill`/`killall`.
- **Policy-Gated Repair**: `WarpFixPolicyEngine` (`Sources/WarpCore/WarpFix/WarpFixPolicyEngine.swift`) enforces strict allowlists for `HKCU\Software\Wine\`, DLL override modes, and environment variables, rejecting shell syntax and anti-cheat bypass keywords.
- **Transactional Graphics Deployment**: `GraphicsBackendManager` (`Sources/WarpCore/WarpGraphics/GraphicsBackendManager.swift`) validates PE machine headers (`0x8664`/`0x014c`), checks SHA-256, and preserves `backup_warp_graphics` rollback.
- **Honest Benchmarking**: `BenchmarkLaboratory` (`Sources/WarpCore/WarpBoost/BenchmarkLaboratory.swift`) computes `p50`/`p95`/`p99` and returns `nil` when instrumentation is absent rather than fabricating FPS.

## 2. Gaps vs. CrossOver 26.3 (`VERIFIED`)

| Gap ID | Area | Observed Difference | Risk / Impact |
| --- | --- | --- | --- |
| **GAP-01** | **Mach-Semaphore Sync (`WINEMSYNC`)** | CrossOver `ntdll.so` ships `msync.c` (`WINEMSYNC=1`); WarpNest `wine-staging-11.21` lacks `WINEMSYNC` / `WINEESYNC`. | Higher wineserver IPC overhead in multi-threaded games and Steam CEF workers. |
| **GAP-02** | **Wine Mac Driver & Registry Defaults** | CrossOver sets `AllowSetGamma=0`, `Systray\Hidden=1`, `Direct3D\cb_access_map_w=1` in `user.reg`. WarpNest `SteamRecoveryManager` only sets `AppDefaults\*\DllOverrides`. | Potential full-screen gamma flicker and visible Wine systray icon. |
| **GAP-03** | **Policy Engine Env Allowlist** | `WarpFixPolicyEngine.allowedEnvKeys` currently allows `WINEDLLOVERRIDES`, `DXVK_LOG_LEVEL`, `DXMT_LOG_LEVEL`, `WINEDEBUG`, `MVK_CONFIG_LOG_LEVEL` — excludes `WINEMSYNC`, `WINEESYNC`, `DXMT_CONFIG`. | Blocks future policy-driven sync/DXMT tuning until explicitly added. |
| **GAP-04** | **DXMT Unix Bridge (`winemetal.so`)** | CrossOver ships `lib/dxmt/x86_64-unix/winemetal.so` paired with `x86_64-windows/winemetal.dll`. WarpNest `RuntimeVerifier` checks `winemetal.so`, which must be matched to the active Wine ABI. | DXMT requires ABI-matched `winemetal.so` in the engine or backend bundle. |
| **GAP-05** | **Silent `try?` in Non-Critical Paths** | `SteamCEFCompatibilityManager.swift:40` (`try? String(contentsOf:)`) and `SteamRecoveryManager.swift:56` (`try? fileManager.contentsOfDirectory`) swallow read errors silently. | Minor observability gap during troubleshooting. |
| **GAP-06** | **Ghidra / REA Toolchain Absence** | Neither `rea` nor `ghidra` is installed on the host. | Static disassembly of undocumented Mach-O internals is `BLOCKED` until installed. |
