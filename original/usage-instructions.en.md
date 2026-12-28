# Usage Instructions: Read-Only Extraction and Recovery

This is the English companion to `使用说明.txt`. It covers the extraction
utility and the matching OEM recovery scripts.

## Files

- `extract-frame-insert-config.sh` (alias of `提取插帧配置.sh`): read-only
  extractor for the `my_product` partition.
- `repair.sh`: recovery script that restores the three OEM files from
  `factory/`.
- `lib/`: awk helpers used by `repair.sh`.
- `factory/`: OEM reference files; a factory-state extraction refreshes them.
- `oem_repair_pack/` and `插帧配置提取工具/`: historical copies of the recovery
  pack and an alternate read-only extraction tool.

## Extract

```sh
su -c 'sh extract-frame-insert-config.sh'
```

By default, output is written beside the script:

- `factory/`: three flat OEM files consumed by the recovery script;
- `my_product/etc/extension/`: JSON configs and related tables;
- `my_product/etc/permissions/`: game capability XML files;
- `data/`, `module/`, `diag.txt`, and a file manifest;
- optionally, a ZIP containing this run's output.

The extractor only reads and copies data. It does not unmount filesystems,
force-stop processes, clear app data, change mounts, or write system `/data`.
It removes only its own previous output and does not overwrite the recovery
scripts or library files.

If the module is active, the visible `my_product` files may be patched. In
that case the extractor does not update `factory/`. Disable the module, reboot
to factory state, then run extraction again before using recovery.

Optional variables: `FI_ROOT` selects an unpacked ROM image; `FI_OUT` selects
an output directory. The default output is the script's directory.

## Restore

```sh
su -c 'sh repair.sh'
```

The recovery script restores the three OEM files, removes only module-added
cloud entries, clears cloned state and the capability cache, and restarts the
COSA service. It does not clear app data or databases and does not force-stop
again after writing preferences.

After recovery, reboot into factory state, connect to the network, launch a
game that the OEM system supports, and allow one or two minutes for cloud
state and the COSA database to repopulate. Enable the module only after
factory frame insertion works again.

For another device, the extractor normally reads that device's own
`/my_product`; use `FI_ROOT` to read an unpacked ROM image instead.
