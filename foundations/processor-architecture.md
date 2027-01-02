# Processor Architecture

## 1. Introduction

The execution of a native computer program involves the manipulation of hardware resources according to the operations established by a processor architecture.

Understanding these resources and operations provides a foundation for investigating native programs, operating systems, interpreted programming languages and managed execution environments.

This document uses the x86-64 architecture as its principal reference. Architectural properties are distinguished from the characteristics of particular processor implementations and from conventions established by software systems.

## 2. Instruction Set Architecture and Microarchitecture

### 2.1. Instruction Set Architecture

An Instruction Set Architecture (ISA) specifies the architectural resources and operations through which machine-level software interacts with a processor.

Among other things, an ISA specifies:

- Architectural registers.
- Machine instructions and their encodings.
- Supported operand representations.
- Addressing mechanisms.
- Instruction execution semantics.
- Execution modes and privilege mechanisms.

The ISA establishes the architectural behavior that software can rely upon, independently of the internal mechanisms used to realize that behavior.

### 2.2. Microarchitecture

A microarchitecture is the internal technological organization through which a processor implements an instruction set architecture.

Microarchitectural characteristics include:

- Instruction decoding mechanisms.
- Execution units.
- Instruction pipelines.
- Register renaming mechanisms.
- Instruction scheduling mechanisms.
- Cache organization.

Different microarchitectures may implement a common ISA while exhibiting different performance, energy consumption and internal resource organization.

Compatibility with a common ISA does not necessarily imply support for identical instruction-set extensions.

### 2.3. Specification and realization

The distinction between ISA and microarchitecture is an instance of the more general distinction between a specification and its technological realization.

The ISA specifies architectural behavior. The microarchitecture establishes mechanisms through which that behavior is realized.

![Architectural abstraction of a processor](images/architectural-abstraction-of-a-processor.svg)

Understanding architectural behavior does not ordinarily require understanding every detail of its microarchitectural realization.

## 3. Physical Processor Organization

### 3.1. Processor packages, dies and cores

A processor package is the complete packaged physical hardware component containing the processor circuitry.

A processor package may contain one or more semiconductor dies.

A processor die is a piece of semiconductor material containing integrated circuitry.

A processor core is a hardware processing unit capable of executing machine instructions.

A processor package may contain multiple cores, together with other hardware resources and interconnection mechanisms.

![Processor hardware organization](images/processor-hardware-organization.svg)

The term *processor* is commonly used to refer to the complete processor component. More specific terminology is appropriate when distinctions between packages, dies and cores become relevant.

### 3.2. Hardware threads

A physical processor core may support one or more hardware execution contexts, commonly referred to as hardware threads.

Each hardware thread maintains its own architectural execution state, while some physical execution resources may be shared with other hardware threads belonging to the same core.

Simultaneous multithreading (SMT) allows a physical core to support concurrent execution of multiple instruction streams.

Intel uses the designation Hyper-Threading for its implementation of simultaneous multithreading.

### 3.3. Logical CPUs

A logical CPU is a processing resource exposed by the operating system as an execution and scheduling target.

In the native hardware environment considered in this investigation, each exposed logical CPU corresponds to a hardware execution context.

Consequently, the number of logical CPUs need not equal the number of physical processor cores.

If physical core $i$ exposes $h_i$ hardware execution contexts, the total number of logical CPUs is

$$
N_{\mathrm{logical}}=\sum_{i=1}^{n}h_i,
$$

where $n$ is the number of physical cores, assuming all those execution contexts are exposed to the operating system.

The term CPU is used in different contexts to refer to a processor package, a physical core or a logical processing resource. Appropriate qualifications should be used when these distinctions matter.

### 3.4. Hybrid processor architectures

A processor package may incorporate cores based on different microarchitectures.

Intel hybrid processors distinguish between:

- Performance cores (P-cores), designed to provide high performance for individual instruction streams.
- Efficiency cores (E-cores), designed to provide efficient computational throughput relative to energy consumption and physical resources.

These cores implement a common architectural interface, although their microarchitectural characteristics differ.

The operating system is responsible for scheduling software execution across available logical CPUs. Hardware mechanisms may provide information that assists scheduling decisions.

