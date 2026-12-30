# Experiment E2 — Sequential instruction execution

**Milestone:** 0.1 — Processor architecture  
**Status:** Sequential execution observed; explicit nonsequential control flow remains pending.  
**Acquisition:** 2026-12-30, using GNU Binutils 2.47 and GDB 18.1.

## 1. Objective

Understand how the architectural instruction pointer `RIP` relates to the instructions of a running x86-64 program, and verify that sequential instructions advance it by their encoded lengths rather than by a fixed unit.

This report continues [Experiment E1](e1-register-writes.md), using the same executable, `build/register-writes`, generated from [register-writes.s](../src/register-writes.s).

## 2. Experimental design

In GDB, initialize a new inferior and inspect its instruction pointer:

```gdb
starti
info inferiors
x/i $rip
x/8i $rip
display/i $rip
display/x $rip
display/x $rax
```

Then execute `si` repeatedly until the inferior exits. The prediction is that, for each ordinary sequential instruction in this program, the next stopped value of `RIP` equals the previous instruction address plus the encoded length of the instruction just executed.

### 2.1. GDB commands used

| Command | Meaning |
|---|---|
| `starti` | Start an inferior and stop at its first instruction |
| `info inferiors` | List the inferior(s) managed by GDB |
| `p/x $rax` | Print the value of the expression in hexadecimal |
| `x/i $rip` | Examine memory at RIP, interpreting bytes as an instruction |
| `x/8i $rip` | Examine eight successive instructions starting at RIP |
| `display/i $rip` | Automatically display the instruction at RIP on subsequent stops |
| `display/x $rip` | Automatically display the hexadecimal RIP value |
| `display/x $rax` | Automatically display the hexadecimal RAX value |
| `si` | Abbreviation of `stepi`; step one machine instruction |
| `continue` | Resume execution until a new stop or termination |

Here `x` in the command name means examine; the `x` after a slash denotes hexadecimal format, and `i` denotes instruction format. The GDB expression `$pc` is the generic program-counter designation; on this target it refers to `RIP`. GDB itself stands for GNU Debugger.

## 3. Observations

### 3.1. Starting an inferior

```text
(gdb) starti
Starting program: [absolute path]/build/register-writes

Program stopped.
_start () at src/register-writes.s:5
5           movabsq $0x123456789ABCDEF0, %rax
(gdb) info inferiors
  Num  Description       Connection           Executable
* 1    process 135457    4 (native)           [absolute path]/build/register-writes
(gdb) x/i $rip
=> 0x401000 <_start>:   movabs $0x123456789abcdef0,%rax
```

The absolute path is abbreviated in this transcription; process identifiers and addresses are retained. GDB starts the program as an inferior process and immediately stops it. The debugger session and inferior process are distinct: after an inferior terminates, GDB remains available and `starti` can launch another process.

### 3.2. Instruction sequence

```text
(gdb) x/8i $rip
=> 0x401000 <_start>:   movabs $0x123456789abcdef0,%rax
   0x40100a <_start+10>:        mov    $0x11,%al
   0x40100c <_start+12>:        mov    $0x22,%ah
   0x40100e <_start+14>:        mov    $0x3344,%ax
   0x401012 <_start+18>:        mov    $0x55667788,%eax
   0x401017 <_start+23>:        mov    $0x3c,%rax
   0x40101e <_start+30>:        mov    $0x0,%rdi
   0x401025 <_start+37>:        syscall
```

The addresses are virtual addresses in the process address space. Their relationship to positions in the executable file is investigated separately in [ELF loading](supplementary-elf-loading.md).

### 3.3. Single-stepping trace

The following is the supplied trace from a later run. Whitespace has been normalized.

