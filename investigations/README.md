# Investigation records

This directory holds the individual investigations, each corresponding to a roadmap milestone. Add a milestone directory only when its investigation begins or a clearly identified need arises.

## Self-containment

Each investigation retains and organizes the intellectual resources necessary for its understanding, reproduction and continuation within its own directory, while drawing upon shared repository-level resources when appropriate. It is a working unit within this repository, not an independent Git repository.

An investigation may contain the following components. Apart from the `README.md`, introduce them only when they serve an identifiable purpose; do not create empty directories.

| Component | Purpose |
|---|---|
| `README.md` | Introduction, objectives, navigation and reproduction guidance. |
| `docs/` | Conceptual developments, experimental designs, explanations and interpretations. |
| `images/` | Investigation-specific diagrams and illustrations. |
| `src/` | Original source code developed for the investigation. |
| `tests/` | Software tests and supporting validation resources. |
| `results/` | Deliberately retained experimental outputs and supporting evidence. |
| `build/` | Generated compilation artifacts and intermediate build products; not tracked in Git. |
| `Makefile` | Reproducible compilation and experimental automation, when appropriate. |

The [licensing policy](../LICENSE.md) establishes the default license of each component.

## Investigation records

Each milestone starts with a README.md identifying its purpose, prerequisites, conceptual questions and current state. Use Markdown for explanatory notes and experimental reports.

When an investigation includes several experiments, identify each with a descriptive name, such as `01-register-observation`, used consistently across the applicable components. Each experimental report should identify the exact source and include the commands, predictions recorded before execution, environment details, observations and interpretation.

## Generated artifacts and experimental evidence

Place generated compilation artifacts, such as executables, object files, compiler-generated assembly, bytecode and libraries, in the investigation's `build/` directory. Use `.scratch/` for other disposable files. Neither is tracked in Git.

Retain a generated artifact in `results/` only when it serves an identifiable investigative purpose, such as selected compiler-generated assembly, disassembly, ELF inspection results or execution traces. Record its provenance and generation conditions, including the source, command and tool versions. Manually written assembly is source code and belongs in `src/`.

### Markdown representation of experimental evidence

Textual experimental evidence should ordinarily be retained in Markdown documents that preserve the original observations and provide the contextual information necessary for their interpretation. Reproduce command output completely and without alteration in a fenced `text` block, and distinguish it from interpretations and externally documented facts.

This convention does not preclude CSV, JSON or other structured or binary formats when the nature of the evidence requires them.

## Reliability and reproducibility

Do not claim observations that have not occurred. Separate documented facts, observations, explanatory models and proposals. Record versions and implementation details needed for reproducibility.

Begin with [Milestone 0.1 — Processor architecture](area-00-hardware-foundations/0.1-processor-architecture/README.md).