The distinction between P-cores and E-cores does not imply a fixed assignment of particular applications to particular core types.

## 4. Reference Processor

### 4.1. Processor identification

The reference processor used in this investigation is the Intel Core i5-12450H, belonging to the Alder Lake processor generation.

Its hybrid organization incorporates Golden Cove performance cores and Gracemont efficiency cores.

The following characteristics were identified through the processor specifications and local inspection using Linux:

| Characteristic | Value |
|---|---|
| Architecture | x86-64 |
| Processor packages | 1 |
| Physical cores | 8 |
| Performance cores | 4 |
| Efficiency cores | 4 |
| Logical CPUs | 12 |
| Physical address width | 39 bits |
| Virtual address width | 48 bits |
| Byte order | Little-endian |

The original experimental evidence and its interpretation are retained in [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).

### 4.2. Observed processor topology

The performance cores expose two hardware execution contexts per core, whereas the efficiency cores expose one.

Consequently,

$$
N_{\mathrm{logical}}=4(2)+4(1)=12.
$$

The correspondence between physical core identifiers and logical CPU identifiers reported by Linux is:

| Physical core | Logical CPUs | Core type |
|---:|---|---|
| 0 | 0, 1 | P-core |
| 1 | 2, 3 | P-core |
| 2 | 4, 5 | P-core |
| 3 | 6, 7 | P-core |
| 4 | 8 | E-core |
| 5 | 9 | E-core |
| 6 | 10 | E-core |
| 7 | 11 | E-core |

![Observed processor topology](../experiments/processor-architecture/images/observed-processor-topology.svg)

The diagram represents the logical organization reported by Linux, together with the interpretation of the processor core types. It does not represent the physical placement of the cores on the semiconductor die.

The reported core and logical CPU identifiers are specific to the investigated execution environment.

### 4.3. Architectural widths

The designation x86-64 does not imply that every architectural resource has a width of 64 bits.

In particular, distinctions must be made between:

- General-purpose register width.
- Pointer representation width under a particular ABI.
- Supported virtual address width.
- Supported physical address width.

The reference processor supports 39-bit physical addresses and 48-bit virtual addresses.

![Architectural widths](images/architectural-widths.svg)

These widths determine architectural addressing capacities rather than the amount of physical memory installed in the computer.

The detailed interpretation of physical and virtual addresses belongs to the subsequent investigations of memory architecture and address translation.

### 4.4. Architectural capabilities

Processors implementing the x86-64 architecture may support different architectural extensions and capabilities.

Linux exposes information about recognized processor capabilities through utilities such as `lscpu`.

Examples include:

| Capability | Description |
|---|---|
| `lm` | Support for long mode. |
| `fpu` | Floating-point processing support. |
| `sse`, `sse2` | Streaming SIMD Extensions. |
| `avx`, `avx2` | Advanced Vector Extensions. |
| `fma` | Fused multiply-add instructions. |
| `syscall` | System-call instruction support. |
| `nx` | Non-executable memory protection support. |
| `vmx` | Intel hardware virtualization support. |

The reported capabilities reflect information recognized and exposed by the operating system.

The x86 `CPUID` instruction provides a machine-level mechanism for obtaining processor identification and capability information.

Its detailed operation will be investigated after establishing the necessary register and instruction concepts.

## 5. Processor Registers

### 5.1. Architectural notion of a register

A processor register is a named storage resource whose contents constitute part of the architectural state of a processor execution context.

At the architectural level:

- Registers have architectural identities.
- Registers hold bit representations of specified widths.
- Machine instructions access or modify register contents according to ISA rules.

For example, the contents of a 64-bit register might be represented in hexadecimal as:

```text
0x000000000000002A
```

This bit representation can be interpreted as the unsigned integer 42.

The bit representation must be distinguished from the value or entity it represents. Its interpretation depends on the operations and representational conventions involved.

### 5.2. Architectural and physical registers

An architectural register identity does not necessarily correspond to a fixed physical storage location within a processor.

Modern microarchitectures may employ register renaming mechanisms through which architectural register identities are associated with physical storage resources during execution.

