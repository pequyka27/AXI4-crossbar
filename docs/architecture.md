# Shared Crossbar Verification Architecture

## Structure

One tb_top instantiates clock/reset, the existing packed axi_if and full axi_crossbar.
One xbar_env contains:

- master_agent[S_COUNT], each with separate read/write sequencers, drivers and monitors.
- slave_agent[M_COUNT], each with read/write responders, monitors and shared memory.
- Read/write scoreboards, coverage and a virtual sequencer.

One base test supports read, write and mixed tests.
Configuration-driven slave responders are sufficient initially; slave sequencers are optional.
Standalone read/write DUT tops are added only for a concrete debugging or delivery need.

## Interface and Configuration

Baseline: S_COUNT=2, M_COUNT=2, DATA_WIDTH=32, ADDR_WIDTH=32, S_ID_WIDTH=8,
M_ID_WIDTH=S_ID_WIDTH+$clog2(S_COUNT), STRB_WIDTH=DATA_WIDTH/8 and M_REGIONS=1.
Override the RTL/interface topology defaults explicitly.
Share the address map and connectivity settings between DUT configuration and checking.

Widths, topology and RTL address-map parameters are fixed at elaboration.
Virtual-interface types must match the instantiated parameters.

Master TB agents use s_axi signals and mst_drv_cb/mst_mon_cb.
Slave TB agents use m_axi signals and slv_drv_cb/slv_mon_cb.
Every driver owns only its channel group and port slice, including reset initialization.
Read/write-only tests hold unused driving channels at defined idle values.

## Concurrency and Memory

Read and write components operate independently.
Write drivers decouple AW and W timing and collect B without serializing all transactions behind one response.
Associate write data with addresses in order; AXI4 has no WID.
Responders must handle independently accepted address/data and return B only after write prerequisites are met.

Read/write responders share memory per slave, with byte-enable writes.
Agree commit and reset semantics; bus reset does not automatically imply clearing memory.
For deterministic read-after-write checks, wait for B handshake before issuing the dependent AR,
and have the slave model commit data before B.
Do not assume ordering for simultaneous cross-master accesses to the same address.

## Scoreboards

Monitors on both sides publish accepted bus traffic independently of driver state.
Check destination, request payload, expanded ID, returned ID/data/status, beat counts and completion.
Predict routing from the configured address map rather than trusting the observed destination.

Maintain ordering queues by originating master and ID separately for read/write.
Destination metadata must not hide same-ID ordering errors across different destinations.
Allow legal different-ID reordering; detect missing, duplicate and unexpected transactions.
DECERR must complete upstream without forwarding a downstream request.

Keep checker expectations independent of responder implementation/state.
Reset handling must coordinate outstanding queues across drivers, responders, monitors and scoreboards.
Progress/fairness checks require bounded delays and eventual readiness; classify timeouts before blaming DUT deadlock.

See the [project README](../README.md) for ownership and schedule, and the [test plan](test-plan.md) for verification scope.
