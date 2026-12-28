# 06 - Validation and Troubleshooting

> Content cutoff: 2026-12-26. Run the Chinese chapter's complete regression
> checklist for release; this translation summarizes its required coverage.

## Static checks

```sh
node --check module/webroot/app.js
sh -n module/customize.sh module/action.sh module/service.sh \
  module/post-fs-data.sh module/uninstall.sh
for f in module/common/*.sh; do sh -n "$f"; done
python3 -c "import json; json.load(open('module/webroot/config.json'))"
```

Check that Chinese and English dictionaries have the same 256 keys, WebUI
static dictionaries and fallback values are synchronized, and every
`data-i18n*` attribute resolves to a dictionary key.

## Required regression coverage

- Compare install output with the Rust scanner enabled and with the awk
  fallback; generated JSON and XML must be byte-identical.
- Differential-test `counts`, `slots`, `in20`, and `detect`; negative tests
  must make `audit` report missing or invalid slots.
- Exercise the background apply/add/delete flow and ensure deleted packages
  disappear from the list, `resv1`, and static WebUI data.
- Check initial WebUI pane positions, buttons, candidate editing, language
  switching, progress indicator, back navigation, and that waiting does not
  issue repeated root commands.
- Validate uninstall with the complete module, with common scripts removed,
  and with the module directory removed but persistent backup retained.

## Device checks

Inspect `mount.log`, `/proc/1/mountinfo`, the `2099010101` marker, package
counts in both config files, and relevant `/data` preferences. Do not treat
the interpolation-before FPS shown by a toolbox as proof that frame insertion
failed.

## Symptom guide

| Symptom | First check |
|---|---|
| Toggle exists but no interpolation | Exact `frameQualityConfig` block and source-FPS tier |
| No toggle appears | `resv1`, exact blocks, and accidental 1.0 entries in 2.0 data |
| One game works while all others fail | Invalid or mixed `frameQuality` block |
| Toggle exists but all games fail | `/data` registration state and stale process writes |
| OEM frame insertion also fails | Use `original/oem_repair_pack/repair.sh`; do not create another module version |
| New package disappears after reboot | Check `pkg_edit.sh` directory resolution and `modules_update` handling |
| WebUI spinner freezes | Check for synchronous `ksu.exec` during a wait |

The repair procedure must not clear COSA/game data or modify the database. It
restores OEM state, reboots, then allows cloud state to repopulate before the
module is enabled again.
