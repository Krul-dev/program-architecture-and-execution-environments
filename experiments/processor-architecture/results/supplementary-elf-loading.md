# Supplementary investigation — ELF loading and process memory mappings

**Milestone:** 0.1 — Processor architecture  
**Status:** Initial observations completed; detailed ELF and virtual-memory architecture deferred to later milestones.  
**Acquisition:** 2026-12-30, using GNU Binutils 2.47 and GDB 18.1.

## 1. Objective

Explain why the debugger initially reports `RIP = 0x401000` and establish the relationship between the executable-file representation, the process's virtual address space and the machine instructions examined in [E2](e2-sequential-instruction-execution.md).

The executable is `build/register-writes` from [E1](e1-register-writes.md). This is an exploratory investigation: it introduces concepts that will be revisited systematically under memory architecture, address translation, ELF construction and program loading.

## 2. Executable representation

### 2.1. ELF header

Command:

```bash
readelf -h build/register-writes
```

Observed output (whitespace normalized):

```text
ELF Header:
  Magic:   7f 45 4c 46 02 01 01 00 00 00 00 00 00 00 00 00
  Class:                             ELF64
  Data:                              2's complement, little endian
  Version:                           1 (current)
  OS/ABI:                            UNIX - System V
  ABI Version:                       0
  Type:                              EXEC (Executable file)
  Machine:                           Advanced Micro Devices X86-64
  Version:                           0x1
  Entry point address:               0x401000
  Start of program headers:          64 (bytes into file)
  Start of section headers:          8904 (bytes into file)
  Flags:                             0x0
  Size of this header:               64 (bytes)
  Size of program headers:           56 (bytes)
  Number of program headers:         6
  Size of section headers:           64 (bytes)
  Number of section headers:         11
  Section header string table index: 10
```

The header identifies the file format and target ISA (the AMD X86-64 label does not imply that the physical processor must be AMD). The entry-point address agrees with the first RIP value seen in GDB. In this particular executable, execution begins at `_start`, with no ELF interpreter specified by a program header.

### 2.2. Program headers

```bash
readelf -lW build/register-writes
```

```text
Elf file type is EXEC (Executable file)
Entry point 0x401000
There are 6 program headers, starting at offset 64

Program Headers:
  Type           Offset   VirtAddr           PhysAddr           FileSiz  MemSiz   Flg Align
  LOAD           0x000000 0x0000000000400000 0x0000000000400000 0x000190 0x000190 R   0x1000
  LOAD           0x001000 0x0000000000401000 0x0000000000401000 0x000027 0x000027 R E 0x1000
  LOAD           0x002000 0x0000000000402000 0x0000000000402000 0x000030 0x000030 R   0x1000
  NOTE           0x002000 0x0000000000402000 0x0000000000402000 0x000030 0x000030 R   0x8
  GNU_PROPERTY   0x002000 0x0000000000402000 0x0000000000402000 0x000030 0x000030 R   0x8
  GNU_STACK      0x000000 0x0000000000000000 0x0000000000000000 0x000000 0x000000 RW  0x10

 Section to Segment mapping:
  Segment Sections...
   00
   01     .text
   02     .note.gnu.property
   03     .note.gnu.property
   04     .note.gnu.property
   05
```

| Field | Interpretation |
|---|---|
| Type | Role of the program-header entry |
| Offset | Byte position of the segment's contents relative to the start of the file |
| VirtAddr | Intended virtual address of the segment |
| PhysAddr | ELF physical-address field; not a measurement of physical RAM placement on this Linux system |
| FileSiz | Bytes occupied by the segment's file image |
| MemSiz | Bytes described by the segment's memory image |
| Flg | Requested access permissions, where applicable |
| Align | Required alignment of the segment |

A **section** organizes contents for tools such as the linker. A **segment** describes contents or properties relevant to execution. The relationship need not be one-to-one. In this output, the same 48-byte note data is described by a loadable entry, a note entry and a GNU property entry; that does not require three separate copies in virtual memory.

The source directive `.section .note.GNU-stack,"",@progbits` communicates stack-related metadata to the toolchain. The resulting `GNU_STACK` entry requests a readable and writable, non-executable stack. It is distinct from `.note.gnu.property` and `GNU_PROPERTY`. The precise contents and provenance of the property note were not verified; `readelf -nW` and inspection of the object file are possible follow-up steps.

### 2.3. Why the image begins at 0x400000

```bash
ld --verbose | grep -n '0x400000'
```

```text
22:  PROVIDE (__executable_start = SEGMENT_START("text-segment", 0x400000));
23:  . = SEGMENT_START("text-segment", 0x400000) + SIZEOF_HEADERS;
```

