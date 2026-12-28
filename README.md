# COMB OPlus Frame Insertion Module

[English](README.md) | [简体中文](README.zh.md)

> Documentation cutoff: 2026-12-26 23:59:59 CST (UTC+8)
> Archive generated: 2026-12-28 19:52:31 CST (UTC+8)

This repository provides a package-list-driven module that adds Game Assistant
frame-insertion configuration for compatible OPlus devices. It derives and
patches the three system configuration files from the target device's own
`/my_product` partition; it does not ship device-specific finished configs.

| Property | Value |
|---|---|
| Module ID | `oplus_frameinsert_extension` |
| Version | `1.0 Beta` (`versionCode=100`) |
| Author | Baithiah |
| License | GPL-3.0; see [LICENSE](LICENSE) |
| Build | `sh build.sh` |

## What this repository contains

- `module/`: complete flashable-module source.
- `original/`: source baselines, read-only extraction and recovery tools.
- `docs/`: detailed Chinese documentation and its English companion edition
  under [`docs/en/`](docs/en/).

Built ZIP archives are not committed or attached to the Release. Run
[`sh build.sh`](build.sh) to generate one locally when needed.
The module's Chinese and English UI dictionaries remain separate and are used
by its install-time language selection; neither language is replaced.

## Quick start

```sh
# Build the flashable ZIP (the ZIP root is the module root).
sh build.sh
```

Flash the module, reboot once, then open its WebUI from the module manager.
Add a package and apply the change, then reboot again for the mounted
configuration to be read before Zygote starts.

Optionally rebuild the Rust scanner:

```sh
rustup target add aarch64-unknown-linux-musl
sh module/common/build_comb_scan.sh
```

The scanner falls back to the awk implementation when the binary is absent or
cannot run on the device.

## Design and operational limits

Packages are assigned to isolated OFRC 2.0 or 1.0 chains. A 1.0 package must
never be added to 2.0 lists, `resv1`, or the cloud-control list. The installer
backs up the OEM configuration on first install, validates generated files,
mounts them before COSA reads them, and restores the original files on
uninstall.

**A reboot is required for changes to take effect.** Correct configuration
does not guarantee that every game will render interpolated frames: hardware,
drivers, game frame-rate limits, COSA decisions, and thermal controls remain
outside the module's control.

## Documentation

Start with the [English documentation index](docs/en/README.md), or read the
original Chinese chapters in `docs/`. The detailed English chapter files are
paired with those Chinese originals. The module's runtime UI dictionaries and
language-selection behavior are intentionally unchanged.
