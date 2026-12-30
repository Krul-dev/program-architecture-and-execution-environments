# Reference processor information

This document retains the output of `lscpu` on the Linux host intended for the experiments of this repository. It belongs to Investigation 0.1.1 — Instruction Set Architecture and Microarchitecture, within [Milestone 0.1](../README.md).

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

## Limitations

- The output is a summary produced by `lscpu` from information available to it on this system. It is neither a processor specification nor a direct examination of the hardware.
- It does not identify which logical CPUs share a physical core, or whether the cores are of different types.
- Some values describe the state or configuration at the time of acquisition, such as the frequency scaling percentage, the microcode version and the vulnerability mitigations. They may differ in later executions.
- The values have not been compared with the manufacturer's documentation. No externally documented hardware characteristics are included here.
- The output does not indicate which of the reported characteristics are defined by the ISA and which depend on the processor implementation. That distinction remains a subject of the investigation.
