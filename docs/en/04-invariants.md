# 04 - Invariants: Read Before Changing Code

> Content cutoff: 2026-12-26. The detailed Chinese chapter records the full
> rationale and historical incidents.

## Configuration generation

- Preserve the five-stage patch order:
  `patch_graphic_enhancement.awk`, conditional `patch_qcom.awk`,
  `patch_game_manager.awk`, the graphic and manager passes of
  `patch_ig_legacy.awk`, then `patch_gameeco_features.awk`.
- Keep 1.0 and 2.0 data isolated. `resv1` is for 2.0 packages only.
- Keep the `2099010101` version behavior and the protection that avoids
  blindly overwriting `/data` copies.
- Keep device-adaptive keys and templates; do not replace them with
  hard-coded device-specific finished configs.
- Derive available keys and FPS tiers from the device's OEM inputs.
- Preserve the indentation-aware FPS expansion and the six capability bits.

## Mounting and persistent state

- `post-fs-data.sh` must remain an early, minimal mount step: no sleep,
  `setprop`, or loops.
- Preserve mount ordering, `chcon --reference`, and duplicate-mount cleanup.
- Stop the games/COSA processes and wait for exit before changing shared
  preferences. Do not force-stop again after writing; a process can otherwise
  write stale in-memory values back.
- Cloud cleanup must remove only entries appended by this module. Do not clear
  OEM entries or modify the SQLite database.

## Backups and recovery

- First-install OEM backup is mandatory and must not be overwritten.
- Keep the persistent backup outside the module directory.
- Restore and uninstall scripts must remain self-contained so they still work
  after module files have been removed.
- Keep all generated-state cleanup and all install-time validation assertions.

## Package list and WebUI

- `common/packages.txt` is the package-name source of truth. New entries are
  prepended after comments; the WebUI relies on this ordering.
- Keep marker-based directory resolution and reject install-time
  `modules_update` paths.
- Do not move static package, diagnostic, language, or chain-report reads back
  to synchronous root commands.
- Preserve background execution, static completion signals, responsive
  loading behavior, and the WebUI navigation history guard.
- Keep all 256 language keys aligned across both dictionaries, static WebUI
  dictionaries, fallback values, and HTML attributes. **Do not replace the
  Chinese dictionary with English.**

## Reproducibility

The Rust scanner and binary must match. Keep awk fallbacks and run differential
tests after changing scanner logic. The build target is static
`aarch64-unknown-linux-musl`.

Allowed routine changes include package-list entries, documented independent
switches, synchronized UI wording, and documentation. Run the full checks in
chapter 06 after code changes; do not add new `/data` persistence mutations.
