# Changelog

This document records significant changes to the Program Architecture and Execution Environments investigation. Its format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). No versioning scheme has been established and no version has been released.

## [Unreleased]

### Added

- Educational roadmap covering hardware foundations, native compiled programs, interpreted programs, managed runtime environments and a comparative architectural synthesis.
- Investigation status record supporting continuity across working sessions.
- Six roadmap diagrams, retained as reusable SVG sources.
- AI context entry point, investigation brief, diagram conventions and manual provisioning instructions for the personal core package.
- Conventions for investigation records and experimental evidence, with the starting notes for Milestone 0.1 — Processor architecture.
- Six StatHub reference diagrams with a record of their provenance.
- Organizational convention classifying repository resources primarily by purpose, with a dedicated `images/` directory for graphical resources of repository-wide relevance.
- Conventions for self-contained investigations, distinguishing generated build artifacts from retained experimental evidence.
- Component-specific licensing policy, applying CC BY 4.0 to original documentation, diagrams and AI context, and MIT to original software and automation.
- CC BY 4.0 licensing of the StatHub reference diagrams, original work of Raul Gomez.
- Reference processor information for the experimental host, retained as the first experimental evidence.
- Convention for representing textual experimental evidence in Markdown documents.
- Observed processor topology of the experimental host, with a diagram relating physical cores to logical CPUs.
- Consolidated conceptual reference for processor architecture, with supporting diagrams.
- Convention for maintaining a consolidated conceptual reference document for each milestone.
- Experiments on register writes and sequential instruction execution, with their assembly source code.
- Supplementary investigations of ELF loading, process memory mappings, exceptions, signals and process termination.
- Extension of the processor architecture reference to instruction encoding, execution environments and process termination, with supporting diagrams.
- Preliminary conceptual resources for the Virtual Memory Model,
  Native Program Architecture and System Interaction, preserving
  knowledge accumulated during the processor architecture
  investigation for subsequent systematic development.
- Expanded collection of conceptual SVG illustrations supporting
  Processor Architecture, comprising 42 new illustrations and
  four revised illustrations.

### Changed

- **Breaking change:** Reorganized the repository by intellectual
  resource purpose, replacing the milestone-based `investigations/`
  hierarchy with separate `foundations/` and `experiments/` areas.
  Update existing document links and experimental working directories
  to use the new locations.
- Relocated the educational roadmap, investigation status and
  associated diagrams from the root `docs/` and `images/` directories
  to `ai-context/planning/`.
- Consolidated the adopted StatHub diagram conventions and six
  reference examples under `ai-context/stathub-diagram-branding/`
  as a provisional, incomplete package without official StatHub
  authority.
- Updated repository navigation, AI context initialization,
  experimental reproduction guidance and licensing references to
  follow the new organization.
- Redistributed the existing conceptual material in Processor
  Architecture according to the established chapter boundaries,
  retaining the original mathematical expressions, technical
  qualifications, illustrative examples and experimental evidence.
- Distinguished reference-machine observations from general
  architectural explanations and established cross-references
  among the four conceptual chapters.
- Consolidated the Processor Architecture chapter around
  architectural specifications, hardware execution contexts,
  physical processor organization, architectural registers,
  machine instruction representations and instruction execution.
- Distinguished conceptual examples and architectural predictions
  from experimentally established observations, preserving
  references to the corresponding experimental evidence.
- Replaced two superseded processor architecture illustrations
  while retaining graphical resources required by other chapters.
