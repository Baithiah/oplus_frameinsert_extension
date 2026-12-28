# 00 - Reading Order and Timestamps

**Content cutoff:** 2026-12-26 23:59:59 CST (UTC+8)
**Archive generated:** 2026-12-28 19:52:31 CST (UTC+8)

## Audience

This package is for someone (or an AI) starting with this repository and no
prior chat history. After reading it, the reader should understand:

- the original inputs and factual baseline;
- how this version is built from those inputs;
- what the module changes after installation;
- which implementation rules are invariants; and
- how to validate changes.

No chat logs, older releases, or external materials are required.

## Suggested order

1. `module/common/README.en.txt` - complete module user guide.
2. `01-original-inputs-and-factual-baseline.md` - OEM files and evidence.
3. `02-build-guide.md` - reproduction steps.
4. `03-runtime-design.md` - configuration chains and runtime behavior.
5. `04-invariants.md` - read before modifying code.
6. `05-file-inventory.md` - key files and dependencies.
7. `06-validation-and-troubleshooting.md` - regression and device checks.
8. `07-version-license-and-scope.md` - release metadata and limitations.

For installation only, read the root README and module user guide. For code
changes, read chapters 1-4 and 6 first.

## Timestamp meaning

- The **2026-12-26 cutoff** applies to the source materials, factual baseline,
  design decisions, and invariants.
- The **2026-12-28 archive time** records packaging only; it does not extend
  the content cutoff.
- These timestamps are traceability anchors. Add new entries for later work
  rather than rewriting them.

## Evidence discipline

Facts are limited to reported observations, user-provided original files,
workspace source, and diagnostic snapshots. Mark inferences and cite their
evidence; do not invent actions or claim evidence that is not present. When a
test fails, compare the smallest set of cases and change one variable at a
time.
