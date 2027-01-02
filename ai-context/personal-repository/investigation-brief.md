# Computer Science Foundations — Program Architecture and Execution Environments

## 1. Context and motivation

This chat constitutes an independent educational investigation within the AI Context Management Project.

During our investigation in the chat “Quarto, Pandoc and Lua — Document Processing Architecture”, we began discussing the operational semantics of programming languages and the technological mechanisms through which they are realized.

In particular, we investigated:

- Lua value representations and type tags.
- Variable bindings and environments.
- References to computational objects.
- The representation of functions, closures and upvalues.
- Differences between native machine instructions and virtual machine instructions.
- Memory organization and management.
- The architectural differences between hosted and freestanding programs.

These discussions revealed the need for a more systematic understanding of the computer science foundations underlying modern programming languages and their execution environments.

I have previous experience with C and C++, as well as some knowledge of x86-64 assembly. I also have practical experience with Python, R and other higher-level languages. However, I want to develop a more systematic understanding of the architectures and mechanisms underlying these technologies, rather than continuing to acquire this knowledge primarily through their use.

## 2. Principal objective

To develop a systematic understanding of program architecture and execution environments, particularly the technological mechanisms through which programming language semantics are realized.

The investigation should establish connections between programming language constructs, their operational semantics, their implementation mechanisms and the underlying computer architecture.

## 3. Preliminary scope

### Area I — Architecture of native compiled programs

Use C and Linux on x86-64 as the principal reference technologies.

Investigate:

- Physical and virtual memory.
- Executable files and the ELF format.
- Compilation, assembly, linking and loading.
- Programs and processes.
- Process address spaces.
- Code segments and executable instructions.
- Initialized, uninitialized and read-only data.
- Stack organization.
- Function calls, calling conventions and activation records.
- Heap organization and dynamic memory allocation.
- Memory resource acquisition and internal memory management.
- Static and dynamic linking.
- Shared libraries.
- Runtime libraries and startup mechanisms.
- System calls and operating system interfaces.
- Hosted and freestanding execution environments.

Distinguish carefully between the responsibilities of the compiler, linker, loader, runtime libraries, operating system and hardware.

### Area II — Architecture of interpreted programs

Use standard Lua and CPython as the principal reference implementations.

Investigate:

- The interpreter as a native compiled program.
- The execution environments established by interpreters.
- Parsing and intermediate representations.
- Abstract syntax trees.
- Bytecode compilation.
- Virtual machine instructions.
- Instruction dispatch and execution.
- Runtime value representations.
- Tagged values and boxed objects.
- Variable bindings and environments.
- Object identity, references and aliasing.
- Function representations.
- Closures and captured variables.
- Virtual machine stacks and native execution stacks.
- Memory allocation and garbage collection.
- Native functions and foreign function interfaces.
- Interaction with the host operating system.

Use Lua as the initial reference implementation because of its relatively compact architecture and its accessibility to someone familiar with C.

Subsequently, investigate CPython to understand the additional abstraction and object-management mechanisms introduced by its architecture.

Where appropriate, examine the actual C source code of these implementations.

### Area III — Architecture of managed runtime environments

Use Java and the Java Virtual Machine as the principal reference technologies.

Investigate:

- Java source code compilation.
- Class files and JVM bytecode.
- Class loading, linking and initialization.
- Bytecode verification.
- JVM runtime data areas.
- Object and class representations.
- Method invocation.
- JVM stacks and native method stacks.
- Memory allocation and garbage collection.
- Bytecode interpretation.
- Just-in-time compilation.
- Native machine code generation during execution.
- Runtime optimization.
- Native interfaces.
- Interaction between the JVM and its host operating system.

Distinguish the requirements of the JVM specification from the architectural decisions of particular JVM implementations, such as HotSpot.

### Area IV — Comparative architectural synthesis

After investigating the preceding architectures, develop a comparative understanding of:

- Native machine instructions and virtual machine instructions.
- Compilation and interpretation.
- Ahead-of-time and just-in-time compilation.
- Native and virtual execution environments.
- Language-level and implementation-level memory models.
- Runtime services.
- Memory management responsibilities.
- Portability.
- Technological abstraction layers.
- Interactions between execution environments.

Do not assume that compiled, interpreted and managed-runtime languages constitute mutually exclusive categories. Investigate the actual mechanisms employed by particular language implementations.

## 4. Established conceptual distinctions

The investigation should benefit from the conceptual distinctions developed in the AI Context Management Project and, particularly, in the chat “Quarto, Pandoc and Lua — Document Processing Architecture”.

### 4.1. Computation and System Interaction

We distinguish between:

- **Computation:** Activities concerned with the construction, evaluation and manipulation of objects within an execution environment.
- **System Interaction:** Activities through which an execution environment accesses, manipulates or communicates with resources beyond its own boundaries.

