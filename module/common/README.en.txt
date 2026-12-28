COMB · OPlus Real Frame Insert Module · 1.0 Beta
================================================
Injects frame-insert config by packages.txt, expands source-FPS tiers on all
blocks, restores OEM resv1; backs up OEM config on first flash and restores on
uninstall. For phones with a discrete display chip and games without GPU frame
insertion: brings Game Assistant frame insertion to them. Requires an OPlus
device with the frame-insert hardware chain. Auto-fills missing 2.0 chains.


1. Usage
--------
1. Flash: EVERY install offers a volume-key choice "Vol+ = 中文 | Vol- = English"
   (text in install log, not a popup). 15s window; a press ends it early, no
   press = no idle wait, zh by default after at most 15s. Devices without
   getevent or without usable volume keys never stall: an explicit message is
   printed, then the default is used, or a pre-set (unattended flash) language
   is applied: COMB_LANG=zh|en environment variable, or one line zh/en written
   before flashing to /data/adb/oplus_frameinsert_backup/lang. Dict, static
   dicts, description, title, README and language markers are read back item by
   item; a mismatch aborts, so the choice is guaranteed to take effect.
2. Reboot once.
3. Add a game: manager card "WebUI" -> enter package -> "Apply" ->
   "Reboot to apply". The two chain options are "Default 2.0 (high success rate)" and
   "Try 1.0 fallback". OEM 2.0 packages with missing slots are auto-added to
   the list and marked "Auto-added · missing slots"; deleting such a row writes
   an exclusion so it is not added again.
   You may also edit common/packages.txt and tap the module "Action" button.
   The reboot button and boot-time self-heal auto-add any pending package.
4. Language: the WebUI has a visible "UI Language" card with 中文 / English.
   Tapping switches the UI instantly via a local static dict (no WebUI root
   command channel needed; localStorage remembers the choice). When the root
   channel works, the same action also switches the module description, title,
   README and all action/restore/uninstall logs, with read-back verification.
   When the channel is restricted, only the UI switches and this is stated
   explicitly, never silently. Every flash writes a fresh .lang_epoch: the
   flash-time choice is authoritative and stale WebUI local overrides expire;
   a cached old dict is corrected instantly via the static dict, with a log line.
5. UI: bottom navigation with three pages - Home / Package list / Module
   info (standard Android style, no big orange footer button).
   Home: UI Language -> Add package -> Terminal output (the card holds the
   action button row and "Reboot to apply") -> OEM backup and restore; no
   need to scroll to the bottom. Package list has its own Reload and
   "Reboot to apply" and scrolls inside the page. Module info shows name,
   version, ID, current language, description, paths & backup, directory
   contents, notes and limits (from the flash-time static snapshot, no root
   command channel needed).
   Pages switch by transform: no button attribute or URL changes, so no
   flicker. Swipe or tap bottom tabs. The Back key steps back level by level:
   confirm box -> details -> page 3 -> page 2 -> page 1, and only then exits.
   Add/delete are handled by common/pkg_edit.sh on the module side (new
   package prepended, exclusion list and marks updated on delete); the WebUI
   sends a single-line command. Static assets follow file order; the "New"
   badge is display-only. Any action immediately shows a spinner; Apply shows
   [1/3] write list / [2/3] build config / [3/3] refresh; a timeout says
   "still working, not a failure". Terminal shows only key results with
   Details / Apply / Reboot / Copy log buttons. "Details" opens an in-page
   panel with the diag.js snapshot instead of dumping into the terminal.
   The Action window ends with an explicit "action finished, this is the
   full output, not stuck; tap the top-left back arrow to exit"; the exit
   button itself belongs to the manager.

Must reboot: post-fs-data bind-mounts the three configs before Zygote; a
runtime mount cannot replace the view Zygote already holds. The no-reboot
(nsenter) approach was disproven on a real device.

2. Package list and chains
--------------------------
common/packages.txt is the only source of package names:

    2.0  package    Default option: OFRC 2.0 new chain
    1.0  package    Fallback option: OFRC 1.0 legacy chain
    auto package    Legacy compat: resolved from this device's OEM config

auto: OEM has entries -> complete on its native chain; zero entries -> new,
always 2.0. Explicit 2.0/1.0 overrides; the UI marks mismatches.
Three states: complete (existing values untouched), incomplete (fill missing),
zero (generate full isomorphic slots). Never cross chains (1.0 packages never
enter 2.0 lists / resv1).

