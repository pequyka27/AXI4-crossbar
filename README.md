# AXI4 Crossbar UVM Verification

**Two people, six weeks, one shared testbench for [axi_crossbar](rtl/axi_crossbar.v).**

The planned environment uses master/slave agents per port, with separate read/write components inside each agent. Read-only, write-only and mixed tests share one top, environment and base test. Full-DUT integration starts in week 1; standalone subsystem tops are optional debugging extensions.

- [Architecture](docs/architecture.md): components, interface/configuration, concurrency and scoreboards.
- [Test plan](docs/test-plan.md): scope, scenarios, coverage and completion criteria.

## Repository Layout

```text
rtl/                          Crossbar RTL
sim/                          Filelist and future regression support
docs/                         Architecture and test plan
tb/
  common/                     Shared interface and common definitions
  agents/
    master_agent/{read,write}/ Master-side components
    slave_agent/{read,write}/  Slave-side components
  env/                        Shared environment, scoreboards and coverage
  sequences/{read,write,virtual}/
  tests/{read,write,mixed}/    Shared base test belongs directly in tests/
  top/                        Shared DUT top
```

The directories are prepared; UVM components remain to be implemented. Empty directories are local until files are added to Git.

## Ownership

| Person A: read + infrastructure | Person B: write |
| --- | --- |
| Read driver/responder/monitors, scoreboard, sequences and coverage | Write driver/responder/monitors, scoreboard, sequences and coverage |
| Shared top, env, configuration, build and regression | AW/W association and skew, WSTRB and BRESP |
| Shared memory API, mixed tests and configuration smoke tests | Write contention, outstanding traffic and backpressure |

Agree transaction observations, port/reset ownership and memory semantics in days 1-2.
Integrate daily and review each other's checkers.
Rebalance at the end of week 2; A can take write directed tests or coverage if needed.
B's write-lead role does not include all shared integration work.

## Six-Week Schedule

| Week | Required outcome |
| --- | --- |
| 1 | Resolve build dependencies; checked single-beat read/write on full 2x2 DUT |
| 2 | INCR bursts, WSTRB, backpressure, AW/W skew and concurrent read/write; workload review |
| 3 | Multiple outstanding requests, ID expansion, same-ID ordering and different-ID reordering |
| 4 | Contention, independent routes, DECERR/SLVERR and agreed reset scenarios |
| 5 | Random regression, coverage gaps, 4x4 smoke and alternate data-width smoke |
| 6 | Bug closure, injected-fault checker validation, final regression and report |

## Current Build Status

The checkout contains crossbar RTL and axi_if; the runnable UVM testbench is not implemented yet.
The RTL references arbiter and axi_register_rd/wr modules absent from this checkout.
Resolve these and their transitive dependencies from a compatible revision in week 1.

The [filelist](sim/filelist.f) uses paths relative to sim/ and lists existing sources only.
Add real dependencies and testbench sources as they are implemented; the current checkout is not build-complete.