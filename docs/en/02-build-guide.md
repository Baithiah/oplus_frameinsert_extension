# 02 - Build and Reproduction Guide

> Content cutoff: 2026-12-26. This is a practical summary of the Chinese
> reproduction chapter; preserve its ordering and assertions when changing
> the implementation.

## Prerequisites

- A rooted compatible OPlus device managed by KernelSU, APatch, Magisk, or a
  compatible manager.
- `/dev/oplus_sync`.
- `sh`, `awk` (BusyBox awk is preferred), `grep`, `sed`, `mount`, and `chcon`.
- Optionally, Rust and the `aarch64-unknown-linux-musl` target to rebuild
  `comb-scan`.

The checked-in OEM samples are references only. Build from the target device's
own `/my_product` files.

## Read-only extraction

```sh
su -c 'sh original/extract-frame-insert-config.sh'
# Optional: extract from an unpacked ROM image.
su -c 'FI_ROOT=/path/to/unpacked/rom sh original/extract-frame-insert-config.sh'
```

The extractor writes a timestamped dump. It must not unmount filesystems,
force-stop processes, clear app data, change mounts, or write `/data`.
Disable the module and reboot before extracting a factory-state baseline.

## Build workflow

`customize.sh` has an ordered install pipeline:

1. Detect awk and verify every required input, script, dictionary, and binary.
2. Select the install language; copy and read back the matching static
   dictionary, module description, and WebUI title.
3. Expose OEM files and create the working output tree.
4. Back up OEM files and `/data` reference state on first install. Never skip
   or overwrite the first persistent backup.
5. Merge pending packages, derive keys from the OEM configuration, autofill
   eligible 2.0 entries, and resolve each package's chain.
6. Adapt the configuration to the target device's available keys and templates.
7. Apply the fixed five-stage injection sequence, then fill official `resv1`
   entries and source-FPS tiers.
8. Run structural, version, slot, and chain-isolation assertions.
9. Set permissions and labels, bind-mount the three outputs, converge
   `/data` registrations, refresh static WebUI resources, and report status.

Do not reorder these stages. Details of every script and assertion are in the
Chinese `02_从零制作指南.md`.

## Build and test the package

```sh
sh build.sh
unzip -t dist/COMB-欧加真插帧模块_1.0Beta.zip
```

The ZIP root is the module root. The optional scanner can be built with:

```sh
rustup target add aarch64-unknown-linux-musl
sh module/common/build_comb_scan.sh
```

The Rust and awk paths must produce byte-identical configuration output.
