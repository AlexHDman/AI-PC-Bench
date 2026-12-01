# AI PC Bench GUI 0.2 checkpoint

2026-12-01. Stage: implementation / visual acceptance pending. Development: active for the authorized GUI task. Environment: Codex on Windows; background execution.

- Branch: `codex/gui-reference`, based on `origin/main` at `3b76b2c`. Main worktree and all pre-existing owner changes were preserved. README and profile were not changed.
- Existing WPF renderer retained. User-supplied 1536 × 1024 reference used; processor and tower resources are literal crops. All telemetry, controls, stages and log are live controls.
- `START.bat` starts the GUI; `START.bat --cli` preserves console execution. Existing CPU/RAM/Storage engines and JSON/CSV/HTML builders retained. GUI receives an optional local JSONL event stream from the launcher. Percent/ETA remain unknown during execution; the moving highlight is indeterminate activity. NPU discovery is informational; no GPU/AI test is claimed.
- Version is 0.2 in GUI, configuration and reports. Previous 0.1.2 source/application remains in the original worktree.
- Tests: PowerShell parser and `git diff --check` passed. PSScriptAnalyzer is not installed; no analyzer lint PASS is claimed. Real engine integration passed: seven start events, seven finish events, final event, CPU/RAM/Storage completed, JSON/CSV/HTML created and validated. Storage temporary file deleted by the existing engine.
- Final real run: success, zero errors, two warnings (preflight CPU load 22%, Get-PhysicalDisk fallback). CPU score 8416275.5; RAM 17131.59 MB/s; storage write/read 1421.94 / 2616.62 MB/s. These are observations, not a controlled performance comparison.
- OFFSCREEN QA: running/completed renders at 96/120/144 render DPI (100/125/150%). Right percentage and bottom journal remain visible. Local evidence: `temp/gui-qa/running-*.png`, `completed-*.png`, JSONL under `temp`, outputs under `results` and `reports`. No machine reports or screenshots are included in Git.
- LIVE GUI GATE: NOT VERIFIED. Ordinary START.bat launched WPF processes, but computer-use enumeration could not access their windows. Test windows were closed. Physical monitor DPI switching, real button clicks, default-browser report opening and owner visual acceptance remain unverified. Render DPI is not a Windows display-settings test.
- Next: owner visual acceptance of the two supplied renderer captures and a subsequent accessible LIVE GUI gate. No merge, main push, tag or release is part of this delivery.
