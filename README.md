# Verification of a Parameterized Synchronous FIFO using a Self-Checking Testbench and PERL Automation

A synchronous FIFO written in Verilog, verified with a self-checking SystemVerilog testbench (golden reference model, assertions, functional coverage) and an automated PERL regression script that drives ModelSim/Questa.

> Course project: BEVD205L, Scripting Languages & Verification, School of Electronics Engineering, Vellore Institute of Technology.
> Guide: Dr. Jyotishman Saikia

**Author:** Bapanapalle Pranav (24BVD0210)
**My contribution:** RTL design (Verilog) and directed testing.

---

## Overview

Checking a FIFO by reading waveforms is slow and easy to get wrong. This project automates the whole flow in three layers:

```
Layer 3: PERL regression script   (scripts/run_fifo.pl)
         compiles, runs vsim in batch mode, parses the log, reports PASS/FAIL
Layer 2: SystemVerilog testbench  (tb/tb_fifo.sv)
         reference model (SV queue), tasks, SVA, covergroup
Layer 1: Verilog RTL              (rtl/sync_fifo.v)
         memory array, read/write pointers, count register, full/empty flags
```

## Design: `sync_fifo`

| Item | Description |
| --- | --- |
| Parameters | `DATA_WIDTH` (default 8), `DEPTH` (default 4) |
| Memory | `mem[0:DEPTH-1]` |
| Pointers | `wr_ptr`, `rd_ptr` (2-bit, wrap around automatically) |
| Count | 3-bit register of valid entries |
| Flags | `full` when `count == DEPTH`, `empty` when `count == 0` |
| Cases per clock edge | reset, simultaneous read + write, write only, read only |

## Verification environment

- **Reference model:** an SV queue `q`. Each write pushes the same value into the queue, and each read pops the expected value and compares it with `data_out`. A mismatch prints `ERROR: Expected X but Got Y` and increments `error_count`.
- **Tasks:** `write_data(din)` prints `WRITE BLOCKED: FIFO FULL` on overflow attempts. `read_data()` prints `READ BLOCKED: FIFO EMPTY` on underflow attempts.
- **Assertions (SVA):** `no_write_when_full` and `no_read_when_empty`.
- **Functional coverage:** `fifo_cg` samples `full` and `empty` on every clock edge.

## PERL regression script

`scripts/run_fifo.pl` runs three times. Each run does the following:

1. Compile with `vlog`.
2. Simulate with `vsim -batch -do "run -all; quit"`.
3. Scan the log for `ERROR:` lines.
4. Print PASS or FAIL, then a final summary.

## Results

All 3 regression runs passed with zero errors. Details: [`results/regression_summary.md`](results/regression_summary.md)

| Run | Result |
| --- | --- |
| 1 | PASS |
| 2 | PASS |
| 3 | PASS |

**Pass case: transcript and waveform (Questa Sim-64 10.6_1)**

![Pass transcript](images/fig1_pass_transcript.png)
![Pass waveform](images/fig2_pass_waveform.png)

**Error case: the checker reporting mismatches (11 errors found)**

![Error waveform](images/fig3_error_waveform.png)
![Error transcript](images/fig4_error_transcript.png)

## How to run

You need ModelSim or Questa with `vlog` and `vsim` on your PATH, plus PERL.

```bash
git clone https://github.com/<pranav2107-ctrl>/Sync-FIFO-Verification.git
cd Sync-FIFO-Verification
perl scripts/run_fifo.pl
```

Run it from the repository root, because the script uses the paths `rtl/sync_fifo.v` and `tb/tb_fifo.sv`.

To run one simulation manually:

```bash
vlog rtl/sync_fifo.v tb/tb_fifo.sv
vsim -batch -do "run -all; quit" tb_fifo
```

## Repository structure

```
Sync-FIFO-Verification/
├── README.md
├── LICENSE
├── .gitignore
├── rtl/
│   └── sync_fifo.v
├── tb/
│   └── tb_fifo.sv
├── scripts/
│   └── run_fifo.pl
├── images/        # simulation screenshots
└── results/
    └── regression_summary.md
```

## Limitations and future work

- Pointer and count widths are fixed (2-bit and 3-bit), so they must be widened to use a `DEPTH` other than 4.
- The directed tests do not exercise simultaneous read and write, although the RTL supports it.
- The three regression runs use the same directed stimulus. Random stimulus with a different seed per run would make the regression stronger.
- Coverage covers only the `full` and `empty` states.

## License

Released under the [MIT License](LICENSE).
