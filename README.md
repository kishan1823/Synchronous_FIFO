# Project 2 — Synchronous FIFO Design and Verification

A single-clock, 8-bit-wide, 16-entry synchronous FIFO implemented in Verilog HDL and verified using a self-checking testbench.

## Project Highlights

- Designed a 16-entry, 8-bit synchronous FIFO using Verilog HDL.
- Implemented circular read/write pointer management and occupancy tracking.
- Developed full, empty, overflow, and underflow status logic.
- Verified FIFO data ordering and boundary conditions using a self-checking testbench.
- Simulated using Icarus Verilog and analyzed waveforms using GTKWave.

## 1. Project Specifications

| Parameter | Configuration |
|---|---|
| Data width | 8 bits |
| FIFO depth | 16 entries |
| Address/pointer width | 4 bits |
| Occupancy counter width | 5 bits |
| Clock | Single clock |
| Reset | Active-low asynchronous reset |
| Read/write | Synchronous |

The 4-bit pointers address locations 0–15. The 5-bit occupancy counter represents all legal FIFO occupancy values from 0 through 16.

## 2. Features

- First-In First-Out data ordering.
- Circular read and write pointers with wrap-around.
- `full` and `empty` status flags.
- `count` output indicating the number of stored entries.
- `overflow` pulse when a write is requested while full.
- `underflow` pulse when a read is requested while empty.
- Simultaneous accepted read and write operations.
- Self-checking testbench with automatic failure messages.

## 3. FIFO Architecture

The design contains:

- **Memory array:** stores up to 16 data words.
- **Write pointer (`wr_ptr`):** selects the next memory location to write.
- **Read pointer (`rd_ptr`):** selects the next memory location to read.
- **Occupancy counter (`count`):** tracks the number of valid stored words.
- **Status logic:** generates `full` and `empty` from the occupancy counter.

Both pointers wrap from address 15 back to address 0.

## 4. Operation Policy

| Condition | Behavior |
|---|---|
| Write requested when not full | Write is accepted |
| Read requested when not empty | Read is accepted |
| Read requested while empty | Read is rejected; `underflow` pulses |
| Write requested while full | Write is rejected; `overflow` pulses |
| Read and write both accepted | Both occur; `count` remains unchanged |

The design uses a conservative boundary policy: a read requested while empty is rejected even if a write is requested in the same cycle; a write requested while full is rejected even if a read is requested in the same cycle.

`dout` updates on an accepted read and holds its previous value otherwise. This is a synchronous-read FIFO, not a first-word-fall-through FIFO.

## 5. RTL and Verification Files

```text
Synchronous_FIFO/
├── RTL/
│   └── sync_fifo.v
├── TB/
│   └── tb_sync_fifo.v
├── SIM/
│   └── Screenshots/
│       ├── Reset_and_Empty.png
│       ├── Write_and_Full.png
│       ├── Read_and_Data.png
│       └── Overflow_Underflow_Simultaneous.png
├── .gitignore
├── Makefile
└── README.md
```

## 6. Simulation and Verification

### Tools

- **HDL:** Verilog
- **Simulator:** Icarus Verilog
- **Waveform viewer:** GTKWave
- **Build automation:** Makefile

### Run the testbench

From the project root directory:

```bash
make
```

The Makefile compiles the RTL and testbench, then runs the simulation. A successful run should print:

```text
PASS: synchronous FIFO testbench completed successfully
```

### Open the generated waveform

```bash
make wave
```

### Remove generated simulation files

```bash
make clean
```

### Test scenarios covered

1. **Reset and empty state:** verifies `count = 0`, `empty = 1`, and `full = 0` after reset.
2. **Underflow:** attempts a read while the FIFO is empty and checks for the underflow pulse.
3. **Write and full state:** writes 16 distinct values (`0x40` through `0x4F`) and checks that the FIFO becomes full.
4. **Overflow:** attempts an additional write while full and checks that the write is rejected and overflow is asserted.
5. **Read ordering:** reads all 16 values and checks that they are returned in the same order in which they were written.
6. **Drain:** checks that the FIFO returns to `count = 0` and `empty = 1`.
7. **Simultaneous operation:** writes `0xA5`, then performs a simultaneous read and write of `0x5A`; checks that the output is `0xA5` and occupancy remains one.

## 7. Simulation Waveform Evidence

The screenshots below are captured from the testbench waveform (`SIM/sync_fifo.vcd`). They show separate time regions of the same simulation.

### Reset and empty condition

After reset is released, the occupancy is zero, `empty` is asserted, and `full` is deasserted.

![Reset and empty condition](SIM/Screenshots/Reset_and_Empty.png)

### Write operation and full condition

The testbench writes the sequence `0x40` to `0x4F`. The write pointer advances through the 16 locations and wraps to zero. The occupancy reaches 16 and `full` is asserted.

![Write operation and full condition](SIM/Screenshots/Write_and_Full.png)

### Read operation and FIFO ordering

The read data is returned in insertion order, from `0x40` through `0x4F`. The read pointer advances and wraps, while occupancy decreases to zero.

![Read operation and FIFO ordering](SIM/Screenshots/Read_and_Data.png)

### Overflow, underflow and simultaneous read/write

The waveform shows the underflow pulse on an empty read request, the overflow pulse on a write request while full, and the final simultaneous read/write operation.

![Overflow, underflow and simultaneous read/write](SIM/Screenshots/Overflow_Underflow_Simultaneous.png)

## 8. Design Limitations and Future Improvements

- The current configuration is intended for a depth of 16 and a 4-bit pointer; changing parameters requires keeping `DEPTH` and `ADDR_WIDTH` consistent.
- FIFO memory is not reset. The pointers and occupancy counter are reset, so memory contents are treated as invalid until written.
- The design is an educational RTL implementation and has not been characterized for a particular FPGA or ASIC technology.
- Future extensions include randomized tests with a reference queue, parameterized-depth testing, assertions, and synthesis/area/timing analysis.

## 9. Summary

This project demonstrates synchronous FIFO RTL design, circular pointer management, occupancy tracking, status and error logic, and self-checking functional verification using Icarus Verilog and GTKWave.

## 10. Author

**Kishan**

