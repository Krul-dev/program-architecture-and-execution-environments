# System Interaction

**Preliminary conceptual resource.** This chapter awaits systematic investigation and consolidation.

## 1. System calls

A system call is a mechanism through which a program requests an operating-system service. The x86-64 `syscall` instruction implements an architectural transfer of control to a configured privileged entry point. Linux establishes the conventions through which the requested service and its arguments are identified.

### Computation and System Interaction in the reference program

The [reference program](../experiments/processor-architecture/src/register-writes.s) ends with:

```asm
movq $60, %rax
movq $0, %rdi
syscall
```

Under the Linux x86-64 system-call ABI, RAX identifies the requested service and RDI holds its first argument. Number 60 identifies `exit`, which terminates the calling thread; in our single-threaded program this terminates the process. The argument zero specifies successful exit status. These numbers are Linux conventions, not instruction encodings or requirements of the ISA.

The first two instructions prepare register contents. The third initiates system interaction. This distinction is relative to the investigated execution environment: incidental operating-system services supporting computation do not make every computational instruction an explicit system interaction.

## 2. Processor exceptions and operating-system signals

A processor exception is an architectural event associated with instruction execution.

The processor exception and the operating-system signal are distinct mechanisms.

For page faults, translation and protection conditions, and possible operating-system responses, see [Virtual Memory Model](virtual-memory-model.md#5-page-faults-and-demand-paging).

### Execution beyond intended program contents

See [Processor Architecture](processor-architecture.md#66-execution-beyond-the-intended-instruction-sequence) for the architectural behavior at the end of an intended instruction sequence and [Virtual Memory Model](virtual-memory-model.md#3-file-backed-mappings-and-page-granularity) for the mapping containing the padding.

The observed padding at `0x401027` began with `00 00`, which encodes `addb %al, (%rax)`. In the supplementary experiment, GDB explicitly set RIP to `0x401027` and RAX to `0x3c`. This instruction attempted to access virtual address `0x3c`, which was not mapped.

The experiment simulated execution of padding without modifying the executable. It did not establish the exact layout of an executable rebuilt without its terminating system call.

### Signal information and debugger interception

The experiment produced the following observations:

| Quantity | Observed value |
|---|---|
| Faulting instruction address (RIP) | `0x401027` |
| Attempted data address (`si_addr`) | `0x3c` |
| Signal number (`si_signo`) | 11 (`SIGSEGV`) |
| Signal code (`si_code`) | 1 (`SEGV_MAPERR`) |

The saved user-space RIP remained at the faulting instruction. This is consistent with the restartable nature of a page-fault exception; it does not mean that the processor executed no kernel instructions. GDB displayed the stopped user-space context, not the kernel's instruction pointer.

The page-fault handling sequence is an architectural explanation of our observations, not a directly recorded kernel trace. Linux also defines `SEGV_ACCERR` for invalid permissions on a mapped object; that case has not yet been tested.

The signal information structure contains common fields and a union of signal-specific fields. GDB displays alternative interpretations of that shared storage; repeated values in unrelated union members do not establish independent facts about the signal.

The original observations are retained in [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).

For signal delivery on resumption and the comparison with normal process termination, see [Native Program Architecture](native-program-architecture.md#4-normal-and-abnormal-process-termination).

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html).
- AMD, AMD64 Architecture Programmer's Manual.
- [E1 — Register Writes](../experiments/processor-architecture/results/e1-register-writes.md).
- [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).
- Linux manual pages: `elf(5)`, `proc_pid_maps(5)`, `getrlimit(2)`, `syscall(2)`, `sigaction(2)`, `vdso(7)`.
- [GNU GDB documentation](https://sourceware.org/gdb/current/onlinedocs/gdb.html).
