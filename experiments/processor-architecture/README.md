# Milestone 0.1 — Processor architecture

This is the starting milestone of Area 0, Hardware Foundations. The aim is to understand fundamental processor state and native instruction execution sufficiently to support the investigation of Linux processes.

**Status:** In progress. Investigation 0.1.1 — Instruction Set Architecture and Microarchitecture and Investigation 0.1.2 — Processor Registers have begun. The first experiments on register writes and instruction execution have been conducted.

| Activity | Status |
|---|---|
| E1 — Overlapping register designations and register writes | Completed |
| E2 — Instruction execution | Sequential execution completed; nonsequential execution pending |
| E3 — Processor flags | Pending |
| Supplementary — ELF loading and process memory mappings | Initial observations completed and documented |
| Supplementary — Exceptions, signals and process termination | Initial observations completed and documented |

Additional conceptual questions concerning the current assembly program remain to be discussed before proceeding to the next experiment. The supplementary investigations introduce subjects belonging to later milestones, which remain pending.

## Conceptual reference

[Processor Architecture](../../foundations/processor-architecture.md) consolidates the knowledge accumulated throughout the milestone. It is developed incrementally and can be read independently of the investigative activities.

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
| [E1 — Register writes](results/e1-register-writes.md) | 0.1.2 | Effects of 8-, 16-, 32- and 64-bit writes on RAX. |
| [E2 — Sequential instruction execution](results/e2-sequential-instruction-execution.md) | 0.1.2 | Advancement of RIP by the encoded length of each instruction. |
| [ELF loading](results/supplementary-elf-loading.md) | Supplementary | Correspondence between the executable file and the process memory mappings. |
| [Exceptions and signals](results/supplementary-exceptions-and-signals.md) | Supplementary | Normal termination compared with termination by `SIGSEGV`. |

The experiments use the program [register-writes.s](src/register-writes.s). Run reproduction commands from `experiments/processor-architecture/`. [E1](results/e1-register-writes.md) describes how to build and inspect the program. The ignored `build/` directory holds disposable outputs.

## Proposed investigation workflow

1. Establish terminology and a conceptual model.
2. Discuss a minimal example using x86-64 instructions.
3. Jointly design a small reproducible experiment and record a prediction before executing it.
4. Verify the actual environment and tools, run the experiment, and retain observations.
5. Compare the observations with the model and document conclusions and open questions.

The experiment design remains intentionally open for collaborative exploration.
