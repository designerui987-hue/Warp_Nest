# Operation Phoenix Recovery — Deep Code Audit

**Branch**: `fix/phoenix-recovery`  
**Audit Date**: 2026-11-25  

---

## Independent P0 Findings & Remediations

| ID | Severity | File | Root Cause | Remediation Applied | Status |
|----|----------|------|------------|---------------------|--------|
| **P0-001** | Critical | `SteamCompatibilityProfile.swift`, `SteamIntegration.swift` | `disableCEFSandbox` defaulted to `true` and `-no-cef-sandbox` was injected unconditionally. | Changed default to `false` (`includeNoSandbox = false`) across `compose()`, `defaultAppleSiliconStack()`, and `recommendedSteamArguments()`. | `FIXED` |
| **P0-002** | Critical | `scripts/fetch_runtime.sh`, `runtimes/manifest.json` | Remote runtime tarballs could be installed without SHA-256 verification. | Enforced `--sha256 <hex>` in `fetch_runtime.sh` (unless `--allow-unverified-local` is passed for local dev archives); added `RuntimeManifest.verifyArchive`. | `FIXED` |
| **P0-003** | High | `scripts/fetch_runtime.sh` | Deleted existing runtime (`rm -rf`) before validating replacement archive. | Implemented staged extraction (`*.staging`), behavioral `wine --version` check, backup (`*.backup`), atomic `mv`, and automatic rollback. | `FIXED` |
| **P0-004** | High | `scripts/fetch_runtime.sh` | Automatically stripped `com.apple.quarantine` via `xattr -rd`. | Removed `xattr -rd com.apple.quarantine` completely to respect Gatekeeper. | `FIXED` |
| **P0-005** | High | `WineEngine.swift`, `scripts/fetch_runtime.sh` | `WineEngine.validate()` only checked file existence/permissions, not execution. | Added behavioral `wine --version` check with bounded 8s timeout; removed `|| true` in `fetch_runtime.sh`. | `FIXED` |
| **P0-006** | High | `SteamVerificationLadder.swift`, `scripts/ui_verifier.swift` | Marked graphics/bootstrap/webhelper/library verified from file existence or 394x129 progress dialogs. | Upgraded to 17-step evidence-driven ladder requiring behavioral checks and live session PIDs; restricted `ui_verifier.swift` to `>= 550x350` onscreen windows. | `FIXED` |
| **P0-007** | High | `SteamHealthMonitor.swift` | Window inspection matched any `wine`/`steam` window without session PID scoping. | Added `sessionPIDs: Set<pid_t>?` scoping to `inspectSteamWindows` and `snapshot`. | `FIXED` |
| **P0-008** | Medium | `SteamSessionController.swift` | Applied fonts, `hosts`, and `AppDefaults` before checking if `.officialUnmodified` was requested, using `try?`. | Guarded mutations behind `!isOfficialUnmodified` and propagated errors via `try`. | `FIXED` |
| **P0-009** | High | `SteamProcessSupervisor.swift` | Lock file stored bare PID, risking stale PID reuse. | Replaced with JSON `SessionLockRecord` (`pid`, `executablePath`, `bottlePath`, `startedAtEpoch`) verified via `proc_pidpath`. | `FIXED` |
| **P0-010** | Medium | `ProcessSupervisor.swift` | Timeout state lost in `ExecutionLogRecord` and arguments unredacted. | Propagated `[TIMED OUT]` + `exitCode = -1` and sanitized `arguments` via `BottlePathValidator.sanitizeLog`. | `FIXED` |
| **P0-011** | High | `SteamCEFCompatibilityManager.swift` | Permitted replacing `steamwebhelper.exe` in normal workflows. | Gated `installWebhelperWrapper` behind `experimentalOptIn: Bool = false`. | `FIXED` |
| **P0-012** | Medium | `SteamIntegration.swift`, `WarpCTL/main.swift`, `WarpAppState.swift` | Multiple launch paths existed. | Consolidated CLI, SwiftUI, and `SteamLibraryProvider` launches through `SteamSessionController`. | `FIXED` |