![Architectural and physical registers](images/architectural-and-physical-registers.svg)

The architectural register is the resource specified by the ISA. Physical register storage belongs to its technological realization.

Unless otherwise specified, the term register in this document refers to an architectural register.

### 5.3. Registers and hardware execution contexts

Each hardware execution context maintains its own architectural register state.

Consequently, an architectural register name implicitly refers to a register belonging to a particular execution context.

For example, logical CPUs 0 and 1 of the reference processor belong to the same physical core but maintain distinct architectural register states.

![Registers and hardware execution contexts](images/registers-and-hardware-execution-contexts.svg)

An instruction modifying RAX on logical CPU 0 does not thereby modify RAX on logical CPU 1.

Independent architectural register states must be distinguished from the physical execution resources shared by hardware threads.

The preservation and restoration of register state during operating-system context switching will be investigated separately.

### 5.4. General-purpose registers in x86-64

In 64-bit mode, the conventional x86-64 architecture provides sixteen 64-bit general-purpose registers.

| Register | Historical designation |
|---|---|
| RAX | Accumulator |
| RBX | Base register |
| RCX | Count register |
| RDX | Data register |
| RSI | Source index |
| RDI | Destination index |
| RBP | Base pointer |
| RSP | Stack pointer |
| R8–R15 | Additional general-purpose registers |

![x86-64 general-purpose registers](images/x86-64-general-purpose-registers.svg)

The first eight registers have historical origins in earlier generations of the x86 architecture. The additional eight registers were introduced with the 64-bit extension.

Historical register designations do not necessarily impose restrictions on their use.

For example, RBX may hold an intermediate arithmetic result rather than a base address.

Nevertheless, particular machine instructions assign specific architectural roles to certain registers. RSP, for example, has architectural significance for stack-related instructions.

### 5.5. Responsibilities governing register usage

Register usage may be governed by architectural requirements, software interoperability conventions or program implementation decisions.

| Source | Example |
|---|---|
| Instruction Set Architecture | PUSH implicitly uses and modifies RSP. |
| Application Binary Interface | The System V AMD64 ABI uses RDI for the first ordinary integer or pointer argument of a function. |
| Program implementation | A programmer may select RBX to retain an intermediate computational result, subject to applicable constraints. |

![Responsibilities governing register usage](images/register-usage-responsibilities.svg)

Architectural requirements establish the behavior of machine instructions.

Application Binary Interfaces establish conventions that allow independently developed binary software components to interact correctly.

Program implementations make decisions within the constraints established by the ISA and applicable software conventions.

Not every convention encountered in assembly code is therefore a requirement imposed by the processor.


### 5.6. Overlapping register designations

In x86-64, different register names may designate overlapping portions of a general-purpose register. These designations do not identify independent storage resources.

| Designation | Bits of RAX | Width |
|---|---|---:|
| RAX | 63–0 | 64 |
| EAX | 31–0 | 32 |
| AX | 15–0 | 16 |
| AH | 15–8 | 8 |
| AL | 7–0 | 8 |

For example, if RAX contains `0x123456789ABCDEF0`, the corresponding representations are EAX = `0x9ABCDEF0`, AX = `0xDEF0`, AH = `0xDE` and AL = `0xF0`. Reading these portions does not modify the register.

| 64-bit | 32-bit | 16-bit | Low byte | High byte |
|---|---|---|---|---|
| RAX | EAX | AX | AL | AH |
| RBX | EBX | BX | BL | BH |
| RCX | ECX | CX | CL | CH |
| RDX | EDX | DX | DL | DH |
| RSI | ESI | SI | SIL | — |
| RDI | EDI | DI | DIL | — |
| RBP | EBP | BP | BPL | — |
| RSP | ESP | SP | SPL | — |
| R8–R15 | R8D–R15D | R8W–R15W | R8B–R15B | — |

These designations reflect the historical evolution of x86 and permit operations with different operand widths. The legacy high-byte registers have encoding restrictions when a REX prefix is present.

### 5.7. Effects of partial register writes

In 64-bit mode, ordinary writes to 8-bit and 16-bit general-purpose register destinations preserve the remaining bits. Writes to 32-bit general-purpose register destinations establish a 32-bit result and clear the upper 32 bits of the corresponding 64-bit register.