```text
_start () at src/register-writes.s:5
5           movabsq $0x123456789ABCDEF0, %rax
(gdb) display/i $rip
1: x/i $rip
=> 0x401000 <_start>:   movabs $0x123456789abcdef0,%rax
(gdb) display/x $rip
2: /x $rip = 0x401000
(gdb) display/x $rax
3: /x $rax = 0x0
(gdb) si
7           movb $0x11, %al
1: x/i $rip
=> 0x40100a <_start+10>:        mov    $0x11,%al
2: /x $rip = 0x40100a
3: /x $rax = 0x123456789abcdef0
(gdb) si
8           movb $0x22, %ah
1: x/i $rip
=> 0x40100c <_start+12>:        mov    $0x22,%ah
2: /x $rip = 0x40100c
3: /x $rax = 0x123456789abcde11
(gdb) si
9           movw $0x3344, %ax
1: x/i $rip
=> 0x40100e <_start+14>:        mov    $0x3344,%ax
2: /x $rip = 0x40100e
3: /x $rax = 0x123456789abc2211
(gdb) si
10          movl $0x55667788, %eax
1: x/i $rip
=> 0x401012 <_start+18>:        mov    $0x55667788,%eax
2: /x $rip = 0x401012
3: /x $rax = 0x123456789abc3344
(gdb) si
13          movq $60, %rax
1: x/i $rip
=> 0x401017 <_start+23>:        mov    $0x3c,%rax
2: /x $rip = 0x401017
3: /x $rax = 0x55667788
(gdb) si
14          movq $0, %rdi
1: x/i $rip
=> 0x40101e <_start+30>:        mov    $0x0,%rdi
2: /x $rip = 0x40101e
3: /x $rax = 0x3c
(gdb) si
15          syscall
1: x/i $rip
=> 0x401025 <_start+37>:        syscall
2: /x $rip = 0x401025
3: /x $rax = 0x3c
(gdb) si
[Inferior 1 (process 143311) exited normally]
```

### 3.4. Derived instruction lengths

| Instruction address | Instruction | Length (bytes) | Next RIP observed |
|---|---|---:|---|
| `0x401000` | `movabs $0x123456789abcdef0,%rax` | 10 | `0x40100a` |
| `0x40100a` | `mov $0x11,%al` | 2 | `0x40100c` |
| `0x40100c` | `mov $0x22,%ah` | 2 | `0x40100e` |
| `0x40100e` | `mov $0x3344,%ax` | 4 | `0x401012` |
| `0x401012` | `mov $0x55667788,%eax` | 5 | `0x401017` |
| `0x401017` | `mov $0x3c,%rax` | 7 | `0x40101e` |
| `0x40101e` | `mov $0x0,%rdi` | 7 | `0x401025` |
| `0x401025` | `syscall` | 2 | No subsequent user-space stop: exit |

The first seven lengths are differences between observed instruction addresses. The final two-byte length is established by the machine-code bytes examined in the supplementary ELF investigation. The complete code sequence occupies 39 bytes.

![Observed sequential instruction execution](../images/observed-sequential-instruction-execution.svg)

## 4. Interpretation

At a GDB stop, the displayed instruction is generally the one about to execute, not the one that just completed. The displayed register values reflect the current architectural state. For the ordinary sequential instructions tested, if the current instruction lies at address $a$ and occupies $n$ bytes, the next instruction lies at $a+n$.

This is not a claim that the processor internally performs a simple fixed fetch–execute loop, nor that every instruction updates RIP by its length. Control-transfer instructions, exceptions and system calls may change the execution path.

The initial value of RAX was zero in this run; this does not establish a general rule that all registers start at zero.

The terminal `syscall` causes normal process termination in this case; there is no subsequent stopped user-space instruction pointer to observe. The bytes immediately after the last instruction are investigated independently in [Exceptions and signals](supplementary-exceptions-and-signals.md).

## 5. Conclusion and open work

The sequential-execution prediction is supported by every ordinary instruction in the trace. This establishes the relation between instruction encoding and sequential RIP advancement at the architectural level.

An explicit jump experiment is still needed to compare sequential advancement with a deliberately chosen nonsequential destination. Flag-setting instructions and conditional branches will be studied separately. Neither has been experimentally verified in this report.
