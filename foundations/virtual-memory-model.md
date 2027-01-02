# Virtual Memory Model

**Preliminary conceptual resource.** This chapter awaits systematic investigation and consolidation.

## 1. Architectural widths

The designation x86-64 does not imply that every architectural resource has a width of 64 bits.

In particular, distinctions must be made between:

- General-purpose register width.
- Pointer representation width under a particular ABI.
- Supported virtual address width.
- Supported physical address width.

The address widths determine architectural addressing capacities rather than the amount of physical memory installed in the computer.

The detailed interpretation of physical and virtual addresses belongs to the subsequent investigations of memory architecture and address translation.

### Reference processor

The reference processor (Intel Core i5-12450H) supports 39-bit physical addresses and 48-bit virtual addresses.

![Architectural widths](images/architectural-widths.svg)

The original experimental evidence and its interpretation are retained in [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).

## 2. File offsets and process virtual addresses

For the ELF program headers of the reference executable, see [Native Program Architecture](native-program-architecture.md#2-executable-file-layout-and-virtual-addresses).

File offsets identify positions in a file; virtual addresses identify positions in a process address space. The physical-address field in the reference executable’s ELF headers does not identify the actual physical RAM locations of the loaded program.

## 3. File-backed mappings and page granularity

Linux ordinarily establishes file-backed mappings rather than explicitly copying every segment into private physical storage at program startup. Physical backing may be established on demand. The processor performs address translation using operating-system-managed translation structures.

If a file-backed region begins at file offset $o$ and virtual address $a$, corresponding bytes within that region have offsets $o+k$ and addresses $a+k$.

### Reference executable

For the observed executable, each of the three loadable segments corresponds to a 4096-byte mapping:

| Virtual interval (end exclusive) | File offset | Permissions |
|---|---|---|
| `0x400000–0x401000` | `0x0000` | `r--p` |
| `0x401000–0x402000` | `0x1000` | `r-xp` |
| `0x402000–0x403000` | `0x2000` | `r--p` |

Here `r`, `w` and `x` designate read, write and execute permissions; `p` designates a private mapping, not necessarily exclusive physical backing.

![ELF loadable segments and mappings](../experiments/processor-architecture/images/elf-loadable-segments-and-mappings.svg)

In our executable, `xxd` and GDB established equality of all 39 machine-code bytes and the following 64 zero-valued bytes at file offset `0x1000` and virtual address `0x401000` respectively.

The declared code segment ends at `0x401027`, but its mapping ends at `0x402000`. Page-level permissions apply beyond the declared segment boundary. File padding, mapped bytes outside a declared segment and unmapped virtual address space are distinct notions. Only 64 of the 4057 bytes following the code within its mapped page were inspected; their equality does not establish the contents of the remaining bytes or their physical backing.

For execution beyond the intended instruction sequence, see [Processor Architecture](processor-architecture.md#66-execution-beyond-the-intended-instruction-sequence). The debugger experiment is described in [System Interaction](system-interaction.md#execution-beyond-intended-program-contents).

## 4. Stack mappings and resource constraints

A resource limit is not the size of an existing mapping, the amount of stack currently used, or the amount of resident physical memory. Linux may expand a stack mapping in response to a suitable memory access, subject to resource limits and other mapping constraints. Merely decreasing RSP does not itself establish a new mapping.

### Reference process

The observed process also contained a writable, non-executable stack mapping from `0x7ffffffdd000` to `0x7ffffffff000` (136 KiB), kernel-provided `vvar` and `vdso` mappings, and a legacy `vsyscall` mapping. The `vvar` region provides kernel-maintained data, while the vDSO supplies user-space code for selected kernel-related services. No separate heap mapping was observed in this small program.

A separate run reported a soft stack resource limit of 8 MiB.

For the initial stack and process resource limits, see [Native Program Architecture](native-program-architecture.md#3-stack-and-other-process-resources).

The evidence and detailed linker and mapping observations are retained in [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).

## 5. Page faults and demand paging

A page fault arises when a memory access cannot proceed under the current translation or protection state. Linux may resolve a page fault and retry the instruction, as in demand paging, or generate a signal when the access is invalid.

See [System Interaction](system-interaction.md#2-processor-exceptions-and-operating-system-signals) for the distinction between a processor exception and a signal, and for the limits of the experimental evidence.

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html).
- AMD, AMD64 Architecture Programmer's Manual.
- [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).
- [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).
- [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).
- [ELF Generic ABI — Program Header](https://gabi.xinuos.com/elf/07-pheader.html).
- Linux manual pages: `elf(5)`, `proc_pid_maps(5)`, `getrlimit(2)`, `syscall(2)`, `sigaction(2)`, `vdso(7)`.
- [GNU GDB documentation](https://sourceware.org/gdb/current/onlinedocs/gdb.html).
