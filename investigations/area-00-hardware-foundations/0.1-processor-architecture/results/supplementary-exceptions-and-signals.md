# Supplementary investigation — Exceptions, signals and process termination

**Milestone:** 0.1 — Processor architecture  
**Status:** Observations completed; detailed privilege and exception mechanics deferred.  
**Acquisition:** 2026-12-30, using GNU Binutils 2.47 and GDB 18.1.

## 1. Objective

Investigate whether reaching the end of the intended machine-code sequence automatically terminates a program. Distinguish the architectural instruction-execution mechanism, a fault during memory access, an operating-system signal, and the debugger's management of a stopped inferior.

The experiment follows [E2](e2-sequential-instruction-execution.md) and [ELF loading](supplementary-elf-loading.md).

## 2. Experimental design and prediction

The normal program terminates with an explicit Linux exit system call. The code occupies 39 bytes, beginning at virtual address `0x401000`; the final instruction is `syscall` at `0x401025`. Prior inspection established that the bytes at `0x401027` are zero, within the executable mapping.

Instead of changing the assembly source or rebuilding the executable, the experiment changes the inferior's register state with GDB:

```gdb
starti
set $rax = 0x3c
set $rip = 0x401027
x/i $rip
si
```

The value 0x3c (60) reproduces the value of RAX immediately before the exit system call. Setting RIP directly bypasses the normal execution sequence and positions execution immediately after the last instruction. This is a controlled simulation of falling through after the intended code, not a run of a newly assembled program with the syscall removed.

The two zero bytes are decoded, in this context, as `add %al,(%rax)`: a byte addition to the memory operand addressed by RAX. With RAX set to 0x3c, the operand lies at virtual address 0x3c, outside all the mappings recorded in the earlier snapshot.

**Prediction:** The processor attempts the instruction, but its memory access cannot be satisfied; Linux reports a segmentation-violation signal. GDB initially stops rather than immediately losing the inferior. Continuing with normal signal delivery should result in termination.

## 3. Observations

### 3.1. Attempted execution of bytes beyond the intended code

```text
(gdb) starti
Starting program: [absolute path]/build/register-writes

Program stopped.
_start () at src/register-writes.s:5
5           movabsq $0x123456789ABCDEF0, %rax
1: x/i $rip
=> 0x401000 <_start>:   movabs $0x123456789abcdef0,%rax
2: /x $rip = 0x401000
3: /x $rax = 0x0
(gdb) set $rax = 0x3c
(gdb) set $rip = 0x401027
(gdb) x/i $rip
=> 0x401027:    add    %al,(%rax)
(gdb) si

Program received signal SIGSEGV, Segmentation fault.
0x0000000000401027 in ?? ()
1: x/i $rip
=> 0x401027:    add    %al,(%rax)
2: /x $rip = 0x401027
3: /x $rax = 0x3c
```

The absolute executable path is abbreviated. The reported RIP continues to identify the attempted instruction.

### 3.2. Signal information

```text
(gdb) p $_siginfo
$1 = {si_signo = 11, si_errno = 0, si_code = 1, _sifields = {_pad = {60, 0 <repeats 27 times>}, _kill = {
      si_pid = 60, si_uid = 0}, _timer = {si_tid = 60, si_overrun = 0, si_sigval = {sival_int = 0,
        sival_ptr = 0x0}}, _rt = {si_pid = 60, si_uid = 0, si_sigval = {sival_int = 0,
        sival_ptr = 0x0}}, _sigchld = {si_pid = 60, si_uid = 0, si_status = 0, si_utime = 0,
      si_stime = 0}, _sigfault = {si_addr = 0x3c}, _sigpoll = {si_band = 60, si_fd = 0}, _sigsys = {
      _call_addr = 0x3c, _syscall = 0, _arch = 0}}}
```

The relevant information is:

