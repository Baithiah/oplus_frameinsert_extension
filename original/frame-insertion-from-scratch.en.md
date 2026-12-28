# OPlus GPU Frame-Insertion Extension: Successful Build from Scratch

This English companion summarizes the Chinese report
`插帧模块从零成功报告.md`. The recorded diagnostic device is a OnePlus
PJZ110 running ColorOS 17; other compatible OPlus devices may differ.

## Evidence and findings

The report uses user observations, supplied original files, workspace source,
and diagnostic snapshots. Inferences are marked separately.

- The recorded successful path used the v9.5 configuration layer while
  preserving healthy `/data` state.
- The user reported that restoring OEM state returned frame insertion to
  normal. No manual developer-option changes were reported.
- The static OEM `resv1` was empty; a patched `resv1` contained only configured
  packages.
- A successful `com.netease.nshm` configuration was used as the slot-shape
  baseline. It did not require hooks, capability-XML changes, or a global
  package union.

## Configuration model

Keep OFRC 2.0 and 1.0 isolated. A 2.0 package with no OEM entries uses the
new-chain structures. A 1.0 package already represented by `ofrc_1_0`,
`osr_1_0`, or a dedicated `*_memc` table stays on the legacy chain. Never put
1.0 packages in 2.0 lists or `resv1`.

The report identifies five conditions for effect: valid configuration,
mount visibility before COSA reads the files, consistent `/data` state,
session reset, and device/game support. The meaning of version `2099010101`
and COSA fallback behavior is inferred from configuration comparisons and
diagnostics; it is not based on COSA decompilation.

## Safe workflow

1. Classify each package using the OEM configuration.
2. Add the package to all corresponding slots without crossing chains.
3. Keep `post-fs-data` early and minimal; preserve mount labels and duplicate
   mount cleanup.
4. Stop games/COSA and wait for exit before updating shared preferences; do
   not force-stop again afterward.
5. Flash, reboot once, and use the module's Action check.
6. Avoid unrelated changes to mounts, versions, copies, and cleanup logic.

## Recovery and troubleshooting

If OEM frame insertion also fails, use `original/oem_repair_pack/repair.sh`
instead of producing another module version. Do not clear COSA/game data or
modify the database. Restore OEM files and module-added state, reboot, allow
cloud data to repopulate, and verify OEM behavior before enabling the module.

See the Chinese source report for the full version history, test observations,
device commands, and symptom-by-symptom diagnosis.
