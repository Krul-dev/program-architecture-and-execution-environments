# Processor Architecture

This chapter develops an architectural model of instruction execution on modern processors. It distinguishes the organization of a computer system, the specification of a Hardware Execution Context, the physical realization of that context and the architectural resources through which programs execute. We use x86-64 in 64-bit mode as our principal concrete example.

The emphasis is on conceptual understanding rather than the configuration of any particular computer. The [processor architecture experiments](../experiments/processor-architecture/README.md) complement the chapter with reproducible procedures, observations and interpretations. Examples in the chapter illustrate architectural rules; they are not experimental results unless explicitly identified as such.

## 1. Computer systems and architectural specifications

### 1.1. Organization of a computer system

A computer system includes resources for processing, storing information and interacting with its surroundings. These resources communicate through interconnection mechanisms. They need not correspond to physically separate devices: a processor package may, for example, contain memory controllers and input/output controllers in addition to processing cores.

![Computer system organization](images/computer-system-organization.svg)

**Computer architecture** concerns the organization of these resources and the interfaces and behavior through which they cooperate. We begin by studying the processing resources, and subsequently investigate the memory resources and other components on which their operation depends.

### 1.2. Interfaces, specifications and architectural contracts

Three related notions help us reason about the interaction of components:

| Notion | Meaning in this investigation |
|---|---|
| **Interface** | The mechanisms through which architectural components interact. |
| **Specification** | A description establishing relevant properties and behavior of a component or interface. |
| **Architectural Contract** | A specification establishing the requirements, responsibilities and guarantees governing interaction between architectural components. |

An architectural contract describes the properties upon which cooperating components may rely, subject to the conditions specified. It does not necessarily prescribe their internal organization. Here, *Architectural Contract* is our explanatory terminology; it is not a separate formal document that every architecture must provide.

![Architectural interaction](images/architectural-interaction.svg)

### 1.3. Independence of implementations

A common architectural contract makes it possible to develop different implementations of cooperating components independently, within the limits of that contract.

For software and processors, the Instruction Set Architecture is such an abstraction boundary. A software developer can reason about the operations available without needing to know the electrical circuits that realize them. A processor designer can change the internal organization while preserving the architecturally specified behavior.

![Independence of implementations](images/independence-of-implementations.svg)

This independence is relative to the common specification and its guarantees. Implementations may have different performance, power consumption, additional capabilities and behavior in circumstances left unspecified by the contract.

## 2. Hardware Execution Contexts and the Instruction Set Architecture

### 2.1. Hardware Execution Context

> A **Hardware Execution Context** is an architecturally identifiable hardware resource capable of executing an instruction stream and maintaining its associated architectural state.

The term is used here as a working abstraction. It identifies an execution resource from the perspective of software, independently of the physical implementation supporting that resource.

![Hardware Execution Contexts](images/hardware-execution-contexts.svg)

Distinguish the execution context (the resource), the instruction stream (the instructions executed through that resource) and its architectural state (the information maintained at a given point in execution). A physical processor can support several Hardware Execution Contexts, some of which share underlying processing resources.

### 2.2. Architectural State

> The **Architectural State** of a Hardware Execution Context is the state of that context as characterized by the architectural specification governing its operation.

For example, the architecturally visible contents of a register can be the same in different physical implementations or in different internal configurations of a single implementation.

![Architectural abstraction of state](images/architectural-abstraction-of-state.svg)

Architectural state should not be identified with the complete physical state of the processor. Internal buffers, physical register allocation, speculative results and other microarchitectural details ordinarily do not belong to the state described by the instruction semantics.

We also distinguish the state associated with an individual context from shared resources accessible to it. The effects of instruction execution can depend on information outside its local architectural registers, including memory contents and the configuration of the surrounding system.

### 2.3. Instruction Set Architecture

The **Instruction Set Architecture (ISA)** specifies the architecture of an instruction-executing resource as relevant to software. In particular, it establishes:

- Architectural resources, such as registers, and the configuration and operating states in which they are available.
- Machine instruction encodings and representations of their operands.
- Semantics of instructions: the effects of their execution and applicable conditions.
- Relevant mechanisms for accessing memory, interacting with system resources and controlling execution, including privilege restrictions.

![Instruction Set Architecture](images/instruction-set-architecture.svg)

The x86-64 ISA (Intel 64 or AMD64, with implementation-specific capabilities) is implemented by many modern desktop and laptop processors. The ISA is not a software layer through which instructions pass; rather, the specification establishes the behavior that the hardware must realize.

An ISA may define optional extensions. The instructions that software can actually use depend on what the implementation supports, the current execution mode and which features are enabled. On x86, instructions such as `CPUID` provide architectural mechanisms for discovering processor capabilities. The detailed identification of a particular system is an experimental matter.

### 2.4. Instruction execution as state transformation

An instruction induces a transformation on architectural state according to its specified semantics. We can represent a successful execution schematically as S → S′, given the instruction and its relevant inputs.

Consider the x86-64 instruction in AT&T syntax:

```asm
addq %rbx, %rax
```

The instruction adds the 64-bit contents of RBX to those of RAX and deposits the result in RAX. If RAX initially contains 42 and RBX contains 10, the resulting RAX contents represent 52. RBX is unchanged. The instruction also updates arithmetic status flags and, in ordinary sequential execution, the instruction pointer.

![Instruction-induced state transformation](images/instruction-induced-state-transformation.svg)

A transformation need not act exclusively on the local registers of the Hardware Execution Context. An instruction can read or modify accessible memory, or invoke an architecturally defined mechanism for system interaction.

![Architectural effects of instruction execution](images/architectural-effects-of-instruction-execution.svg)

The notation S → S′ is a useful abstraction, not a claim that local register contents always determine the next state uniquely. Memory, other execution contexts, asynchronous events and unspecified effects may also be relevant. The ISA establishes the permissible outcomes in the relevant conditions.

## 3. Physical realization of processing resources

### 3.1. Architecture and microarchitecture

Several levels of description contribute to the realization of a processor:

| Level | Principal concern |
|---|---|
| Instruction Set Architecture | The architectural resources and behavior exposed to software. |
| Microarchitecture | Internal organization of the resources and mechanisms implementing that architecture. |
| Digital circuit design | Logic, storage elements and interconnections realizing the microarchitecture. |
| Physical implementation | The physical realization of circuits, including semiconductor technology, layout and packaging. |

![Levels of processor realization](images/levels-of-processor-realization.svg)

These are useful perspectives rather than a complete classification of processor engineering. **Microarchitecture** addresses matters such as instruction decoding, execution units, scheduling, pipelines, internal register storage, caching and the mechanisms used to sustain execution. An architectural instruction may be decomposed into internal operations.

Different microarchitectures can implement a common ISA or a common subset of it, without being identical in their internal organization.

![ISA and microarchitecture](images/isa-and-microarchitecture.svg)

### 3.2. Processor packages, dies and cores

| Physical entity | Description |
|---|---|
| **Processor package** | The physical assembly containing the processor's semiconductor die or dies and the mechanisms connecting them to the surrounding system. |
| **Die** | A piece of semiconductor material on which integrated circuits are fabricated. |
| **Core** | A physical processing unit within a processor that contains the microarchitectural resources necessary to support instruction execution. |

A package can contain several dies; a die can contain several cores as well as other resources. A processor socket is the physical attachment/interface for a package on a system board; physical systems may also use soldered packages. The actual arrangement varies by implementation.

![Physical processor organization](images/physical-processor-organization.svg)

The diagram is a schematic organization, not a literal floor plan. A core is defined by its processing function, not by the number of architectural execution contexts it supports.

### 3.3. Hardware threads and logical CPUs

