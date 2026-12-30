# Reference processor information

This document retains the outputs of `lscpu` obtained on the Linux host intended for the experiments of this repository. It belongs to Investigation 0.1.1 — Instruction Set Architecture and Microarchitecture, within [Milestone 0.1](../README.md).

## Objective

Identify the reference processor as reported by the operating system, so that subsequent observations can be interpreted in relation to the hardware on which they were obtained.

## Execution Environment

| Property | Value |
|---|---|
| Acquisition date | 2026-12-30 |
| Operating system | Manjaro Linux |
| Kernel | 6.12.122-1-MANJARO |
| Tool | `lscpu` from util-linux 2.42.4 |
| Locale | `en_US.UTF-8` |
| Virtualization | None detected by `systemd-detect-virt`, for virtual machines or containers |

The command was executed locally by the AI assistant at the user's request, with its standard output redirected to a file. The contents of that file are reproduced below.

## Command

```bash
lscpu
```

## Observed Output

```text
Architecture:                            x86_64
CPU op-mode(s):                          32-bit, 64-bit
Address sizes:                           39 bits physical, 48 bits virtual
Byte Order:                              Little Endian
CPU(s):                                  12
On-line CPU(s) list:                     0-11
Vendor ID:                               GenuineIntel
Model name:                              12th Gen Intel(R) Core(TM) i5-12450H
CPU family:                              6
Model:                                   154
Thread(s) per core:                      2
Core(s) per socket:                      8
Socket(s):                               1
Stepping:                                3
Microcode version:                       0x43b
CPU(s) scaling MHz:                      45%
CPU max MHz:                             4400.0000
CPU min MHz:                             400.0000
BogoMIPS:                                4993.00
Flags:                                   fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush dts acpi mmx fxsr sse sse2 ss ht tm pbe syscall nx pdpe1gb rdtscp lm constant_tsc art arch_perfmon pebs bts rep_good nopl xtopology nonstop_tsc cpuid aperfmperf tsc_known_freq pni pclmulqdq dtes64 monitor ds_cpl vmx smx est tm2 ssse3 sdbg fma cx16 xtpr pdcm pcid sse4_1 sse4_2 x2apic movbe popcnt tsc_deadline_timer aes xsave avx f16c rdrand lahf_lm abm 3dnowprefetch cpuid_fault epb ssbd ibrs ibpb stibp ibrs_enhanced tpr_shadow flexpriority ept vpid ept_ad fsgsbase tsc_adjust bmi1 avx2 smep bmi2 erms invpcid rdseed adx smap clflushopt clwb intel_pt sha_ni xsaveopt xsavec xgetbv1 xsaves split_lock_detect user_shstk avx_vnni dtherm ida arat pln pts hwp hwp_notify hwp_act_window hwp_epp hwp_pkg_req hfi vnmi umip pku ospke waitpkg gfni vaes vpclmulqdq rdpid movdiri movdir64b fsrm md_clear serialize arch_lbr ibt flush_l1d arch_capabilities
Virtualization:                          VT-x
L1d cache:                               320 KiB (8 instances)
L1i cache:                               384 KiB (8 instances)
L2 cache:                                7 MiB (5 instances)
L3 cache:                                12 MiB (1 instance)
NUMA node(s):                            1
NUMA node0 CPU(s):                       0-11
Vulnerability Gather data sampling:      Not affected
Vulnerability Indirect target selection: Not affected
Vulnerability Itlb multihit:             Not affected
Vulnerability L1tf:                      Not affected
Vulnerability Mds:                       Not affected
Vulnerability Meltdown:                  Not affected
Vulnerability Mmio stale data:           Not affected
Vulnerability Reg file data sampling:    Mitigation; Clear Register File
Vulnerability Retbleed:                  Not affected
Vulnerability Spec rstack overflow:      Not affected
Vulnerability Spec store bypass:         Mitigation; Speculative Store Bypass disabled via prctl
Vulnerability Spectre v1:                Mitigation; usercopy/swapgs barriers and __user pointer sanitization
Vulnerability Spectre v2:                Mitigation; Enhanced / Automatic IBRS; IBPB conditional; PBRSB-eIBRS SW sequence; BHI BHI_DIS_S
Vulnerability Srbds:                     Not affected
Vulnerability Tsa:                       Not affected
Vulnerability Tsx async abort:           Not affected
Vulnerability Vmscape:                   Mitigation; IBPB before exit to userspace
```