The following sequence was executed in the reference environment:

| Instruction executed | Observed RAX (hexadecimal) |
|---|---|
| `movabsq $0x123456789ABCDEF0, %rax` | `123456789ABCDEF0` |
| `movb $0x11, %al` | `123456789ABCDE11` |
| `movb $0x22, %ah` | `123456789ABC2211` |
| `movw $0x3344, %ax` | `123456789ABC3344` |
| `movl $0x55667788, %eax` | `0000000055667788` |

![Observed register writes](../experiments/processor-architecture/images/observed-register-writes.svg)

The last operation is therefore not simply a replacement of the lower 32 bits. Its zero-extension behavior is specified by the ISA. The observations are consistent with these architectural rules; they are not a proof for every possible instruction or implementation.

The procedure and original observations are retained in [E1 — Register Writes](../experiments/processor-architecture/results/e1-register-writes.md).

### 5.8. Instruction pointer

RIP is the 64-bit instruction pointer in x86-64. At an ordinary instruction boundary, its contents designate the virtual address at which instruction execution is to continue. RIP contains an address, not the instruction encoding itself.

For a successfully completed sequential instruction beginning at address $a$ and having length $\ell$ bytes, the next instruction address is $a+\ell$. Control-transfer instructions can establish a different next address. Exceptions may preserve the address of a faulting instruction for possible retry.

The address used during execution must be distinguished from the offset of the instruction in an executable file.

### 5.9. Status and control flags

RFLAGS contains architectural flags with status, control and system-related functions. The following status flags are relevant to arithmetic and comparison operations:

| Flag | Bit | Interpretation for ordinary addition |
|---|---:|---|
| CF | 0 | Carry out of the operand width |
| PF | 2 | Even parity of the low result byte |
| AF | 4 | Carry across the low four-bit boundary |
| ZF | 6 | Result is zero |
| SF | 7 | Most significant bit of the result |
| OF | 11 | Signed overflow |

The precise effect on flags depends on the instruction. For example, MOV does not modify these arithmetic status flags, whereas ADD establishes them according to its result.

For an eight-bit addition, `0xFF + 0x01` produces `0x00` with CF = 1 and OF = 0. In contrast, `0x7F + 0x01` produces `0x80` with CF = 0 and OF = 1. The same operation establishes both flags; the processor need not select a signed or unsigned interpretation before performing the addition.

Comparison instructions such as CMP establish flags from a subtraction without retaining the subtraction result in the destination. Conditional control-transfer instructions can use these flags to determine the next instruction address.

These examples describe architectural behavior. Experimental verification of flag transformations remains pending (E3).

## 6. Machine Instructions and Architectural State

### 6.1. Instructions as state transformations

Machine instructions produce transformations of architectural state according to the semantics established by the ISA.

Consider the following illustrative sequence of x86-64 assembly instructions, expressed using AT&T syntax:

```asm
movq $42, %rax
movq $10, %rbx
addq %rbx, %rax
```

The principal transformations of the contents of RAX and RBX are:

| Instruction executed | RAX | RBX |
|---|---:|---:|
| None | Unspecified | Unspecified |
| `movq $42, %rax` | 42 | Unspecified |
| `movq $10, %rbx` | 42 | 10 |
| `addq %rbx, %rax` | 52 | 10 |

The first two instructions establish particular register contents.

The third instruction adds the values represented by the contents of RAX and RBX and writes the resulting representation to RAX.

The contents of RBX remain unchanged.

This example illustrates the interpretation of machine instruction execution as a sequence of architectural state transformations.

The table represents only selected components of architectural state. Other effects, including changes to the instruction pointer and status flags, are deliberately omitted.

The example is conceptual and does not constitute experimental evidence of execution.


### 6.2. Assembly notation and machine encoding

Assembly notation is a symbolic representation of machine instructions. An assembler translates that notation into machine encodings, subject to the target ISA and assembler conventions.

For example, the instruction `movw $0x3344, %ax` was encoded in our executable as `66 b8 44 33`. Its architectural effect is to establish AX = `0x3344` while preserving the remaining bits of RAX.

