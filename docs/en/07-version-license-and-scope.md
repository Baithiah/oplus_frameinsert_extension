# 07 - Version, License, and Scope

## Release metadata

| Item | Value |
|---|---|
| Documentation cutoff | 2026-12-26 23:59:59 CST (UTC+8) |
| Code freeze | 2026-12-28; implementation and regression only |
| Archive generated | 2026-12-28 19:52:31 CST (UTC+8) |
| Module | `oplus_frameinsert_extension` |
| Version | `1.0 Beta`, code 100 |
| Author | Baithiah |

This repository archives one version; historical iterations are not the
source of truth for the current implementation.

No built ZIP is committed or attached to the Release. Run `sh build.sh` locally
to generate the flashable package when needed.

## License

The project is licensed under GPL-3.0; see the root `LICENSE`. The OEM config
samples are included as reference and backup baselines. `comb-scan` is built
from `comb-scan.rs`; retain the source and build script when distributing the
binary.

## Scope and limitations

- A reboot is required because the early bind mount must be visible before
  Zygote reads the configuration.
- Complete configuration does not guarantee rendered interpolated frames.
  Hardware, drivers, game limits, COSA decisions, and thermal controls remain
  outside the module's control.
- Statements about cloud refresh, version selection, and block fallback are
  inferences from configuration structure and diagnostics, not from
  decompiled COSA code.
- The exact causal step has not been isolated with a complete ablation study;
  conclusions rely on the documented comparison cases.

## Method

Use only observed facts and cite their source. Mark inferences. When a change
fails, compare the smallest cases and change one variable at a time. Do not
add new actions that mutate persistent `/data` state.
