# Educational roadmap

This is the accepted working roadmap for investigating program architecture and execution environments. It organizes the topics around architectural responsibilities and technological mechanisms rather than treating languages as mutually exclusive architectural categories.

The introductory hardware area and explicit ABI investigation establish prerequisites for the original scope. Compilation, interpretation and just-in-time compilation are mechanisms that can coexist.

![Architecture of the investigation](../images/roadmap/architecture-of-the-investigation.svg)

## Area 0 — Hardware Foundations

Establish the minimum computer architecture knowledge required to understand native program execution. Comprehensive digital electronics, processor microarchitecture, pipelining and cache optimization are outside the initial scope.

| Milestone | Subject | Principal concepts |
|---|---|---|
| 0.1 | Processor architecture | Registers, instruction pointer, processor state, ISA |
| 0.2 | Memory architecture | Addressable memory, addresses, value representations, memory access |
| 0.3 | Instruction execution | Machine instructions, control flow, function-call instructions |
| 0.4 | Execution privileges | User mode, kernel mode, exceptions, interrupts |
| 0.5 | Address translation | Physical and virtual addresses, MMU, page tables |

**Completion criterion:** Understand the technological resources and mechanisms available to operating systems and native code.

## Area I — Architecture of Native Compiled Programs

Reference technologies: C, GCC, GNU Binutils, Linux, ELF, and the System V AMD64 ABI.

### I.1 — Program representation and translation

| Milestone | Subject |
|---|---|
| I.1.1 | C source code and translation units |
| I.1.2 | Compilation into assembly language |
| I.1.3 | Assembly into machine code |
| I.1.4 | Object files, symbols and relocations |
| I.1.5 | Linking and executable construction |
| I.1.6 | ELF executable structure |

![Native program translation](../images/roadmap/native-program-translation.svg)

### I.2 — Programs, processes and execution environments

| Milestone | Subject |
|---|---|
| I.2.1 | Programs and processes |
| I.2.2 | Process creation and program loading |
| I.2.3 | Process virtual address spaces |
| I.2.4 | ELF sections and loadable segments |
| I.2.5 | Memory mappings and access permissions |
| I.2.6 | Process execution state |

Distinguish the executable representation from the organization of the execution environment.

### I.3 — Data representation and memory organization

| Milestone | Subject |
|---|---|
| I.3.1 | Representation of C objects |
| I.3.2 | Storage duration, scope and lifetime |
| I.3.3 | Initialized and uninitialized data |
| I.3.4 | Read-only data |
| I.3.5 | Addresses, pointers and alignment |
| I.3.6 | Arrays, structures and unions |

Distinguish C semantic properties from particular memory-region implementations.

### I.4 — Function execution and the stack

| Milestone | Subject |
|---|---|
| I.4.1 | Application Binary Interfaces |
| I.4.2 | Calling conventions |
| I.4.3 | Argument passing and return values |
| I.4.4 | Stack organization |
| I.4.5 | Activation records and stack frames |
| I.4.6 | Register preservation |
| I.4.7 | Recursion and nested function execution |
| I.4.8 | Compiler optimization and frame elimination |

### I.5 — Dynamic memory management

| Milestone | Subject |
|---|---|
| I.5.1 | Memory management responsibilities |
| I.5.2 | Memory resource acquisition |
| I.5.3 | Linux memory interfaces: brk, mmap, munmap |
| I.5.4 | Heap organization |
| I.5.5 | Memory allocation interfaces: malloc, calloc, realloc, free |
| I.5.6 | Internal allocator mechanisms |
| I.5.7 | Fragmentation and allocation metadata |
| I.5.8 | Object lifetime and memory management errors |

![Memory management responsibilities](../images/roadmap/memory-management-responsibilities.svg)

Consider implementing a small allocator over a preallocated pool, independently of OS resource acquisition.

### I.6 — System interaction and runtime infrastructure

| Milestone | Subject |
|---|---|
| I.6.1 | System calls and operating system interfaces |
| I.6.2 | C standard library and system libraries |
| I.6.3 | Static linking |
| I.6.4 | Dynamic linking and shared libraries |
| I.6.5 | Dynamic loader |
| I.6.6 | Program startup and initialization |
| I.6.7 | Program termination and resource release |

### I.7 — Hosted and freestanding execution

| Milestone | Subject |
|---|---|
| I.7.1 | Hosted and freestanding C implementations |
| I.7.2 | Execution without the C standard runtime |
| I.7.3 | Execution without a host operating system |
| I.7.4 | Architectural responsibilities of kernels and bare-metal programs |
| I.7.5 | Consolidation of native execution architecture |

Distinguish the C standard's hosted/freestanding classification from the technological distinction between OS-hosted and bare-metal execution.

**Completion criterion:** Explain the progression from C source to a running Linux process, identifying compiler, assembler, linker, loader, runtime libraries, OS and hardware responsibilities.

## Area II — Architecture of Interpreted Programs

Reference implementations: standard Lua and CPython.

### II.1 — Foundations of interpreter architecture

