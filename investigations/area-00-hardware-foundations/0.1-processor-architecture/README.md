# Milestone 0.1 — Processor architecture

This is the starting milestone of Area 0, Hardware Foundations. The aim is to understand fundamental processor state and native instruction execution sufficiently to support the investigation of Linux processes.

**Status:** In progress. Investigation 0.1.1 — Instruction Set Architecture and Microarchitecture has begun. The reference processor has been identified; no instruction-execution experiment has been designed or executed.

## Questions for discussion

- What is an instruction set architecture (ISA), and what does it specify?
- What is a processor register, and how does the instruction pointer relate to instruction execution?
- What constitutes the relevant architectural state of a processor?
- How do machine instructions read and modify that state?
- Which properties are architectural, and which depend on the concrete processor implementation?

## Retained evidence

| Evidence | Investigation | Content |
|---|---|---|
| [Reference processor information](results/lscpu.md) | 0.1.1 | Outputs of `lscpu` on the reference host, including the correspondence between physical cores and logical CPUs. |

## Proposed investigation workflow

1. Establish terminology and a conceptual model.
2. Discuss a minimal example using x86-64 instructions.
3. Jointly design a small reproducible experiment and record a prediction before executing it.
4. Verify the actual environment and tools, run the experiment, and retain observations.
5. Compare the observations with the model and document conclusions and open questions.

The experiment design remains intentionally open for collaborative exploration.