The encoding, symbolic notation and architectural effect are distinct. A processor interprets the encoding; it does not interpret the assembly source text.

### 6.3. Instruction lengths and sequential execution

Unlike architectures with fixed-width instruction encodings, x86-64 supports variable-length instructions. The following encodings and addresses were observed in the reference executable:

| Virtual address | Assembly instruction | Encoding (hexadecimal) | Length (bytes) |
|---|---|---|---:|
| `0x401000` | `movabsq $0x123456789ABCDEF0, %rax` | `48 b8 f0 de bc 9a 78 56 34 12` | 10 |
| `0x40100a` | `movb $0x11, %al` | `b0 11` | 2 |
| `0x40100c` | `movb $0x22, %ah` | `b4 22` | 2 |
| `0x40100e` | `movw $0x3344, %ax` | `66 b8 44 33` | 4 |
| `0x401012` | `movl $0x55667788, %eax` | `b8 88 77 66 55` | 5 |
| `0x401017` | `movq $60, %rax` | `48 c7 c0 3c 00 00 00` | 7 |
| `0x40101e` | `movq $0, %rdi` | `48 c7 c7 00 00 00 00` | 7 |
| `0x401025` | `syscall` | `0f 05` | 2 |

The first seven instructions were observed to advance RIP by their respective lengths. The final instruction terminated the process through a Linux system call, so no subsequent user-space instruction pointer was observed.

![Observed sequential instruction execution](../experiments/processor-architecture/images/observed-sequential-instruction-execution.svg)

These particular encodings are observed assembler choices, not a claim that every equivalent assembly instruction has a unique encoding. Nonsequential execution through an explicit jump remains to be investigated experimentally in E2.

### 6.4. Byte order in instruction operands

The immediate operand of the first instruction occupies eight bytes, in increasing address order:

```text
f0 de bc 9a 78 56 34 12
```

These bytes represent `0x123456789ABCDEF0` in little-endian order: the least significant byte occupies the lowest address. More generally, an unsigned value represented by $n$ bytes $b_0,\ldots,b_{n-1}$ in increasing address order is $\sum_{i=0}^{n-1}b_i256^i$ under this convention.

Endianness concerns the representation of multibyte values, not reversal of an entire instruction encoding. The observations are consistent with the little-endian capability reported by `lscpu`.

### 6.5. Explicit and implicit architectural effects

An instruction may access resources that are not explicitly named in its assembly operands. For example, `addq %rbx, %rax` explicitly reads RBX and reads and writes RAX; it also modifies arithmetic status flags and ordinarily advances RIP. A description restricted to the explicit operands is not a complete description of architectural state transformation.

The experimental evidence for sequential execution is retained in [E2 — Sequential Instruction Execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md).

## 7. Native Programs and Their Execution Environments

This section introduces concepts encountered during the processor experiments. Their systematic investigation belongs to Area I of the roadmap.

### 7.1. Program representations and processes

An assembly source file, a relocatable object file and an executable file are different program representations. A process is an operating-system-managed execution entity, with an execution state and access to resources. Multiple processes may execute the same executable without sharing their entire execution state.

In the reference experiment, GNU `as` assembled `src/register-writes.s` into `build/register-writes.o`; GNU `ld` constructed `build/register-writes`. Linux established the process execution environment. The GNU Debugger (GDB) allowed inspection and modification of the stopped process's architectural state.

GDB's `starti` starts a new execution and stops at its first machine instruction. For our standalone executable this was `_start`; dynamically linked executables may initially execute loader instructions instead. The debugger's inferior is its managed execution entity, distinct from the persistent executable and from the debugger process itself.

### 7.2. Executable file layout and virtual addresses

ELF (Executable and Linkable Format) describes executable contents and loading requirements. The linker assigns virtual addresses according to its configuration. Linux establishes mappings from the executable's loadable program headers. ELF sections organize contents for linking and related purposes; segments describe loading and other runtime requirements. They are not necessarily in one-to-one correspondence.

Our executable was an ELF64 ET_EXEC file with entry point `0x401000`. The default GNU linker script used `0x400000` as the text-segment base and placed executable code after header placement and alignment. These addresses are linker choices, not x86-64 architectural requirements.

