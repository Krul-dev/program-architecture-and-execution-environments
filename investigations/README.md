# Investigation records

This directory holds milestone-specific notes and experimental resources. Add a milestone directory only when its investigation begins or a clearly identified need arises.

Each milestone starts with a README.md identifying its purpose, prerequisites, conceptual questions and current state. Use Markdown for explanatory notes and experimental reports; keep small source files beside the corresponding experiment.

When evidence warrants a separate experiment directory, use a descriptive name such as `experiments/01-register-observation/` within the milestone. Include the exact source, commands, predictions recorded before execution, environment details, observations and interpretation in its README.md or report. Retain raw evidence when it helps verification, with the source and capture command. Place disposable build outputs under `build/` or `.scratch/`.

Do not claim observations that have not occurred. Separate documented facts, observations, explanatory models and proposals. Record versions and implementation details needed for reproducibility, but keep large or machine-specific build outputs out of Git.

Begin with [Milestone 0.1 — Processor architecture](area-00-hardware-foundations/0.1-processor-architecture/README.md).