| Milestone | Subject |
|---|---|
| II.1.1 | The interpreter as a native program |
| II.1.2 | Execution environments established by programs |
| II.1.3 | Lexical analysis and parsing |
| II.1.4 | Abstract syntax trees and intermediate representations |
| II.1.5 | Direct evaluation and bytecode execution |
| II.1.6 | Virtual instruction sets and instruction dispatch |

### II.2 — Lua execution architecture

| Milestone | Subject |
|---|---|
| II.2.1 | Organization of the Lua implementation |
| II.2.2 | Lua state and execution environment |
| II.2.3 | Source compilation and bytecode |
| II.2.4 | Lua virtual machine instructions |
| II.2.5 | Runtime values and type tags |
| II.2.6 | Tables, references and object identity |
| II.2.7 | Variable bindings and environments |
| II.2.8 | Function prototypes and closures |
| II.2.9 | Upvalues and captured variables |
| II.2.10 | Virtual registers, stacks and function calls |
| II.2.11 | Memory allocation and garbage collection |
| II.2.12 | C API, embedding and native functions |
| II.2.13 | System interaction |

### II.3 — CPython execution architecture

| Milestone | Subject |
|---|---|
| II.3.1 | Organization of CPython |
| II.3.2 | Parsing, ASTs and code objects |
| II.3.3 | Bytecode and instruction execution |
| II.3.4 | Python object representations |
| II.3.5 | Types, references and object identity |
| II.3.6 | Namespaces and variable bindings |
| II.3.7 | Functions, closures and execution frames |
| II.3.8 | Reference counting and garbage collection |
| II.3.9 | Internal memory allocators |
| II.3.10 | Native extensions and system interaction |
| II.3.11 | Comparison with Lua |

Tie implementation-specific claims to selected versions.

### II.4 — Consolidation of interpreter architecture

![Interpreted execution architecture](../images/roadmap/interpreted-execution-architecture.svg)

**Completion criterion:** Relate execution of Lua and Python expressions to internal representations and native mechanisms employed by the implementations.

## Area III — Architecture of Managed Runtime Environments

Reference technologies: Java, JVM specification, and HotSpot.

| Milestone | Subject | Principal concepts |
|---|---|---|
| III.1 | Java program translation | Compilation, class files, bytecode |
| III.2 | JVM specification | Abstract machine and implementation requirements |
| III.3 | Class lifecycle | Loading, linking, verification, initialization |
| III.4 | Runtime data areas | JVM stacks, heap, method area, execution state |
| III.5 | Runtime representations | Objects, classes, references |
| III.6 | Method execution | Invocation, frames, operand stacks |
| III.7 | Memory management | Allocation and garbage collection |
| III.8 | Bytecode interpretation | Instruction execution |
| III.9 | Just-in-time compilation | Runtime profiling and native code generation |
| III.10 | Runtime optimization | Speculative optimization and deoptimization |
| III.11 | Native interfaces | JNI and host operating system interaction |
| III.12 | HotSpot architecture | Implementation-specific organization |
| III.13 | Consolidation | JVM specification versus technological realization |

**Completion criterion:** Understand the relationship between Java language semantics, JVM specifications and a concrete implementation.

## Area IV — Comparative Architectural Synthesis

| Milestone | Subject |
|---|---|
| IV.1 | Program representations and translation mechanisms |
| IV.2 | Native and virtual instruction sets |
| IV.3 | Execution environments and abstraction boundaries |
| IV.4 | Value and object representations |
| IV.5 | Variable bindings and environments |
| IV.6 | Function execution mechanisms |
| IV.7 | Memory management responsibilities |
| IV.8 | Computation and System Interaction |
| IV.9 | Runtime services and technological dependencies |
| IV.10 | Portability and implementation independence |
| IV.11 | General architectural synthesis |

**Completion criterion:** Compare architectures without relying on a rigid compiled-versus-interpreted language classification.

![Function execution mechanisms](../images/roadmap/function-execution-mechanisms.svg)

## Experimental methodology

Introduce tools when relevant rather than beginning with a separate tools course.

| Instrument | Purpose |
|---|---|
| gcc | Control/examine compilation stages |
| as | Assembly |
| ld | Linking |
| readelf | ELF structures |
| objdump | Instructions and object files |
| nm | Symbols |
| gdb | Execution and processor state |
| strace | System calls |
| /proc | Linux process resources |
| luac | Lua bytecode |
| Python dis | CPython bytecode |
| javac | Java compilation |
| javap | Class files and bytecode |

![Experimental investigation workflow](../images/roadmap/experimental-investigation-workflow.svg)

Complement experiments with authoritative documentation and source code; observed implementation behavior alone does not establish language semantics.

## Principal conceptual threads

| Thread | Central question |
|---|---|
| Representation | How are computational objects technologically represented? |
| Evaluation | Through which mechanisms are expressions evaluated? |
| Execution state | What information must an execution environment maintain? |
| Resource management | Which component manages each resource? |
| Architectural responsibility | Which component realizes each mechanism? |
| Abstraction | Which properties belong to language, implementation, runtime, OS or hardware? |

Prioritize independent reasoning and conceptual understanding over the number of completed topics. Keep this educational investigation separate from other StatHub and AI Context Management development work.