The observed loadable program headers were:

| File offset | Virtual address | File size | Memory size | Flags |
|---|---|---:|---:|---|
| `0x0000` | `0x400000` | 400 | 400 | R |
| `0x1000` | `0x401000` | 39 | 39 | R E |
| `0x2000` | `0x402000` | 48 | 48 | R |

File offsets identify positions in a file; virtual addresses identify positions in a process address space. The physical-address field in these ELF headers does not identify the actual physical RAM locations of the loaded program.

The first segment contains the ELF and program headers, the second contains `.text`, and the third contains `.note.gnu.property`. The latter is also described by NOTE and GNU_PROPERTY program headers. These descriptions do not imply additional copies of the bytes. GNU_STACK communicates stack permission requirements rather than specifying a loadable stack region; the source `.note.GNU-stack` marker is distinct from `.note.gnu.property`.

### 7.3. File-backed mappings and page granularity

Linux ordinarily establishes file-backed mappings rather than explicitly copying every segment into private physical storage at program startup. Physical backing may be established on demand. The processor performs address translation using operating-system-managed translation structures.

For the observed executable, each of the three loadable segments corresponds to a 4096-byte mapping:

| Virtual interval (end exclusive) | File offset | Permissions |
|---|---|---|
| `0x400000–0x401000` | `0x0000` | `r--p` |
| `0x401000–0x402000` | `0x1000` | `r-xp` |
| `0x402000–0x403000` | `0x2000` | `r--p` |

Here `r`, `w` and `x` designate read, write and execute permissions; `p` designates a private mapping, not necessarily exclusive physical backing.

![ELF loadable segments and mappings](../experiments/processor-architecture/images/elf-loadable-segments-and-mappings.svg)

If a file-backed region begins at file offset $o$ and virtual address $a$, corresponding bytes within that region have offsets $o+k$ and addresses $a+k$. In our executable, `xxd` and GDB established equality of all 39 machine-code bytes and the following 64 zero-valued bytes at file offset `0x1000` and virtual address `0x401000` respectively.

The declared code segment ends at `0x401027`, but its mapping ends at `0x402000`. Page-level permissions apply beyond the declared segment boundary. File padding, mapped bytes outside a declared segment and unmapped virtual address space are distinct notions. Only 64 of the 4057 bytes following the code within its mapped page were inspected; their equality does not establish the contents of the remaining bytes or their physical backing.

### 7.4. Stack and other process resources

The observed process also contained a writable, non-executable stack mapping from `0x7ffffffdd000` to `0x7ffffffff000` (136 KiB), kernel-provided `vvar` and `vdso` mappings, and a legacy `vsyscall` mapping. The `vvar` region provides kernel-maintained data, while the vDSO supplies user-space code for selected kernel-related services. No separate heap mapping was observed in this small program.

In x86-64, ordinary stack pushes decrease RSP. Stack growth toward lower numerical addresses is distinct from the graphical orientation of an address-space diagram. The initial stack contains startup information even when the program does not explicitly use stack instructions.

A separate run reported a soft stack resource limit of 8 MiB. A resource limit is not the size of an existing mapping, the amount of stack currently used, or the amount of resident physical memory. Linux may expand a stack mapping in response to a suitable memory access, subject to resource limits and other mapping constraints. Merely decreasing RSP does not itself establish a new mapping.

The evidence and detailed linker and mapping observations are retained in [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).

## 8. System Interaction, Exceptions and Termination

### 8.1. System calls

A system call is a mechanism through which a program requests an operating-system service. The x86-64 `syscall` instruction implements an architectural transfer of control to a configured privileged entry point. Linux establishes the conventions through which the requested service and its arguments are identified.

Our program ends with:

```asm
movq $60, %rax
movq $0, %rdi
syscall
```

Under the Linux x86-64 system-call ABI, RAX identifies the requested service and RDI holds its first argument. Number 60 identifies `exit`, which terminates the calling thread; in our single-threaded program this terminates the process. The argument zero specifies successful exit status. These numbers are Linux conventions, not instruction encodings or requirements of the ISA.