This is working terminology for our investigation, rather than a claim that it constitutes a standardized or exhaustive computer science classification.

The distinction is relative to the execution environment under investigation.

A single programming language instruction may involve both computational activities and system interactions.

Distinguish explicit interactions with other system resources from incidental technological services supporting the execution of computational activities.

### 4.2. Levels of technological investigation

Clearly distinguish:

1. The semantics specified by a programming language.
2. The mechanisms provided by a particular implementation.
3. The interfaces provided by the host operating system.
4. The configuration of the surrounding system.

Introduce additional architectural levels, such as hardware, application binary interfaces and runtime libraries, when necessary.

Do not attribute implementation-specific properties to the programming language itself.

### 4.3. Memory management responsibilities

Distinguish between:

- **Memory resource acquisition:** Establishing control over memory resources that were not previously available to the execution environment.
- **Internal memory management:** Organizing, allocating and releasing storage within memory resources already under the control of the execution environment.

This is a distinction concerning architectural responsibility, rather than the distinction between static and dynamic allocation.

For example, a hosted program may need to interact with its host operating system to acquire additional memory resources. However, it can manage allocations within previously acquired memory without necessarily interacting with the operating system.

Similarly, an operating system kernel or bare-metal program can implement dynamic allocation mechanisms within memory resources already under its control.

### 4.4. Syntax, semantics and technological realization

Distinguish between:

- Syntactic properties of programming language expressions.
- Their specified semantics.
- Their internal representations.
- The technological mechanisms through which they are evaluated or executed.

Where relevant, preserve our established distinction between syntactically free or bound variables and environmentally free or bound variables.

### 4.5. Philosophical considerations

My broader philosophical investigation of nominal objects, ideal objects, interpretation and expression motivates some of these distinctions.

However, this educational investigation should primarily concentrate on computer science and technological architecture.

Do not force philosophical interpretations into every technical discussion. Where philosophical considerations are relevant, distinguish them from established computer science terminology and technological facts.

Do not attempt to formalize my foundational philosophical notions using mathematical notation, since their intended purpose is to provide a philosophical foundation for the investigation of formal languages themselves.

## 5. Investigation methodology

Proceed incrementally and prioritize conceptual understanding over rapid coverage.

For each topic, where appropriate:

1. Introduce the relevant established terminology and definitions.
2. Explain the architectural mechanisms.
3. Distinguish language specifications from implementation decisions.
4. Develop small, independent and reproducible experiments.
5. Formulate predictions before executing the experiments.
6. Examine and interpret the observed results.
7. Consult authoritative documentation and implementation source code.
8. Consolidate the acquired knowledge.

I want to understand these mechanisms sufficiently well to reason about them independently, rather than merely learn how to use the corresponding technologies.

Use my familiarity with C and x86-64 assembly as a foundation whenever appropriate.

Prefer small experiments that I can execute and investigate manually before delegating more extensive experimental or documentation activities to AI coding agents.

Clearly distinguish experimentally verified observations, documented technological facts, simplified explanatory models and provisional interpretations.

Use established computer science terminology whenever possible. When proposing additional terminology or classifications, explicitly identify them as proposals.

## 6. Documentation and diagrams

Use Markdown as the default format for investigation notes and experimental reports. Follow the [approved diagram conventions](../stathub-diagram-branding/diagram-conventions.md), which supersede the original Section 6.

The educational text in `foundations/` should ordinarily maintain a consolidated conceptual reference for each subject, incrementally developed as the investigation progresses. Its organization should be determined by the conceptual relationships and intended use of the accumulated knowledge, rather than necessarily reproducing the chronological organization of the investigative activities. Experimental evidence and graphical resources should remain separately organized and be referenced from the conceptual document when appropriate.

This is a default organizational convention, not a prohibition against maintaining multiple reference documents when the scope or complexity of a subject justifies them.

## 7. Relationship with other investigations

This educational investigation is independent of the StatHub Quarto Templates implementation, the Portable AI Context Framework development roadmap, and the Quarto, Pandoc and Lua document processing investigation. They may benefit from shared intellectual resources, but work here does not authorize changes to their roadmaps, repositories or architectural decisions.

## 8. Current starting point

The roadmap review has been accepted and the user authorized preparation of a new repository for this investigation. Begin with Area 0, Milestone 0.1, then progress to native compiled C programs on Linux before Lua, CPython and Java. See the [roadmap](../planning/roadmap.md) and [current status](../planning/status.md). Consult the current status record for progress since this starting point.

Sections 1–5 preserve the supplied starting prompt. Sections 6–8 reflect the amended diagram requirements and subsequent authorization to begin this separate investigation.
