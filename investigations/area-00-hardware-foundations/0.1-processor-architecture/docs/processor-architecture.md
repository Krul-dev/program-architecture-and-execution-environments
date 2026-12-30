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

![Architectural abstraction of a processor](../images/architectural-abstraction-of-a-processor.svg)

Understanding architectural behavior does not ordinarily require understanding every detail of its microarchitectural realization.

## 3. Physical Processor Organization

### 3.1. Processor packages, dies and cores

A processor package is the complete packaged physical hardware component containing the processor circuitry.

A processor package may contain one or more semiconductor dies.

A processor die is a piece of semiconductor material containing integrated circuitry.

A processor core is a hardware processing unit capable of executing machine instructions.

A processor package may contain multiple cores, together with other hardware resources and interconnection mechanisms.

![Processor hardware organization](../images/processor-hardware-organization.svg)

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

The original experimental evidence and its interpretation are retained in [Reference Processor Evidence](../results/lscpu.md).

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

![Observed processor topology](../images/observed-processor-topology.svg)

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

![Architectural widths](../images/architectural-widths.svg)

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

![Architectural and physical registers](../images/architectural-and-physical-registers.svg)

The architectural register is the resource specified by the ISA. Physical register storage belongs to its technological realization.

Unless otherwise specified, the term register in this document refers to an architectural register.

### 5.3. Registers and hardware execution contexts

Each hardware execution context maintains its own architectural register state.

Consequently, an architectural register name implicitly refers to a register belonging to a particular execution context.

For example, logical CPUs 0 and 1 of the reference processor belong to the same physical core but maintain distinct architectural register states.

![Registers and hardware execution contexts](../images/registers-and-hardware-execution-contexts.svg)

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

![x86-64 general-purpose registers](../images/x86-64-general-purpose-registers.svg)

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

![Responsibilities governing register usage](../images/register-usage-responsibilities.svg)

Architectural requirements establish the behavior of machine instructions.

Application Binary Interfaces establish conventions that allow independently developed binary software components to interact correctly.

Program implementations make decisions within the constraints established by the ISA and applicable software conventions.

Not every convention encountered in assembly code is therefore a requirement imposed by the processor.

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

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html).
- AMD, AMD64 Architecture Programmer's Manual.
- Linux, `lscpu(1)` manual page.
- [Reference Processor Evidence](../results/lscpu.md).