The supplied default linker script also specifies `ENTRY(_start)`, and includes the following relevant fragments in this order (selected excerpt, not the complete script):

```ld
/* Align the text segment.  */
. = ALIGN(CONSTANT (MAXPAGESIZE));
/* Start of the executable code region.  */
```

```ld
.text :
{
  *(.text.unlikely .text.*_unlikely .text.unlikely.*)
  *(.text.exit .text.exit.*)
  *(.text.startup .text.startup.*)
  *(.text.hot .text.hot.*)
  *(SORT(.text.sorted.*))
  *(.text .stub .text.* .gnu.linkonce.t.*)
  /* .gnu.warning sections are handled specially by elf.em.  */
  *(.gnu.warning)
}
```

The first loadable region is positioned at the linker's default base address, `0x400000`, and the executable code at `0x401000`. This agrees with the reported load alignment of `0x1000`. The ELF header and program-header table together occupy 64 + 6 × 56 = 400 bytes (`0x190`), exactly the first LOAD entry's size.

The value `0x400000` is a linker arrangement for this executable, not a hardware-mandated starting address. Other linker configurations and executable types can have different layouts.

## 3. Process virtual address space

### 3.1. Observed mappings

While the inferior was stopped, GDB reported the following via `info proc mappings`, for process 141850. The long absolute path is abbreviated as `build/register-writes`; addresses and other reported values are retained.

| Start Addr | End Addr (exclusive) | Size | Offset | Perms | File/region |
|---|---|---|---|---|---|
| `0x0000000000400000` | `0x0000000000401000` | `0x1000` | `0x0` | `r--p` | build/register-writes |
| `0x0000000000401000` | `0x0000000000402000` | `0x1000` | `0x1000` | `r-xp` | build/register-writes |
| `0x0000000000402000` | `0x0000000000403000` | `0x1000` | `0x2000` | `r--p` | build/register-writes |
| `0x00007ffff7ff9000` | `0x00007ffff7ffd000` | `0x4000` | `0x0` | `r--p` | [vvar] |
| `0x00007ffff7ffd000` | `0x00007ffff7fff000` | `0x2000` | `0x0` | `r-xp` | [vdso] |
| `0x00007ffffffdd000` | `0x00007ffffffff000` | `0x22000` | `0x0` | `rw-p` | [stack] |
| `0xffffffffff600000` | `0xffffffffff601000` | `0x1000` | `0x0` | `--xp` | [vsyscall] |

A mapping designates a virtual address interval, not necessarily a physically contiguous or presently resident region of RAM. The permissions indicate read (`r`), write (`w`), execute (`x`) and private (`p`). End addresses are excluded, so the size is the difference between end and start.

![ELF and observed process mappings](../images/elf-loadable-segments-and-mappings.svg)

The three LOAD entries agree with the first three observed mappings. Each mapping occupies 4096 bytes, even when the segment describes fewer meaningful bytes.

The remaining entries describe regions established by the operating system:

- **vvar:** data exposed by the kernel for use by kernel-provided user-space routines.
- **vdso:** kernel-provided user-space code that can implement certain system services efficiently.
- **stack:** the initial process stack mapping, with read and write permissions.
- **vsyscall:** a legacy x86-64 compatibility region at a high virtual address, shown executable in this observation.

No mapping labeled `[heap]` appeared in this snapshot. This does not imply that every Linux process lacks a heap or that the process cannot request additional memory.

### 3.2. Stack addresses and limits

The stack grows toward lower numerical addresses on x86-64. The term *top of the stack* is often used for the current stack pointer, not virtual address zero and not necessarily the highest address of the mapped range.

The reported stack mapping was `0x22000` bytes (136 KiB). The gap between the end of the vDSO mapping and the beginning of the stack mapping was:

```text
0x00007ffffffdd000 - 0x00007ffff7fff000 = 0x07fde000
```

This is approximately 127.87 MiB. The regions look relatively close when compared with the entire virtual address range, but no overlap is indicated by the snapshot.

The shell reported:

```text
$ ulimit -s
8192
```

A separately observed inferior, PID 144598, had the following resource limits:

```text
$ cat /proc/144598/limits
Limit                     Soft Limit           Hard Limit           Units
Max cpu time              unlimited            unlimited            seconds
Max file size             unlimited            unlimited            bytes
Max data size             unlimited            unlimited            bytes
Max stack size            8388608              unlimited            bytes
Max core file size        0                    unlimited            bytes
Max resident set          unlimited            unlimited            bytes
Max processes             126465               126465               processes
Max open files            1024                 524288               files
Max locked memory         8388608              8388608              bytes
Max address space         unlimited            unlimited            bytes
Max file locks            unlimited            unlimited            locks
Max pending signals       126465               126465               signals
Max msgqueue size         819200               819200               bytes
Max nice priority         0                    0
Max realtime priority     0                    0
Max realtime timeout      unlimited            unlimited            us
```

