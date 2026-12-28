# 03 - Runtime Design

> Content cutoff: 2026-12-26. Inferences about closed-source COSA behavior
> remain inferences, not reverse-engineering results.

## Isolated package chains

- **OFRC 2.0:** packages with no entries in the OEM configs. This chain uses
  the `ofrc_2_0` GLES/Vulkan structures, graphics-enhancement tables,
  `frameQualityConfig`, `resv1`, and related engine blocks.
- **OFRC 1.0:** packages already represented by `ofrc_1_0`, `osr_1_0`, or
  chain-specific `*_memc` tables. This chain follows the legacy package shape.

Never put a 1.0 package into a 2.0 list or `resv1`. The project treats these as
block-level structures; mixing chains may invalidate the whole 2.0
`frameQuality` block.

## Five requirements for effect

1. **Configuration:** all required lists, data tables, exact policy blocks,
   qcom profile, package-time data, and capability declarations are aligned.
2. **Mounting:** `post-fs-data` bind-mounts the generated files before Zygote
   and COSA read them. COSA's process namespace must see the mount too.
3. **`/data`:** cloud-control entries, registration preferences, capability
   cache, and configuration copies must be consistent.
4. **Session:** stop and restart the relevant games/COSA session in the
   required order.
5. **Device prerequisites:** hardware, drivers, game frame limits, and thermal
   controls must permit frame insertion.

The version marker `2099010101` makes the mounted configuration win over
older copies. The claim that this also prevents cloud refresh is an inference
from configuration structure and diagnostic comparisons, not decompiled COSA
code.

## Lifecycle

| Stage | Responsibility |
|---|---|
| Install | Validate dependencies, select language, back up OEM state, generate and audit configs, mount them, and synchronize state |
| Before Zygote | `post-fs-data.sh` binds the generated files |
| After boot | `service.sh` refreshes resources, handles list drift, checks mounts and state, and resets the session |
| Runtime rebuild | `common/apply.sh` reuses the install pipeline and rolls back on failure |
| User action | `action.sh` reports checks and rebuilds only when the package list changed |
| Restore/uninstall | Restore OEM files and state using self-contained recovery logic |

A reboot is required after a runtime rebuild because a later bind mount cannot
replace the mount view already held by Zygote.

## WebUI and validation

The WebUI reads static resources. Long operations run in a background process
through `async_run.sh`; completion is published as a static file so the page
does not block on synchronous root commands. `comb-scan` batches scans in one
Rust process and falls back to awk if it is unavailable.

The Chinese runtime and English runtime use paired dictionaries. They are
selected at install time and are intentionally not merged or overwritten.
