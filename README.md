# Program Architecture and Execution Environments

An independent educational investigation of computer science foundations, led by Raul Gomez. Its objective is to understand how programming language semantics are technologically realized, from processor instructions and native Linux processes to Lua, CPython and the JVM.

This is a learning repository, not an application or a StatHub infrastructure implementation. We develop conceptual understanding through discussion, small manually reproducible experiments, authoritative references and progressively consolidated notes.

## Repository organization

Resources are classified primarily according to their purpose, and secondarily according to their representational format and conceptual scope.

| Path | Purpose |
|---|---|
| [AGENTS.md](AGENTS.md) | Entry point for AI collaborators and context initialization. |
| `docs/` | Textual documentation concerning the investigation as a whole. |
| [docs/roadmap.md](docs/roadmap.md) | Accepted progression of areas and milestones. |
| [docs/status.md](docs/status.md) | Current investigation status and next activity. |
| `images/` | Graphical intellectual resources of repository-wide relevance, organized into subdirectories according to their conceptual scope or purpose. |
| [images/roadmap/](images/roadmap/README.md) | Reusable roadmap diagrams. |
| [ai-context/personal-repository/](ai-context/personal-repository/README.md) | Investigation-specific instructions and established conceptual distinctions. |
| `ai-context/personal-global/` | Locally provisioned Core Personal AI-Context Package; not tracked in Git. |
| [investigations/](investigations/README.md) | Individual investigations: self-contained units holding their own documentation, images, source code and evidence. |
| [references/](references/README.md) | Intellectual resources obtained from other sources or activities, with their provenance. |
| [LICENSE.md](LICENSE.md) | Component-specific licensing policy. |

## Getting started

1. Read the [roadmap](docs/roadmap.md) and [current status](docs/status.md).
2. Review the [investigation brief](ai-context/personal-repository/investigation-brief.md) and [diagram conventions](ai-context/personal-repository/diagram-conventions.md).
3. Begin with [Milestone 0.1 — Processor architecture](investigations/area-00-hardware-foundations/0.1-processor-architecture/README.md). The discussion and experiments are intentionally not yet performed.
4. For AI collaborators, initialize the selected context as specified in AGENTS.md.

The starter archive includes a locally provisioned copy of the core personal package. If working from Git instead, [provision it manually](ai-context/README.md). No package manager or build system is required.

## Licensing

Original documentation, educational materials, diagrams and repository-specific AI context are licensed under [CC BY 4.0](LICENSES/CC-BY-4.0.md); original software, tests and build or automation scripts are licensed under [MIT](LICENSES/MIT.md). The StatHub diagram examples are also licensed under CC BY 4.0. External resources retain their original terms. See the [licensing policy](LICENSE.md) for component defaults and exclusions.

## Scope and publication

This investigation belongs to the broader AI Context Management educational activity but does not authorize changes to its other repositories, StatHub Quarto Templates or the parallel Quarto/Pandoc/Lua investigation.

This repository is public. Verify that new contents are appropriate for publication, and that their licensing terms are established, before pushing them.