A **hardware thread** is a hardware-supported instruction-execution context, with separately maintained architectural state. In the terminology used here, each hardware thread provides a Hardware Execution Context.

A core can support one hardware thread or multiple hardware threads. With **simultaneous multithreading (SMT)**, instructions of multiple threads can make progress concurrently using some of the same core resources. Intel's Hyper-Threading is an implementation of this idea. Shared resources need not be duplicated for each hardware thread; some resources may also be partitioned or dedicated.

![Hardware threads within processor cores](images/hardware-threads-within-processor-cores.svg)

A **logical CPU** (also called a logical processor) is an execution resource recognized and identified by an operating system. In the usual case of an operating system running directly on the hardware, each available hardware thread is represented by one logical CPU. Firmware settings, disabled resources and virtualization may affect this correspondence.

![Hardware threads and logical CPUs](images/hardware-threads-and-logical-cpus.svg)

A logical CPU is thus not necessarily a physical core. A software thread is also not a hardware thread: the operating system may schedule a software thread on different logical CPUs over its lifetime. The scheduling policy is not part of the elementary instruction semantics.

### 3.4. Homogeneous and hybrid processor architectures

A homogeneous multicore processor contains cores of the same design or class. A hybrid processor combines different kinds of cores to accommodate different objectives, such as high single-thread performance and energy-efficient throughput.

For example, Intel uses the terms **Performance-core (P-core)** and **Efficient-core (E-core)** in certain hybrid processor families. Such cores can have different microarchitectures, performance characteristics and multithreading capabilities while supporting a common architectural instruction subset. Exact capabilities depend on the processor.

![Homogeneous and hybrid processor architectures](images/homogeneous-and-hybrid-architectures.svg)

For a processor with n cores, let hᵢ be the number of hardware threads supported and enabled on core i. The number of hardware execution contexts is then

```text
H = h₁ + h₂ + ... + hₙ
```

If every core has h enabled hardware threads, H = n × h. If all of them are exposed and available to a native operating system, the number of available logical CPUs equals H.

