# Engine Implementation Plan (Project Chimera — Phase 6)

**Objective:** Evolve WarpNest's open-source compatibility engine on a dedicated branch without copying any proprietary CrossOver or Apple GPTK binaries.

---

## Phase A — Safe Registry & UX Parity (Low Risk, No Custom Wine Build Required)
1. **Mac Driver & Systray Defaults (`VERIFIED` safe)**:
   - Extend `SteamRecoveryManager.applyPerExecutableSteamUIOverrides` (or `BottleManager`) to optionally write reversible `user.reg` entries:
     - `[Software\Wine\Mac Driver] "AllowSetGamma"=dword:00000000`
     - `[Software\Wine\Systray] "Hidden"=dword:00000001`
     - `[Software\Wine\Direct3D] "cb_access_map_w"=dword:00000001`
2. **Observability Cleanup**:
   - Replace silent `try?` in `SteamCEFCompatibilityManager.inspectFlagForwarding` and `SteamRecoveryManager.repairBottle` with structured error/warning reporting.

## Phase B — Open-Source MSync & Wine Runtime Evolution (Medium Risk)
1. **CodeWeavers FOSS Source Ingestion (`VERIFIED` upstream URL)**:
   - Fetch official CrossOver 26.x open-source Wine tarball from `https://www.codeweavers.com/crossover/source`.
   - Extract the clean LGPL-2.1 `msync.c` (`WINEMSYNC`) patchset and rebase/verify against upstream Wine 11.x or build a clean Runtime V2 tarball pinned by SHA-256 in `runtimes/manifest.json`.
2. **Policy Engine Allowlist Update**:
   - Update `WarpFixPolicyEngine.allowedEnvKeys` to include `WINEMSYNC` (gated on runtime capability check in `RuntimeVerifier` so unsupported runtimes don't warn).

## Phase C — DXMT + DXVK Graphics Pipeline Hardening
1. **Verify `winemetal.so` ABI Pairing**:
   - Ensure `DXMT` deployment in `GraphicsBackendManager` validates both PE DLLs (`d3d11.dll`, `dxgi.dll`, `d3d10core.dll`, `winemetal.dll`) and `x86_64-unix/winemetal.so` against the installed Wine engine ABI.
2. **Real Frame-Time Instrumentation**:
   - Wire `DXVK_HUD` / `DXMT` frame-time CSV or Metal HUD telemetry into `BenchmarkLaboratory.runBenchmark` so `FrameTimeMetrics` captures genuine `p50`/`p95`/`p99` on M5.

## Phase D — Future Rosetta-Independent Research (`EXPERIMENTAL` / `UNVERIFIED`)
- Keep all ARM64/WoW64/FEX/QEMU experiments isolated in a separate research branch (`AGENTS.md` #1, #11), never mixed into stable `fix/phoenix-recovery` or release builds.
