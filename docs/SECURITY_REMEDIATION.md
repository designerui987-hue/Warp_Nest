# Security Remediation Summary — Operation Phoenix Recovery

**Branch**: `fix/phoenix-recovery`  
**Date**: 2026-11-25  

1. **P0-001 (Safe CEF Defaults)**: Chromium sandbox stays enabled (`disableCEFSandbox = false`, `includeNoSandbox = false`) by default across `SteamCompatibilityProfile` and `SteamIntegration`.
2. **P0-002 / P0-003 / P0-004 (Supply-Chain & Quarantine)**: `scripts/fetch_runtime.sh` now requires `--sha256` for remote archives, validates tar paths against `..` and leading `/`, stages and runs behavioral `wine --version` checks before atomic swap with rollback, and no longer strips `com.apple.quarantine`.
3. **P0-007 / P0-009 / P0-010 (Process & Window Ownership)**: `SteamProcessSupervisor` uses JSON `SessionLockRecord` + `proc_pidpath` identity checks; `SteamHealthMonitor` supports `sessionPIDs` scoping; `ProcessSupervisor` propagates `[TIMED OUT]` and redacts `arguments`.
4. **P0-011 (Webhelper Integrity)**: `SteamCEFCompatibilityManager.installWebhelperWrapper` is gated behind `experimentalOptIn: Bool = false`.
5. **Remaining Risks**: `WarpNest.app` is ad-hoc signed locally; `runtimes/manifest.json` still needs pinned `sha256` hashes before public release; Wine prefixes are not kernel security sandboxes.