3. Dynamic decision surface (cross-device)
  derive_keys.sh derives the actually present list/table keys from this device's
  OEM configs into common/.derived_keys at flash/apply time; autofill and the
  install-time slot assertions use it instead of hard-coded key sets. 2.0
  packages are checked against the derived full set (incl. device-specific
  sys_coolex_gamedata_* tables); 1.0 packages keep the legacy fixed set, never
  crossing chains. Autofill candidates come from all generic lists, but only
  packages with a 2.0 admission signal or an OEM exact block, and not on the
  1.0 chain, are auto-added.
  collect_tiers.sh merges every source-FPS tier seen in this device's OEM exact
  blocks into the tier list, so device-specific tiers are covered too; the
  default list spans 24~185 (29 tiers).
  As a separate page, the package list flexes to fill the screen and scrolls
  inside the page.
  If the root command channel fails, the list write falls back to
  /data/adb/oplus_frameinsert_backup/.pending_pkgs; merge_pending.sh merges it
  into the list at flash/apply time and clears it. If the executor returns no
  output at all, the status bar says it is not a package-name format issue and
  points to the module Action button.

4. Four independent switches
----------------------------
common/fps_tiers_all.txt — source-FPS tiers, default
24 30 40 45 50 60 90 120 144 165 185. expand_fps_all.awk adds them to ALL
blocks in frameQualityConfig; only missing keys are added, existing values
untouched. Write OFF on its own line to disable.
common/resv1_official.txt — OEM 2.0 packages added to resv1; OFF disables.
common/feature_full.txt — feature completeness (Super HDR / super resolution /
frame insert share the same cache). OFF returns to the 1.0 Beta behaviour.
common/autofill.txt — missing-chain autofill, on by default. autofill.sh +
autofill_scan.awk read this device's OEM configs, collect 2.0 admission
packages, judge completeness by 14 graphic keys + 7 manager keys + exact
block, and write missing ones as 2.0 into packages.txt ("complete"). Only 2.0;
1.0 stays a UI fallback, never batch-added. common/.autofill is the persistent
marker report, mirrored into window.__AUTOFILL__ in webroot/packages.js.
common/autofill_excluded.txt — one package per line; WebUI deletion of an
auto-added row appends here. Remove a line to re-enable autofill for it.
OFF disables.

5. Backup and restore
---------------------
On first flash (after unmount, before the patched config is mounted) the OEM
config is backed up into module backup/ and /data/adb/oplus_frameinsert_backup/
(a full copy incl. factory, data mirror and package snapshot); reflashing does
not overwrite it.

SERIOUS WARNING: do not delete or edit this backup. Before the FIRST flash the
system must be pure OEM with no other module having modified these configs,
and OEM frame insertion must already work for some games; otherwise restore
cannot recover the full OEM state. /data/adb/oplus_frameinsert_backup/ is
fully deleted on uninstall (no residue). Copy it to a PC / cloud beforehand if
you want to keep it.

uninstall.sh is SELF-CONTAINED: it calls no sh/awk inside the module. Its three
required awk scripts are written by heredoc into /data/adb/oplus_frameinsert_uninstall/
(outside the module) and run there; output goes to stdout. It works even if the
module directory is already gone, using the persistent backup as source.
WebUI "Restore to OEM" runs common/restore.sh (same restore steps, no final
clean). Restore = unmount three -> overwrite patched copies with OEM -> remove
module-added packages from cloud lists -> remove registry clones (line-by-line
against the first-flash data mirror; OEM entries untouched) -> delete feature
cache -> start COSAService, no force-stop after writes.
Restore writes disable so a reboot cannot re-mount the patch; "Undo restore"
or re-enabling the module recovers it.
Final clean verifies and clears: three mounts, /my_product and /data copies,
cloud lists, registry clones, feature cache, all runtime markers, the
persistent backup dir and the temp workspace; prints [clean]/[residue] per
item and never pretends to be clean.

"Session reset" is different: force-stop games/cosa + startservice COSAService,
only makes COSA re-read current config, changes no file and deletes no backup.
Use it to fix "switch off then cannot turn on".

