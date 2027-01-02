# Native Program Architecture

**Preliminary conceptual resource.** This chapter awaits systematic investigation and consolidation.

This chapter introduces concepts encountered during the processor experiments. Their systematic investigation belongs to Area I of the roadmap.

## 1. Program representations and processes

An assembly source file, a relocatable object file and an executable file are different program representations. A process is an operating-system-managed execution entity, with an execution state and access to resources. Multiple processes may execute the same executable without sharing their entire execution state.

### Reference program and debugger

Paths below are relative to the [experiment directory](../experiments/processor-architecture/).

In the reference experiment, GNU `as` assembled `src/register-writes.s` into `build/register-writes.o`; GNU `ld` constructed `build/register-writes`. Linux established the process execution environment. The GNU Debugger (GDB) allowed inspection and modification of the stopped process's architectural state.

GDB's `starti` starts a new execution and stops at its first machine instruction. For our standalone executable this was `_start`; dynamically linked executables may initially execute loader instructions instead. The debugger's inferior is its managed execution entity, distinct from the persistent executable and from the debugger process itself.

## 2. Executable file layout and virtual addresses

ELF (Executable and Linkable Format) describes executable contents and loading requirements. The linker assigns virtual addresses according to its configuration. Linux establishes mappings from the executable's loadable program headers. ELF sections organize contents for linking and related purposes; segments describe loading and other runtime requirements. They are not necessarily in one-to-one correspondence.

### Reference executable

Our executable was an ELF64 ET_EXEC file with entry point `0x401000`. The default GNU linker script used `0x400000` as the text-segment base and placed executable code after header placement and alignment. These addresses are linker choices, not x86-64 architectural requirements.

The observed loadable program headers were:

| File offset | Virtual address | File size | Memory size | Flags |
|---|---|---:|---:|---|
| `0x0000` | `0x400000` | 400 | 400 | R |
| `0x1000` | `0x401000` | 39 | 39 | R E |
| `0x2000` | `0x402000` | 48 | 48 | R |

The first segment contains the ELF and program headers, the second contains `.text`, and the third contains `.note.gnu.property`. The latter is also described by NOTE and GNU_PROPERTY program headers. These descriptions do not imply additional copies of the bytes. GNU_STACK communicates stack permission requirements rather than specifying a loadable stack region; the source `.note.GNU-stack` marker is distinct from `.note.gnu.property`.

For the interpretation of file offsets, virtual addresses and the corresponding file-backed mappings, see [Virtual Memory Model](virtual-memory-model.md#2-file-offsets-and-process-virtual-addresses).

The evidence and detailed linker and mapping observations are retained in [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).

## 3. Stack and other process resources

In x86-64, ordinary stack pushes decrease RSP. Stack growth toward lower numerical addresses is distinct from the graphical orientation of an address-space diagram. The initial stack contains startup information even when the program does not explicitly use stack instructions.

The [ELF loading report](../experiments/processor-architecture/results/supplementary-elf-loading.md) records the observed process resources and the 8 MiB soft stack limit from a separate run. See [Virtual Memory Model](virtual-memory-model.md#4-stack-mappings-and-resource-constraints) for the stack mapping, other mapped regions and the distinction between a resource limit and current memory use.

## 4. Normal and abnormal process termination

A conventional hosted C program may return from `main` because runtime startup machinery calls it and arranges termination after its return. Our standalone assembly entry point `_start` is not an ordinary function called by that machinery.

### Reference executable under GDB

See [System Interaction](system-interaction.md#1-system-calls) for the exit request and [the debugger intervention](system-interaction.md#execution-beyond-intended-program-contents) that led to the signal.

The original instruction sequence terminated normally through the requested exit system call. The debugger-modified execution stopped upon SIGSEGV; resuming it with `continue` delivered the signal under the observed debugger configuration and resulted in abnormal termination.

![Normal and abnormal process termination](../experiments/processor-architecture/images/normal-and-abnormal-process-termination.svg)

The same executable therefore supported two observed execution paths, distinguished by their execution states and resulting operations. Linux manages process termination in both cases. The processor itself does not implement the Linux notion of a process lifecycle.

The original observations are retained in [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).

## 5. Architectural Responsibilities and Experimental Scope

The experiments illustrate the importance of distinguishing the responsibilities of technological components.

| Component | Principal responsibility in the investigated sequence |
|---|---|
| ISA | Specifies instruction encodings, architectural resources and execution semantics. |
| Assembler | Translates symbolic instructions into machine encodings. |
| Linker | Organizes executable contents and establishes intended virtual addresses. |
| ELF metadata | Describes the executable and its loading requirements. |
| Operating system | Establishes execution environments, mappings, resource policies and process lifecycle mechanisms. |
| Processor | Realizes instruction execution, address translation and architectural protection mechanisms. |
| Debugger | Inspects and, when requested, modifies the execution state of an inferior. |

The observed register transformations, sequential instruction execution, ELF loading correspondence and abnormal termination provide empirical support for the conceptual account across these chapters. The observations concern the reference environment and do not replace architectural specifications.

See [Processor Architecture](processor-architecture.md#6-machine-instructions-and-architectural-state) for the register transformations and instruction execution. Detailed address translation, physical backing, privilege transitions, linking, stack organization and runtime mechanisms will be investigated in their respective roadmap areas.

## References

- [E1 — Register Writes](../experiments/processor-architecture/results/e1-register-writes.md).
- [E2 — Sequential Instruction Execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md).
- [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).
- [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).
- [ELF Generic ABI — Program Header](https://gabi.xinuos.com/elf/07-pheader.html).
- Linux manual pages: `elf(5)`, `proc_pid_maps(5)`, `getrlimit(2)`, `syscall(2)`, `sigaction(2)`, `vdso(7)`.
- [GNU GDB documentation](https://sourceware.org/gdb/current/onlinedocs/gdb.html).