The first two instructions prepare register contents. The third initiates system interaction. This distinction is relative to the investigated execution environment: incidental operating-system services supporting computation do not make every computational instruction an explicit system interaction.

### 8.2. Execution beyond intended program contents

The processor does not recognize the end of an ELF section or the end of the programmer's intended instruction sequence as an implicit termination condition. If execution reaches accessible executable bytes beyond that sequence, the processor interprets them according to the ISA.

The observed padding at `0x401027` began with `00 00`, which encodes `addb %al, (%rax)`. In the supplementary experiment, GDB explicitly set RIP to `0x401027` and RAX to `0x3c`. This instruction attempted to access virtual address `0x3c`, which was not mapped.

The experiment simulated execution of padding without modifying the executable. It did not establish the exact layout of an executable rebuilt without its terminating system call.

### 8.3. Processor exceptions and operating-system signals

A processor exception is an architectural event associated with instruction execution. A page fault arises when a memory access cannot proceed under the current translation or protection state. Linux may resolve a page fault and retry the instruction, as in demand paging, or generate a signal when the access is invalid.

The experiment produced the following observations:

| Quantity | Observed value |
|---|---|
| Faulting instruction address (RIP) | `0x401027` |
| Attempted data address (`si_addr`) | `0x3c` |
| Signal number (`si_signo`) | 11 (`SIGSEGV`) |
| Signal code (`si_code`) | 1 (`SEGV_MAPERR`) |

The saved user-space RIP remained at the faulting instruction. This is consistent with the restartable nature of a page-fault exception; it does not mean that the processor executed no kernel instructions. GDB displayed the stopped user-space context, not the kernel's instruction pointer.

The processor exception and the operating-system signal are distinct mechanisms. The page-fault handling sequence is an architectural explanation of our observations, not a directly recorded kernel trace. Linux also defines `SEGV_ACCERR` for invalid permissions on a mapped object; that case has not yet been tested.

The signal information structure contains common fields and a union of signal-specific fields. GDB displays alternative interpretations of that shared storage; repeated values in unrelated union members do not establish independent facts about the signal.

### 8.4. Normal and abnormal process termination

The original instruction sequence terminated normally through the requested exit system call. The debugger-modified execution stopped upon SIGSEGV; resuming it with `continue` delivered the signal under the observed debugger configuration and resulted in abnormal termination.

![Normal and abnormal process termination](../experiments/processor-architecture/images/normal-and-abnormal-process-termination.svg)

The same executable therefore supported two observed execution paths, distinguished by their execution states and resulting operations. Linux manages process termination in both cases. The processor itself does not implement the Linux notion of a process lifecycle.

A conventional hosted C program may return from `main` because runtime startup machinery calls it and arranges termination after its return. Our standalone assembly entry point `_start` is not an ordinary function called by that machinery.

The original observations are retained in [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).

## 9. Architectural Responsibilities and Experimental Scope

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

The observed register transformations, sequential instruction execution, ELF loading correspondence and abnormal termination provide empirical support for the conceptual account in this chapter. The observations concern the reference environment and do not replace architectural specifications.

Experimental investigation of explicit nonsequential control transfer (E2) and status flag transformations (E3) remains pending. Detailed address translation, physical backing, privilege transitions, linking, stack organization and runtime mechanisms will be investigated in their respective roadmap areas.

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html).
- AMD, AMD64 Architecture Programmer's Manual.
- Linux, `lscpu(1)` manual page.
- [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).

- [E1 — Register Writes](../experiments/processor-architecture/results/e1-register-writes.md).
- [E2 — Sequential Instruction Execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md).
- [Supplementary — ELF Loading](../experiments/processor-architecture/results/supplementary-elf-loading.md).
- [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).
- [ELF Generic ABI — Program Header](https://gabi.xinuos.com/elf/07-pheader.html).
- Linux manual pages: `elf(5)`, `proc_pid_maps(5)`, `getrlimit(2)`, `syscall(2)`, `sigaction(2)`, `vdso(7)`.
- [GNU GDB documentation](https://sourceware.org/gdb/current/onlinedocs/gdb.html).