**Experimental illustration — processor topology.** On Linux, `lscpu` provides processor information, and `lscpu -e=CPU,CORE,SOCKET,ONLINE,MAXMHZ` displays logical CPU identifiers and their grouping. See the [reference processor's observed topology](../experiments/processor-architecture/results/lscpu.md) for the actual command outputs and their interpretation. That observation illustrates how cores and logical CPUs can be distinguished without assuming uniform core topology.

## 4. Architectural registers

### 4.1. Architectural registers and their contents

> An **Architectural Register** is a named storage resource whose contents constitute part of the Architectural State of a Hardware Execution Context.

Distinguish the register (resource), its architectural designation (name), its current contents (bit pattern) and the interpretation placed on those contents by instructions and software.

![Architectural register and contents](images/architectural-register-and-contents.svg)

A register does not intrinsically store a C data type. The same bit pattern may be interpreted as an integer, an address or another representation. Whether an address is meaningful or usable depends on further conditions.

### 4.2. Architectural and physical registers

An architectural register is specified by the ISA. A physical register is an internal storage resource used in a concrete implementation.

A microarchitecture may use **register renaming**, associating an architectural register with different physical registers over time. This enables multiple internal versions of a value and helps remove certain dependencies between instructions. The resulting architecturally visible state must still satisfy the instruction semantics.

![Architectural and physical registers](images/architectural-and-physical-registers.svg)

Different Hardware Execution Contexts have their own architectural register states. The same designation RAX, for example, may hold different values in two contexts even if the threads share a core.

![Registers and Hardware Execution Contexts](images/registers-and-hardware-execution-contexts.svg)

The internal storage layout and the number of physical registers need not correspond one-to-one with the register names provided by the ISA.

### 4.3. General-purpose registers in x86-64

In the conventional x86-64 general-purpose programming model, 64-bit mode provides sixteen 64-bit general-purpose registers (GPRs). The first eight extend historical x86 registers, and R8–R15 were added in the transition to x86-64. Further extensions, such as Intel APX, can provide additional registers on supporting implementations; we concentrate on the conventional set.

![x86-64 general-purpose registers](images/x86-64-general-purpose-registers.svg)

The historical names and familiar uses of the first eight are informative but are not exclusive assignments.

| Register | Historical name or familiar role |
|---|---|
| RAX | Accumulator; implicit operand in certain arithmetic instructions. |
| RBX | Base register. |
| RCX | Count register; implicit counter in certain instructions. |
| RDX | Data register; implicit operand/result in certain arithmetic instructions. |
| RSI | Source index; implicit source address in string instructions. |
| RDI | Destination index; implicit destination address in string instructions. |
| RBP | Base pointer; traditionally a stack frame pointer. |
| RSP | Stack pointer; implicit operand of stack operations. |
| R8–R15 | Additional general-purpose registers. |

The ISA, application binary interfaces (ABIs) and individual programs impose different kinds of requirements on register usage.

![Register usage responsibilities](images/register-usage-responsibilities.svg)

For example, the System V AMD64 ABI uses RDI for the first ordinary integer or pointer function argument passed in a GPR, while the ISA allows RDI to be used for general arithmetic. The agreement between caller and callee is an ABI requirement, not the intrinsic meaning of RDI.

The instruction `movq $42, %rsp` is architecturally permitted. It changes the bits in RSP; it does not establish a valid stack at address 42. Subsequent stack operations, calls or returns may malfunction. Compilers do modify RSP when organizing the stack; the important requirement is that they preserve the assumptions governing its use.

### 4.4. Overlapping register designations

Several names identify overlapping portions of the same architectural register. For RAX, EAX denotes the low 32 bits, AX the low 16 bits, AL the low 8 bits and AH bits 15–8.

![Overlapping register designations](images/overlapping-register-designations.svg)

| 64-bit | Low 32 bits | Low 16 bits | Low 8 bits | Bits 15–8 |
|---|---|---|---|---|
| RAX | EAX | AX | AL | AH |
| RBX | EBX | BX | BL | BH |
| RCX | ECX | CX | CL | CH |
| RDX | EDX | DX | DL | DH |
| RSI | ESI | SI | SIL | — |
| RDI | EDI | DI | DIL | — |
| RBP | EBP | BP | BPL | — |
| RSP | ESP | SP | SPL | — |
| R8 | R8D | R8W | R8B | — |
| R9 | R9D | R9W | R9B | — |
| R10 | R10D | R10W | R10B | — |
| R11 | R11D | R11W | R11B | — |
| R12 | R12D | R12W | R12B | — |
| R13 | R13D | R13W | R13B | — |
| R14 | R14D | R14W | R14B | — |
| R15 | R15D | R15W | R15B | — |

The high-byte registers AH, BH, CH and DH are legacy designations; they cannot be encoded in instructions using a REX prefix. The overlapping names reflect the historical evolution of x86, but their use is not merely a compatibility feature: smaller operands are useful for many computations and data representations.

![Reading overlapping register contents](images/reading-overlapping-register-contents.svg)

Reading one of these portions does not change the register. For example, if RAX is `0x123456789ABCDEF0`, then EAX is `0x9ABCDEF0`, AX is `0xDEF0`, AH is `0xDE` and AL is `0xF0`.

### 4.5. Partial register writes

In x86-64 64-bit mode, ordinary general-purpose register writes follow these rules:

| Destination size | Effect on the enclosing 64-bit register |
|---|---|
| 64 bits | Replace all 64 bits. |
| 32 bits | Replace the low 32 bits and clear the upper 32 bits to zero. |
| 16 bits | Replace the low 16 bits; preserve the remaining bits. |
| 8 bits | Replace the designated byte; preserve the remaining bits. |

![Partial register writes](images/partial-register-writes.svg)

The 32-bit case is especially important: writing to EAX is not simply replacing a portion of RAX while preserving all other bits.

The following sequence illustrates how the specified rules determine successive architectural values. It is a prediction based on instruction semantics; the same sequence was used in experiment E1.

![Register write sequence](images/register-write-sequence.svg)

**Experimental illustration — E1.** See [Register writes](../experiments/processor-architecture/results/e1-register-writes.md) for the source program, GDB procedure and observed register values, including the zero-extension caused by the 32-bit write.

### 4.6. Instruction pointer

> An **Instruction Pointer** is an architectural register whose contents designate the address at which instruction execution is to continue.

In x86-64 64-bit mode, this is RIP. It contains an address, not the bytes of the instruction located at that address. In ordinary sequential execution, an instruction at address p with length n bytes leads to continuation at p + n.

![Instruction pointer](images/instruction-pointer.svg)

RIP is not a general-purpose register and cannot be assigned using an ordinary `mov` with RIP as the destination. Control-transfer instructions and architectural events change it through specified mechanisms. A debugger can expose or modify its value using debugging facilities.

### 4.7. Status and control flags

The RFLAGS register contains status and control information. Arithmetic status flags indicate properties of certain operations and can be inspected or used by subsequent instructions. For the basic integer arithmetic model, the following flags are particularly important:

| Flag | Bit | Meaning for relevant arithmetic operations |
|---|---:|---|
| CF | 0 | Carry or borrow; relevant to unsigned arithmetic. |
| PF | 2 | Even parity of the low-order byte of the result. |
| AF | 4 | Carry or borrow across the low nibble boundary. |
| ZF | 6 | Result is zero. |
| SF | 7 | Sign bit of the result. |
| OF | 11 | Signed arithmetic overflow. |

![Arithmetic status flags](images/arithmetic-status-flags.svg)

The effect on each flag depends on the instruction: a flag may be updated, preserved or left undefined. RFLAGS also contains control and system flags, such as DF (direction), TF (trap) and IF (interrupt enable), subject to applicable architectural constraints.

Unsigned carry and signed overflow are distinct notions. Consider the results of adding one to two different 8-bit patterns:

![Carry and signed overflow](images/carry-and-signed-overflow.svg)

The result of an 8-bit addition is represented modulo 256. The first addition, 255 + 1, produces zero in eight bits and unsigned carry, but no signed overflow (−1 + 1 = 0). The second, 127 + 1, yields `0x80`: there is no unsigned carry, but 128 cannot be represented as a signed 8-bit two's-complement integer.

Status flags are also important for control flow. For example, a comparison with 10 sets ZF when the operands are equal, and `je` (jump if equal) consults that flag.

![Status flags and conditional control transfer](images/status-flags-and-conditional-control-transfer.svg)

These are architectural illustrations. The corresponding experiment on flags (E3) remains pending.

### 4.8. Other architectural register resources

The GPRs, RIP and RFLAGS form a useful initial model, not the whole register architecture.

![Architectural register organization](images/architectural-register-organization.svg)

| Category | Examples and purpose |
|---|---|
| Floating point and vector | x87 ST(0)–ST(7) (80-bit floating-point data); XMM (128 bits), YMM (256 bits) and ZMM (512 bits) vector registers, according to supported and enabled extensions. MXCSR contains vector floating-point control and status information. |
| Segment registers | CS, DS, SS, ES, FS, GS; segmentation and related addressing/privilege properties. In 64-bit mode, FS and GS bases remain especially relevant. |
| Control registers | CR0, CR2, CR3, CR4, CR8; processor configuration, fault information, translation and interrupt priority. |
| System table and task registers | GDTR, IDTR, LDTR, TR; references and state associated with system data structures. |
| Debug registers | DR0–DR3, DR6, DR7; hardware debugging mechanisms. |
| Model-specific registers | MSRs; architectural or implementation-specific configuration and status, with access rules. |

Access to many system registers is privileged. A later investigation will address their role in system software. Several vector designations overlap: for example, XMM0 names the low 128 bits of YMM0, which may itself name the low portion of ZMM0. Vector instructions often operate on multiple packed elements in one instruction (SIMD, single instruction, multiple data).

![Vector register operations](images/vector-register-operations.svg)

## 5. Machine instructions and architectural state

<a id="6-machine-instructions-and-architectural-state"></a>

### 5.1. Machine instruction representations

> A **Machine Instruction** is an encoded specification of an operation whose execution semantics are established by an Instruction Set Architecture.

Distinguish the machine instruction's encoding, its assembly-language representation, its specified semantics and its technological realization.

![Machine instruction representations](images/machine-instruction-representations.svg)

For example, the following assembly-language expressions can describe the same instruction (one possible encoding is shown):

| Representation | Contents |
|---|---|
| AT&T syntax | `addq %rbx, %rax` |
| Intel syntax | `add rax, rbx` |
| Machine code (hexadecimal bytes) | `48 01 D8` |
| Semantics (selected effect) | RAX ← (RAX + RBX) modulo 2⁶⁴ |

Assembly language allows a human-readable expression of machine instructions, together with labels, directives and other assembler constructs. An assembler generates machine-code representations. A disassembler interprets machine-code bytes as instructions, according to the assumed architecture, mode and instruction boundaries.

![Assembly and disassembly](images/assembly-and-disassembly.svg)

Disassembly need not recover the original source, labels, comments, directives or even a unique textual expression. Different assembly formulations and encodings can have equivalent architectural effects.

### 5.2. Instruction encoding and length

In x86-64, the encoding of an instruction may contain prefixes, opcode bytes, addressing information, displacement bytes and immediate operands. Which fields are present depends on the instruction and encoding form.

![x86-64 instruction encoding](images/x86-64-instruction-encoding.svg)

Consider the bytes `48 01 D8`:

- `48` is a REX prefix with W = 1, specifying 64-bit operand size for this form.
- `01` is the opcode for addition of a register source to a register/memory destination.
- `D8` is the ModR/M byte, providing operand selection.

![ModR/M byte](images/modrm-byte.svg)

Here the two-bit mod field is `11` (register-direct), the reg field `011` selects RBX and the r/m field `000` selects RAX, given this opcode and prefix.

The x86 instruction encoding is variable-length (one to fifteen bytes). By comparison, the A64 instruction set has fixed four-byte instructions. These are encoding properties; they are not determined simply by the width of general-purpose registers.

![Instruction encoding lengths](images/instruction-encoding-lengths.svg)

| Example (AT&T syntax) | Encoding (hexadecimal) | Length |
|---|---|---:|
| `nop` | `90` | 1 |
| `movb $0x11, %al` | `B0 11` | 2 |
| `addq %rbx, %rax` | `48 01 D8` | 3 |
| `movw $0x3344, %ax` | `66 B8 44 33` | 4 |
| `movl $0x55667788, %eax` | `B8 88 77 66 55` | 5 |
| `movabsq $0x123456789ABCDEF0, %rax` | `48 B8 F0 DE BC 9A 78 56 34 12` | 10 |

These are particular legal encodings, not general length rules for all instructions with the corresponding mnemonics.

### 5.3. Operand forms and byte order

An operand may be represented in several ways. For example, in AT&T syntax:

| Form | Example | Meaning |
|---|---|---|
| Immediate | `movq $42, %rax` | The instruction encodes a value. |
| Register | `movq %rbx, %rax` | The instruction identifies a register. |
| Memory | `movq (%rbx), %rax` | The instruction identifies an address computation; the operand is obtained from accessible memory. |

![Machine instruction operand forms](images/machine-instruction-operand-forms.svg)

The distinction between an address and the contents at that address will be fundamental in our study of memory.

For multi-byte values, **byte order** (endianness) describes the order in which the constituent bytes are placed at successive addresses. In little-endian order, the least significant byte is stored first; in big-endian order, the most significant byte is stored first.

![Byte order](images/byte-order.svg)

For a little-endian representation of an unsigned integer occupying n bytes, if bᵢ is the byte at offset i, the represented value is the sum of bᵢ × 256ⁱ over i = 0, …, n−1.

x86 uses little-endian order for multi-byte immediate and displacement fields and ordinary multi-byte memory values. The leading opcode and prefix bytes are separately defined encoding fields; we do not reverse the entire instruction.

![Encoding an immediate operand](images/encoding-an-immediate-operand.svg)

### 5.4. Explicit and implicit architectural effects

The distinction between explicit and implicit access is useful when reading instructions:

- **Explicit access:** Access to an architectural resource identified through an explicit operand of an instruction.
- **Implicit access:** Access to an architectural resource established by the instruction semantics without requiring its identification through an explicit operand.

Consider `addq %rbx, %rax`. RBX is explicitly read, and RAX is explicitly read and written. Arithmetic flags and the sequential instruction pointer are affected without being explicitly named.

![Explicit and implicit architectural effects](images/explicit-and-implicit-architectural-effects.svg)

Likewise, `pushq %rax` explicitly identifies RAX but implicitly modifies RSP and stores to the stack. `cmpq` sets arithmetic status flags without storing its subtraction result in its explicit operands.

Do not confuse architectural effects, whether explicitly or implicitly represented in the instruction, with internal mechanisms such as instruction decoding, micro-operation scheduling or physical register renaming.

![Architectural effects and internal mechanisms](images/architectural-effects-and-internal-mechanisms.svg)

### 5.5. Sequential instruction execution

If an ordinary instruction begins at address p and occupies n bytes, its encoding occupies the half-open address interval [p, p + n). After successful sequential execution, the next instruction begins at p + n.

![Sequential instruction execution](images/sequential-instruction-execution.svg)

On x86-64, n depends on the encoding. Starting at a symbolic address p, successive encodings of lengths 10, 2, 2, 4 and 5 occupy successive locations as shown below.

![Sequential instruction example](images/sequential-instruction-example.svg)

This architectural description does not require all internal operations to occur in sequential temporal order. Out-of-order or speculative processing may take place, subject to the architectural guarantees about observable effects.

**Experimental illustration — E2 (sequential execution).** See [Sequential instruction execution](../experiments/processor-architecture/results/e2-sequential-instruction-execution.md) for the actual addresses, instruction encodings and GDB observations of RIP and RAX. This record demonstrates the relationship between instruction lengths and sequential continuation in the reference executable.

### 5.6. Nonsequential instruction execution

An instruction sequence as represented in memory is distinct from the sequence actually executed. Control-transfer instructions modify the address at which execution continues, permitting unconditional transfers, conditional paths, repetition and function calls.

#### Unconditional control transfer

The `jmp` instruction changes the instruction pointer without requiring satisfaction of a condition. In this illustrative fragment, the second assignment to RAX is not executed.

```asm
    movq $10, %rax
    jmp destination
    movq $20, %rax
destination:
    movq $30, %rbx
```

![Unconditional control transfer](images/unconditional-control-transfer.svg)

For a relative control transfer, the destination is computed relative to the address following the control-transfer instruction. For example, the short jump encoded as `EB 05` has length 2 and signed displacement +5, so if it starts at p the destination is p + 2 + 5.

![Relative control transfer](images/relative-control-transfer.svg)

#### Conditional control transfer

A conditional jump chooses between a transfer destination and ordinary sequential continuation according to an architectural condition. In this example, the comparison sets flags and `je` uses ZF:

```asm
    cmpq $10, %rax
    je equal
    movq $0, %rbx
    jmp continuation
equal:
    movq $1, %rbx
continuation:
    nop
```

![Conditional execution paths](images/conditional-execution-paths.svg)

The same instruction representation supports different execution sequences depending on the architectural state.

#### Iteration through control transfer

A transfer to an earlier instruction can produce iteration. Consider:

```asm
    movq $3, %rcx
repeat:
    subq $1, %rcx
    jne repeat
    nop
```

![Iteration through control transfer](images/iteration-through-control-transfer.svg)

The predicted RCX values after successive subtractions are 2, 1 and 0. When zero is reached, ZF becomes 1 and the conditional transfer is not taken. The sequence continues to the instruction after `jne` rather than returning to `repeat`.

Function-call and return instructions are further control-transfer mechanisms; for a conventional near `call`, the return address is stored on the stack, and `ret` resumes execution at an address obtained from the stack. System calls, exceptions and interrupts also affect execution through architecturally established mechanisms and will be investigated separately.

The examples of unconditional and conditional transfers and iteration are **predictions based on ISA semantics**, not observations of completed experiments. The nonsequential part of E2 and the flag experiment E3 remain to be carried out.

#### Execution beyond the intended instruction sequence

<a id="66-execution-beyond-the-intended-instruction-sequence"></a>

The processor does not intrinsically recognize the end of an assembly source file or the end of the intended program. If execution proceeds sequentially beyond the programmer's intended last instruction, the processor attempts to interpret bytes at the continuation address, subject to the architectural access and decoding rules. Depending on those bytes and the execution conditions, this may result in additional operations or an exception.

For the observed reference executable, the [supplementary experiment on exceptions and signals](../experiments/processor-architecture/results/supplementary-exceptions-and-signals.md) provides a concrete illustration. The organization of the executable, memory mappings, system calls and process termination are addressed in [Virtual Memory Model](virtual-memory-model.md), [Native Program Architecture](native-program-architecture.md) and [System Interaction](system-interaction.md), rather than developed here.

## 6. Architectural foundations of processor execution

The ISA describes the architectural resources available to a Hardware Execution Context and the effects of executing instructions. A processor's microarchitecture and its physical realization implement those guarantees. A modern multicore processor can support multiple execution contexts with their own architectural states, while sharing underlying resources.

Registers and instruction execution are the initial basis for understanding native programs, but they are only one part of the architecture. The instructions must be obtained from memory, and instruction semantics may explicitly or implicitly access memory and other resources.

![Architectural foundations of processor execution](images/architectural-foundations-of-processor-execution.svg)

This leads to the next conceptual question:

> **What memory resources are accessible to a Hardware Execution Context, and how are those resources organized and addressed?**

We will develop that question in the investigation of the [Virtual Memory Model](virtual-memory-model.md).

## References

The conceptual diagrams and explanatory models in this chapter are original illustrations. For technological specifications, consult:

- Intel, [Intel® 64 and IA-32 Architectures Software Developer's Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html). Volume 1: basic architecture, programming environment and register organization; Volume 2: instruction formats and individual instruction semantics; Volume 3: system programming, multiprocessor facilities and exceptions.
- Intel, [Performance Hybrid Architecture](https://www.intel.com/content/www/us/en/developer/articles/technical/hybrid-architecture.html) and [Advanced Performance Extensions (APX)](https://www.intel.com/content/www/us/en/developer/articles/technical/advanced-performance-extensions-apx.html). Examples of implementation classes and ISA extensions, respectively.
- AMD, [AMD64 Architecture Programmer's Manual, Volume 1: Application Programming](https://docs.amd.com/api/khub/documents/sfvvekC9mDflu6vd3R0NXA/content). General-purpose, floating-point and vector programming models.
- Arm, [The A64 ISA and compilers](https://developer.arm.com/community/arm-community-blogs/b/architectures-and-processors-blog/posts/the-a64-isa-and-compilers). Fixed-length A64 instruction encoding.
- [System V AMD64 ABI specification](https://gitlab.com/x86-psABIs/x86-64-ABI). Calling conventions and register responsibilities.
- [Processor architecture experiments](../experiments/processor-architecture/README.md): the evidence and reproduction guidance for observations made during this investigation.