## Preliminary Observations

### Directly observed

The following values are reported in the output:

| Characteristic | Reported value |
|---|---|
| Architecture | x86_64 |
| Processor model | 12th Gen Intel(R) Core(TM) i5-12450H |
| Address sizes | 39 bits physical, 48 bits virtual |
| Byte order | Little Endian |
| Logical CPUs | 12, all online (0-11) |
| Cores per socket | 8 |
| Sockets | 1 |
| Threads per core | 2 |

### Interpretation

- With one socket, the eight cores per socket correspond to eight physical cores in total.
- Two threads on each of eight cores would yield 16 logical CPUs, whereas 12 are reported. The value of two threads per core therefore cannot be read as applying uniformly to all eight cores. This output alone does not establish how the logical CPUs are distributed among them.

## Processor topology experiment

This experiment verifies the relationship between physical cores and logical CPUs left open by the preceding output. It was conducted on 2026-12-30 in the same execution environment.

### Experimental prediction

Before the command was first executed, the following was predicted:

- Twelve logical CPU identifiers would be reported.
- Four physical core identifiers would occur twice.
- Four physical core identifiers would occur once.

### Topology command

```bash
lscpu -e=CPU,CORE,SOCKET,ONLINE,MAXMHZ
```

### Topology output

```text
CPU CORE SOCKET ONLINE    MAXMHZ
  0    0      0    yes 4400.0000
  1    0      0    yes 4400.0000
  2    1      0    yes 4400.0000
  3    1      0    yes 4400.0000
  4    2      0    yes 4400.0000
  5    2      0    yes 4400.0000
  6    3      0    yes 4400.0000
  7    3      0    yes 4400.0000
  8    4      0    yes 3300.0000
  9    5      0    yes 3300.0000
 10    6      0    yes 3300.0000
 11    7      0    yes 3300.0000
```

The command was executed first by the user and subsequently by the AI assistant for this record. Both outputs are identical.

### Topology observations

The output confirms the prediction. It reports the following:

| Logical CPUs | Physical cores | Logical CPUs per core | Reported maximum frequency |
|---|---|---|---|
| 0–7 | 0–3 | 2 | 4.4 GHz |
| 8–11 | 4–7 | 1 | 3.3 GHz |

All logical CPUs are online, and all physical cores belong to socket 0.

### Topology interpretation

Physical cores 0–3 are interpreted as Performance-cores (P-cores) and physical cores 4–7 as Efficient-cores (E-cores). The output does not name core types. The interpretation is consistent with the [processor specifications published by Intel](https://www.intel.com/content/www/us/en/products/sku/132222/intel-core-i512450h-processor-12m-cache-up-to-4-40-ghz/specifications.html), which document four P-cores with a maximum turbo frequency of 4.40 GHz, four E-cores with a maximum of 3.30 GHz, and 12 threads in total.

### Observed Processor Topology

![Observed processor topology](../images/observed-processor-topology.svg)

The diagram represents the correspondence between physical cores and logical CPU identifiers reported by Linux. Its classification of performance and efficiency cores incorporates the preceding interpretation, based on the processor specifications, rather than a direct observation. It does not represent the physical placement of the cores on the semiconductor die.

## Limitations

- Both outputs are produced by `lscpu` from information available to it on this system. They are neither processor specifications nor direct examinations of the hardware.
- The first output does not identify which logical CPUs share a physical core. The topology output does, but it does not name the types of the cores.
- The core and logical CPU numbers are identifiers reported by Linux, and the maximum frequencies are reported values rather than measurements.
- Some values in the first output describe the state or configuration at the time of acquisition, such as the frequency scaling percentage, the microcode version and the vulnerability mitigations. They may differ in later executions.
- Only the core types, core counts, thread count and maximum frequencies have been compared with the manufacturer's documentation.
- The outputs do not indicate which of the reported characteristics are defined by the ISA and which depend on the processor implementation. That distinction remains a subject of the investigation.
