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

## 4. Architectural Capabilities and the Reference Processor

### 4.1. Architectural capabilities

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

### 4.2. Reference processor identification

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
| Byte order | Little-endian |

The generation and microarchitecture names above are manuscript identifications, separate from the Linux observations. The original experimental evidence and its interpretation are retained in [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).

For the distinction between register, pointer and address widths and the values reported for this processor, see [Virtual Memory Model](virtual-memory-model.md#1-architectural-widths).

### 4.3. Observed processor topology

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

Independent architectural register states must be distinguished from the physical execution resources shared by hardware threads.

The preservation and restoration of register state during operating-system context switching will be investigated separately.

**Reference-machine example.** See the [observed processor topology](../experiments/processor-architecture/results/lscpu.md).

For example, logical CPUs 0 and 1 of the reference processor belong to the same physical core but maintain distinct architectural register states.

![Registers and hardware execution contexts](images/registers-and-hardware-execution-contexts.svg)

An instruction modifying RAX on logical CPU 0 does not thereby modify RAX on logical CPU 1.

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

#### Reference experiment E1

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

The encoding, symbolic notation and architectural effect are distinct. A processor interprets the encoding; it does not interpret the assembly source text.

**Reference executable.** For example, the instruction `movw $0x3344, %ax` was encoded in our executable as `66 b8 44 33`. Its architectural effect is to establish AX = `0x3344` while preserving the remaining bits of RAX.

### 6.3. Instruction lengths and sequential execution

Unlike architectures with fixed-width instruction encodings, x86-64 supports variable-length instructions.

#### Reference experiment E2

The following encodings and addresses were observed in the reference executable:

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

The experimental evidence for sequential execution is retained in [E2 — Sequential Instruction Execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md).

### 6.4. Byte order in instruction operands

The immediate operand of the first instruction in the E2 table occupies eight bytes, in increasing address order:

```text
f0 de bc 9a 78 56 34 12
```

These bytes represent `0x123456789ABCDEF0` in little-endian order: the least significant byte occupies the lowest address. More generally, an unsigned value represented by $n$ bytes $b_0,\ldots,b_{n-1}$ in increasing address order is $\sum_{i=0}^{n-1}b_i256^i$ under this convention.

Endianness concerns the representation of multibyte values, not reversal of an entire instruction encoding. The observations are consistent with the little-endian capability reported by `lscpu`.

### 6.5. Explicit and implicit architectural effects

An instruction may access resources that are not explicitly named in its assembly operands. For example, `addq %rbx, %rax` explicitly reads RBX and reads and writes RAX; it also modifies arithmetic status flags and ordinarily advances RIP. A description restricted to the explicit operands is not a complete description of architectural state transformation.

### 6.6. Execution beyond the intended instruction sequence

The processor does not recognize the end of an ELF section or the end of the programmer's intended instruction sequence as an implicit termination condition. If execution reaches accessible executable bytes beyond that sequence, the processor interprets them according to the ISA.

See [Virtual Memory Model](virtual-memory-model.md#3-file-backed-mappings-and-page-granularity) for the mapped bytes beyond the code segment and [System Interaction](system-interaction.md#execution-beyond-intended-program-contents) for the supplementary experiment involving those bytes.

## 7. Experimental Scope

Experimental investigation of explicit nonsequential control transfer (E2) and status flag transformations (E3) remains pending.

For the division of responsibilities among the ISA, processor and software components, see [Native Program Architecture](native-program-architecture.md#5-architectural-responsibilities-and-experimental-scope).

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html).
- AMD, AMD64 Architecture Programmer's Manual.
- Linux, `lscpu(1)` manual page.
- [Reference Processor Evidence](../experiments/processor-architecture/results/lscpu.md).
- [E1 — Register Writes](../experiments/processor-architecture/results/e1-register-writes.md).
- [E2 — Sequential Instruction Execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md).
- [Supplementary — Exceptions and Signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md).