6. Language coverage
--------------------
Flash-time language is the authoritative baseline: every install writes
common/.lang_epoch and emits __LANG__ / __LANG_EPOCH__ into packages.js. A
language switched inside the WebUI is remembered only for that install
(localStorage bound to the epoch); reflashing resets it to the new flash-time
choice, so an old page preference or a cached WebView dict cannot override it.

Install-time ui_print, module.prop description, config.json title, all WebUI
text, two static dicts, README, common/.lang and EXT/lang markers, action.sh
"Action" output, apply.sh logs, restore.sh logs, uninstall.sh final-clean
output, and backup_oem.sh / service.sh / resolve_packages.sh notices all follow
the language marker. autofill.sh / cloud_inject.sh / mount_all.sh emit neutral
tags only, with no natural-language text.

7. Red lines (from real-device incidents, do not add back)
---------------------------------------------------------
- No pm clear on com.oplus.cosa / com.oplus.games (deletes db_game_database)
- No content-based overwrite of /data config copies; feature cache is deleted
  only conditionally when a key bit is 0
- No double/multi force-stop breaking cloud sync
- Never write 1.0 package names into 2.0 lists / resv1 / cloud game lists
- Never overwrite this device with another model's config set; all three
  configs are read live from this device's /my_product
- No invented wildcard keys, qcom_private_data or extreme tier values
- No sleep/setprop/loop in post-fs-data.sh
- Must reboot to take effect; do not retry nsenter mount-namespace tricks
- Uninstall final clean must not touch OEM entries; registry rollback always
  uses line-by-line comparison against the first-flash mirror

8. Limits
---------
Taking effect is a five-level AND: config layer, mount layer, /data registry
and cloud layer, COSA session layer, hard prerequisites (/dev/oplus_sync,
driver, in-game frame cap, thermal, no screen recording). The module covers
only part of the first four. GPU frame insertion is a whitelist + per-package
table lookup, completely different from a discrete display chip doing global
interpolation at the end of the display pipeline. The toolbox framerate is the
target tier / pre-interpolation rate, not measured rate. Adding tiers only
turns "lookup miss" into "lookup hit"; it does not guarantee the algorithm
tier is accepted or that generated frames are a multiple. Screen refresh
30-185Hz belongs to refresh_rate_config.xml, not covered by these three files.

Diagnose no frames: adb shell dumpsys SurfaceFlinger --latency for present
cadence, or run the frame-insert config dump tool for a runtime diagnose.txt.
If even OEM frame insertion fails, use oem_repair_pack.zip + reboot + go
online in one OEM-supported game instead of building a new module version.

Mechanism notes (version-based config selection, cloud-filled resv1,
whole-block frameQuality validation fallback) come from config structure +
version comparison experiments + diagnostic snapshots, NOT from COSA
closed-source decompilation.

9. How the UI runs
------------------
The module's webroot/ is detected by KernelSU / WebUI X / MMRL as a "module
WebUI"; the card gains a WebUI button that opens webroot/index.html in a WebView.
- Skeleton: index.html + style.css + app.js, all local static assets, no network.
- List data: common/sync_webcfg.sh mirrors packages.txt into webroot/packages.js
  (window.__PKG_DATA__), read synchronously via <script>, no root channel needed.
- Language: webroot/lang.zh.js / lang.en.js static dicts + localStorage; tapping
  Chinese / English repaints instantly, then set_lang.sh switches the rest of the
  module's text when the root channel is available.
- Root commands: the page calls shell via the manager-injected ksu.exec (build
  config, read backup, reboot, restore), with live log and status bar.
- "Apply" calls common/apply.sh: unmount to expose OEM -> rebuild three configs
  from the list -> mount -> converge cloud/registry -> reset COSA session; a
  reboot is still required afterwards (Zygote mount view).
- Back key closes  confirm -> detail -> page3 -> page2 -> page1  one step
  at a time, then exits the UI; history depth is constant.
- Both the Action button and WebUI Apply run action.sh (list diff -> apply.sh -> self-check);
  one shared entry, no drift.
When the manager hides the install log, this WebView is the only visible window.

[Pending packages]
  Tap Add to queue several packages; the input also accepts a pasted line of
  several (space/comma/semicolon separated). The pending box scrolls and each
  row can be removed. Confirm & Apply writes them all and builds in one
  background job; an empty pending list runs a normal rebuild only. Reboot is
  blocked while packages are pending. The "New" badge lasts until the next
  reboot: service.sh clears .fresh_pkgs at boot.