| Field | Observed value | Interpretation |
|---|---|---|
| `si_signo` | 11 | SIGSEGV on this Linux target |
| `si_errno` | 0 | No additional errno reported |
| `si_code` | 1 | `SEGV_MAPERR`: address not mapped |
| `_sifields._sigfault.si_addr` | `0x3c` | Address associated with the fault |
| `RIP` | `0x401027` | Address of the instruction being attempted |
| `RAX` | `0x3c` | Address used by the instruction's memory operand |

The `_sifields` members are alternative interpretations of union storage. Values such as the displayed `si_pid = 60` should not be interpreted as independent, meaningful process information for this SIGSEGV event.

In particular, the address of the instruction and the address of the inaccessible operand are different. GDB was able to disassemble bytes at 0x401027; the failing memory operand is at 0x3c.

### 3.3. Resumption and termination

```text
(gdb) continue
Continuing.

Program terminated with signal SIGSEGV, Segmentation fault.
The program no longer exists.
```

The final output confirms abnormal termination. The process was still available for inspection at the first stop, but it no longer existed after continuation. GDB itself remained available.

## 4. Interpretation

![Normal and abnormal process termination](../images/normal-and-abnormal-process-termination.svg)

### 4.1. There is no architectural end-of-program marker at this boundary

The end of the ELF code segment is a boundary in the executable representation. It does not automatically cause the processor to stop. The address 0x401027 is beyond the declared code bytes but inside the mapped executable page; the observed bytes at that address can be decoded as an instruction.

Zero bytes are not intrinsically no-operation instructions. Their interpretation depends on the instruction set and decoding context. Here they represent an instruction with a memory operand.

The conclusion is not that every fall-through necessarily causes SIGSEGV. Different bytes, register contents and memory mappings could produce different behavior. The observed failure specifically resulted from the inaccessible operand address.

### 4.2. Exceptions, signals and debugger stops are distinct

A hardware exception is an architectural event arising during execution. An attempted access to an unmapped virtual address would ordinarily produce an x86 page-fault exception. The operating system can handle the underlying event, for example by establishing a legitimate missing page or, for an invalid access, arranging delivery of a signal.

The available user-space evidence supports the invalid-address interpretation: GDB reported SIGSEGV, the signal information identifies an unmapped address, and that address equals the memory operand. The experiment did not inspect the processor's exception vector, page-fault error code or kernel execution.

SIGSEGV is the operating-system signal associated with this event, rather than the name of the hardware exception itself. GDB stops the inferior so the architectural state and signal information can be examined. Under the default handling of erroneous signals, resuming permits delivery to the inferior. The default action of an unhandled SIGSEGV is termination; the observed continuation confirms that the process terminated. No core-dump production was verified.

### 4.3. Comparison with normal termination

| | Normal termination (E1/E2) | Abnormal termination (supplementary test) |
|---|---|---|
| Initiating instruction | `syscall` at `0x401025` | `add %al,(%rax)` at `0x401027` |
| Reason for operating-system involvement | Explicit system-call request | Invalid memory access |
| Relevant register state | RAX = 60; RDI = 0 | RAX = 0x3c; RIP = 0x401027 |
| Intermediate GDB stop | No SIGSEGV stop | SIGSEGV stop, state available |
| Final observation | Inferior exited normally | Inferior terminated with SIGSEGV |

## 5. Conclusion and further investigation

The prediction was confirmed. The processor does not derive termination conditions from the source program or ELF code-section boundary. A program must establish its intended execution path and, where appropriate, explicitly request termination through its execution environment.

This supplementary experiment also illustrates why ISA behavior, operating-system policy and debugger behavior must be distinguished. The detailed treatment of privilege transitions, exceptions, signal delivery and address translation belongs to subsequent milestones.

## References

- Linux manual pages, [sigaction(2)](https://man7.org/linux/man-pages/man2/sigaction.2.html) and [signal(7)](https://man7.org/linux/man-pages/man7/signal.7.html).
- GNU GDB, [Signals](https://www.sourceware.org/gdb/current/onlinedocs/gdb.html/Signals.html).
