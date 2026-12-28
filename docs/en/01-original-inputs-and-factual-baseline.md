# 01 - Original Inputs and Factual Baseline

> Content cutoff: 2026-12-26. Facts in this chapter are based on reported
> observations, supplied files, workspace source, or diagnostic snapshots.
> Inferences are identified separately.

## OEM configuration inputs

The three relevant files are taken from the target device at install time:

| File | Recorded baseline |
|---|---|
| `sys_game_manager_config.json` | 34,468 bytes; `version` and `frameQuality.version` are `2025102302`; static `resv1` is empty |
| `sys_graphic_enhancement_config.json` | 45,574 bytes; version `2026030301` |
| `oplus.product.features_gameeco_unique.xml` | Game capability declarations |

Device paths:

```text
/my_product/etc/extension/sys_game_manager_config.json
/my_product/etc/extension/sys_graphic_enhancement_config.json
/my_product/etc/permissions/oplus.product.features_gameeco_unique.xml
```

The module derives outputs from the device's own files. The samples in
`original/factory/`, when present, are reference and backup baselines, not
injection sources.

## Device snapshot

The 2026-12-26 snapshot records a OnePlus PJZ110 running ColorOS 17,
`/dev/oplus_sync` present, COSA able to see the mount, and entries in the
`db_game_database-wal` database for the tested games.

## Verified behavior

- The only recorded successful device path used the v9.5 configuration layer
  while preserving healthy `/data` state. Later failures were attributed to
  persistent `/data` state being damaged by global actions, not to different
  configuration output.
- The user reported that restoring state with the OEM repair package returned
  v9.5 to normal operation. No manual developer-option changes were reported.
- The `com.netease.nshm` success case is used as the slot-shape baseline:
  corresponding entries were added to both configuration files without
  changing the capability XML, adding hooks, or building a global package
  union.
- The OEM static `resv1` was empty; the patched `resv1` contains only packages
  from the configured list.

## Reproduction essentials

1. Classify each package as OFRC 1.0 or 2.0 using the OEM configuration.
2. Populate all corresponding slots in both configuration files and keep
   `/data` registrations, cloud-control state, and capability caches aligned.
3. Do not add further actions that mutate persistent `/data` state.

The original Chinese chapter contains the detailed slot counts, historical
corrections, and extraction-tool paths.
