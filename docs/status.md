# Investigation status

This document records the current stage to support continuity across working sessions.

| Area | Status |
|---|---|
| Area 0 — Hardware Foundations | In progress |
| Area I — Native Execution | Pending |
| Area II — Interpreters | Pending |
| Area III — Managed Runtime Environments | Pending |
| Area IV — Comparative Synthesis | Pending |

## Completed

- Initial scope and conceptual distinctions established.
- Educational roadmap accepted as the working progression.
- StatHub visual conventions adopted; six roadmap diagrams reviewed positively.
- Initial repository scaffold prepared at the user's request.
- Repository structure, name and public visibility confirmed; licensing policy adopted.

## Current activity

**Milestone 0.1 — Processor architecture.** Establish the relationships between processor registers, instruction pointer, processor state, ISA and instruction execution. Experiment E1 and the sequential part of E2 are completed; nonsequential execution (E2) and processor flags (E3) are pending. Conceptual questions concerning the current assembly program will be discussed before the next experiment. See the [milestone README](../investigations/area-00-hardware-foundations/0.1-processor-architecture/README.md) for the detailed progress.

## Pending decisions

- Determine the relevant tool versions of the experimental host before drawing implementation-specific conclusions. Its processor is recorded in the [reference processor information](../investigations/area-00-hardware-foundations/0.1-processor-architecture/results/lscpu.md).
- Select exact Lua, CPython and JDK/HotSpot versions when relevant.

Experimental evidence is recorded for Milestone 0.1 only. No milestone has been completed.
