# AXI4-MM 4x4 Crossbar UVM Verification

Multi-port UVM 1.2 verification environment in Vivado `xsim` for the `verilog-axi` 4x4 AXI4 crossbar (`axi_crossbar`).

## Architecture

```text
  4x Master Agents (AW/W/B, AR/R) ---> [ axi_crossbar (4x4) ] ---> 4x Slave Agents (Memory-backed)
                 |                               |                              |
             Monitors                        axi4_sva                       Monitors
                 +---------------> Write Scoreboard (Predictor/Comparator) <----+
```

## Verification Scope

- **Multi-Port Infrastructure**: Per-port interface slicing (`axi_if`), virtual sequencer (`xbar_vsqr`), decoupled Master/Slave Read & Write agents.
- **Write Verification Path**: Constrained-random burst/delay stimulus, pipelined master driving, memory-backed slave supporting out-of-order `B` responses.
- **Checking**: Transaction-level Write scoreboard (`wr_predictor` / `wr_comparator`) verifying address routing, ID mapping, and `DECERR` responses, plus AXI4 protocol SVA checks (`tb/if/axi4_sva.sv`).

## Quick Run

From `sim/`:

```bat
cd sim
run.bat base_test 1
```

Or run manually with Vivado Simulator:

```bat
cd sim
xvlog -sv -L uvm -f filelist.f
xelab tb_top -debug typical -s top_sim -L uvm
xsim top_sim -testplusarg "UVM_TESTNAME=base_test" -sv_seed 1 -runall
```
