# 05 - File Inventory

> Content cutoff: 2026-12-26. This English inventory highlights ownership and
> dependencies; see the Chinese chapter for the full item-by-item table.

## Repository root

- `build.sh`: produces the flashable ZIP.
- `README.md`, `README.zh.md`: English and Chinese repository entry points.
- `LICENSE`, `VERSION`, `TIMESTAMP.md`: legal and release metadata.
- `module/`: 71-file flashable module source.
- `original/`: extraction, reference, and recovery materials.
- `docs/`: detailed Chinese chapters and English companion chapters.
- `dist/`: ignored local build output; no packaged archive is committed.

## Module files

### Top-level scripts

`customize.sh` installs and validates the module; `post-fs-data.sh` mounts
before Zygote; `service.sh` performs boot-time reconciliation; `action.sh`
handles the manager's Action button; and `uninstall.sh` restores OEM state.

### `module/common/`

- Package list and chain logic: `packages.txt`, `resolve_packages.sh`,
  `detect_chain.awk`, `pkg_edit.sh`, `autofill.sh`, and `derive_keys.*`.
- Configuration generation: `adapt.awk`, templates, `patch_*.awk`,
  `patch_resv1.awk`, `expand_fps_all.awk`, and their input switches.
- Auditing: `verify.sh`, `check_slots.awk`, `scan_*.sh`, `comb-scan.rs`,
  `comb-scan`, and `build_comb_scan.sh`.
- Lifecycle and `/data`: `apply.sh`, `backup_oem.sh`, `restore.sh`,
  `mount_all.sh`, `cloud_inject.sh`, and `async_run.sh`.
- Language: `i18n.sh`, `set_lang.sh`, `msg.sh`, `lang.zh.js`,
  `lang.en.js`, `README.zh.txt`, and `README.en.txt`.

### `module/webroot/`

`index.html`, `style.css`, and `app.js` implement the UI. `config.json`
declares the manager integration. `i18n.js` and `lang.*.js` carry the selected
dictionary. `packages.js` and `diag.js` are generated static snapshots; do not
edit them by hand.

## Generated files

Runtime config files, backup directories, chain reports, derived-key files,
language markers, job signals, and scanner temporary files are created during
installation or operation and are not source inputs.