The 8 MiB soft stack limit is not the stack's currently mapped size, the amount of memory actually used, or a guarantee of future available physical memory. Stack expansion is subject to operating-system rules, limits and intervening mappings. The limits were recorded for a different run from the address-space snapshot.

## 4. Correspondence between file bytes and memory bytes

For the executable LOAD entry:

| Quantity | Value |
|---|---|
| File offset | `0x1000` |
| Virtual address | `0x401000` |
| Segment file and memory size | `0x27` (39 bytes) |
| Observed mapping size | `0x1000` (4096 bytes) |

For an offset $o$ within the segment, its corresponding virtual address is $v=0x401000+(o-0x1000)$. This relationship is specific to the observed segment and mapping.

### 4.1. The 39 bytes of machine code

```bash
xxd -g 1 -s 0x1000 -l 39 build/register-writes
```

```text
00001000: 48 b8 f0 de bc 9a 78 56 34 12 b0 11 b4 22 66 b8
00001010: 44 33 b8 88 77 66 55 48 c7 c0 3c 00 00 00 48 c7
00001020: c7 00 00 00 00 0f 05
```

The ASCII interpretation column is omitted. GDB reported:

```text
(gdb) x/39xb 0x401000
0x401000 <_start>:      0x48    0xb8    0xf0    0xde    0xbc    0x9a    0x78    0x56
0x401008 <_start+8>:    0x34    0x12    0xb0    0x11    0xb4    0x22    0x66    0xb8
0x401010 <_start+16>:   0x44    0x33    0xb8    0x88    0x77    0x66    0x55    0x48
0x401018 <_start+24>:   0xc7    0xc0    0x3c    0x00    0x00    0x00    0x48    0xc7
0x401020 <_start+32>:   0xc7    0x00    0x00    0x00    0x00    0x0f    0x05
```

All 39 bytes agree. For example, the first instruction's 64-bit immediate value is represented by `f0 de bc 9a 78 56 34 12`, in little-endian byte order.

The agreement establishes the logical correspondence between bytes in the file and bytes accessible through virtual addresses. It does not demonstrate when the kernel populated physical pages or whether it performed an eager copy, used the page cache, or populated pages on demand.

### 4.2. The space immediately after the machine code

The final instruction occupies virtual addresses `0x401025` and `0x401026`. The address `0x401027` is immediately after the described executable segment, but is still inside the executable page mapping.

```bash
xxd -g 1 -s 0x1027 -l 64 build/register-writes
```

```text
00001027: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
00001037: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
00001047: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
00001057: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
```

GDB confirmed:

```text
(gdb) x/64xb 0x401027
0x401027:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x40102f:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x401037:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x40103f:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x401047:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x40104f:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x401057:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x40105f:       0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

This verifies the first 64 bytes after the machine-code sequence in both representations. The rest of the gap was not examined, and no conclusion is drawn about filesystem allocation (e.g., whether file padding is sparse).

The ELF representation need not be densely packed: alignment may introduce file padding as well as gaps in virtual address ranges. Here the 39-byte code segment is contained in a 4096-byte executable mapping, with 4057 additional mapped bytes, 64 of which were examined. This is not an example of a LOAD segment with `MemSiz > FileSiz`: both fields equal 39. The difference here is between the segment's declared extent and the page-granular mapped interval.

## 5. Conclusions

- The ELF executable is a structured file, not merely a sequence of machine instructions.
- The linker specifies the entry point and virtual-address arrangement through the executable representation.
- Linux establishes the process's address space, including executable-file mappings and other process regions.
- File positions and virtual addresses are different coordinate systems.
- The bytes around an executable segment's boundary can still be accessible within a mapped page.

The next supplementary experiment examines the consequences of treating such bytes as instructions: [Exceptions and signals](supplementary-exceptions-and-signals.md).

## References

- [System V ABI, ELF program loading and program headers](https://gabi.xinuos.com/elf/08-pheader.html).
- Linux manual pages: [proc_pid_maps(5)](https://man7.org/linux/man-pages/man5/proc_pid_maps.5.html), [getrlimit(2)](https://man7.org/linux/man-pages/man2/getrlimit.2.html), [vdso(7)](https://man7.org/linux/man-pages/man7/vdso.7.html).
