# Experiment E1 — Overlapping register names and register writes

**Milestone:** 0.1 — Processor architecture  
**Status:** Observations completed  
**Reference environment:** Linux, x86-64; see [hardware information](lscpu.md).  
**Acquisition:** 2026-12-30, using GNU Binutils 2.47 and GDB 18.1.

## 1. Objective

Investigate how the architectural register names `RAX`, `EAX`, `AX`, `AH` and `AL` relate to one another, and how writes of different operand widths affect the complete 64-bit register in 64-bit mode.

## 2. Experimental design

The names identify overlapping portions of one architectural register. The experiment initializes all 64 bits to a recognizable pattern and then writes distinct values into progressively larger portions.

Source: [register-writes.s](../src/register-writes.s).

```asm
.section .text
.global _start

_start:
    movabsq $0x123456789ABCDEF0, %rax

    movb $0x11, %al
    movb $0x22, %ah
    movw $0x3344, %ax
    movl $0x55667788, %eax

    # Terminate the program
    movq $60, %rax
    movq $0, %rdi
    syscall

.section .note.GNU-stack,"",@progbits
```

The listing reproduces the experimental instructions and termination sequence discussed during the investigation. Comments and whitespace are not intended as an independent verification of the repository source.

### 2.1. Predictions

| Destination | Portion designated | Predicted effect on RAX |
|---|---|---|
| `RAX` | Bits 63–0 | Replace the whole register |
| `AL` | Bits 7–0 | Replace the lowest byte; preserve all other bits |
| `AH` | Bits 15–8 | Replace the next byte; preserve all other bits |
| `AX` | Bits 15–0 | Replace the lowest 16 bits; preserve upper 48 bits |
| `EAX` | Bits 31–0 | Replace the lowest 32 bits and clear upper 32 bits |

![Observed register-write effects](../images/observed-register-writes.svg)

### 2.2. Reproduction

From `experiments/processor-architecture/`:

```bash
mkdir -p build
as --64 -g src/register-writes.s -o build/register-writes.o
ld build/register-writes.o -o build/register-writes
gdb -q build/register-writes
```

At the GDB prompt, enter:

```gdb
set disassembly-flavor att
starti
si
p/x $rax
p/x $eax
p/x $ax
p/x $ah
p/x $al
```

For each subsequent instruction, use `x/i $rip` (or `x/i $pc`) to identify the instruction about to execute, `si` to execute one instruction, and `p/x $rax` to examine its effect. Stop before the termination sequence if examining the final experimental value.

## 3. Observations

### 3.1. Overlapping names

The supplied GDB transcript after initialization (prompt formatting normalized):

```text
(gdb) p/x $eax
$1 = 0x9abcdef0
(gdb) p/x $ax
$2 = 0xdef0
(gdb) p/x $ah
$3 = 0xde
(gdb) p/x $al
$4 = 0xf0
(gdb) p/x $rax
$5 = 0x123456789abcdef0
(gdb) p/x $eax
$6 = 0x9abcdef0
(gdb) p/x $ax
$7 = 0xdef0
(gdb) p/x $ah
$8 = 0xde
(gdb) p/x $al
$9 = 0xf0
```

The values correspond exactly to the expected bit ranges.

### 3.2. Effects of writes

```text
(gdb) x/i $pc
=> 0x40100a <_start+10>:        mov    $0x11,%al
(gdb) si
8           movb $0x22, %ah
(gdb) p/x $rax
$10 = 0x123456789abcde11
(gdb) si
9           movw $0x3344, %ax
(gdb) p/x $rax
$11 = 0x123456789abc2211
(gdb) si
10          movl $0x55667788, %eax
(gdb) p/x $rax
$12 = 0x123456789abc3344
(gdb) si
13          movq $60, %rax
(gdb) p/x $rax
$13 = 0x55667788
(gdb) x/i $pc
=> 0x401017 <_start+23>:        mov    $0x3c,%rax
(gdb) si
14          movq $0, %rdi
(gdb) x/i $pc
=> 0x40101e <_start+30>:        mov    $0x0,%rdi
(gdb) si
15          syscall
(gdb) si
[Inferior 1 (process 130918) exited normally]
```

The following table expresses each observed value using all sixteen hexadecimal digits, including leading zeros omitted by GDB.

| Instruction just executed | Resulting RAX |
|---|---|
| `movabsq $0x123456789ABCDEF0, %rax` | `0x123456789ABCDEF0` |
| `movb $0x11, %al` | `0x123456789ABCDE11` |
| `movb $0x22, %ah` | `0x123456789ABC2211` |
| `movw $0x3344, %ax` | `0x123456789ABC3344` |
| `movl $0x55667788, %eax` | `0x0000000055667788` |

## 4. Interpretation

The names are architectural views into the register, rather than five independent storage locations. Smaller writes do not all behave alike:

- The 8-bit and 16-bit writes preserve the unaffected bits.
- Writing a 32-bit result into `EAX` also clears the high half of `RAX` in 64-bit mode. It is not simply a write into the low half preserving the rest.

These are ISA-level properties. The experiment does not reveal how the particular Intel processor implements the architectural register internally (for example, physical register allocation or register renaming).

AT&T assembly notation uses the prefixes `$` for immediate values and `%` for register operands. In the instructions used here, the suffixes `b`, `w`, `l` and `q` denote byte (8 bits), word (16 bits), long (32 bits) and quadword (64 bits), respectively. GDB may present an equivalent disassembly without displaying the source mnemonic's size suffix.

## 5. Termination

The last three instructions are not part of the register-width test. They implement a Linux x86-64 system-call convention:

- `RAX = 60`: system-call number for `exit`.
- `RDI = 0`: first argument, the exit status.
- `syscall`: a machine instruction that transfers control to the operating system's system-call entry mechanism.

The ISA defines the instruction mechanism; the operating system ABI defines the interpretation of the system-call number and arguments. That distinction is important when investigating execution environments.

## 6. Conclusion

All five predictions are consistent with the observations. E1 establishes both the overlapping register designations and the different effects of 8-, 16-, 32- and 64-bit writes. The complete instruction-pointer trace is recorded in [Experiment E2](e2-sequential-instruction-execution.md).

## References

- Intel, [Intel 64 and IA-32 Architectures Software Developer's Manual, Volume 1](https://pdos.csail.mit.edu/6.828/2017/readings/ia32/IA32-1.pdf), §3.4.1, general-purpose registers.
