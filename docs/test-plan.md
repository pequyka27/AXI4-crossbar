# Six-Week Crossbar Test Plan

## Scope

Use the full axi_crossbar with one environment for all tests.
Baseline: 2x2, 32-bit data/address, aligned full-width INCR traffic and bounded responder delays.
FIXED/WRAP, narrow/unaligned traffic and extra USER/configuration combinations are extensions.
Report untested features explicitly; completion of this scope is not full AXI4 compliance certification.

## Test Matrix

| Scenario | Required check | Owner |
| --- | --- | --- |
| Sanity | Single-beat read/write across all baseline routes | A/B |
| Parallel traffic | Independent routes and simultaneous read/write | A/B |
| Contention | Correct routing and progress with competing masters | A read / B write |
| AW/W skew | AW first, W first, aligned VALID presentation and independent stalls | B |
| Bursts/WSTRB | Beat counts, LAST, legal short/long INCR bursts and byte updates | A read / B write |
| ID expansion | Same source ID from different masters returns to the right origin | A/B |
| Outstanding/order | Same-ID ordering, different-ID reordering, no missing/duplicate completion | A/B |
| Backpressure | Stalls on all five channels with eventual readiness | A/B |
| DECERR | Unmapped traffic completes upstream without downstream forwarding | A/B |
| SLVERR | Slave errors propagate to the correct master | A/B |
| Read after write | Dependent AR follows B completion; returned data is correct | A, B reviews |
| Reset | Agreed idle/outstanding behavior and coherent tracker cleanup | A/B |
| Configuration smoke | Re-elaborate 4x4 and an alternate data width | A |
| Random regression | Combine routes, IDs, bursts, skew, stalls and errors | A infrastructure / B write scenarios |

Observe an actual completion-order inversion in different-ID reordering tests, not merely unequal configured delays.
Check same-ID ordering per source and direction, including different destinations.
Avoid ambiguous same-address read/write races in deterministic data comparisons.

## Coverage and Completion

Cover accepted traffic: every baseline route, same/different destination contention, read/write overlap,
AW/W skew, burst boundaries, strobes, stalls, ID collisions and response types.
Separate required reachable bins from optional/excluded features.

All mandatory directed cases must pass with scoreboards drained and no unexpected protocol errors.
Aim for 100 reproducible random seeds after checker stabilization; report actual seeds and traffic volume.
Do not use seed count or one aggregate coverage percentage as a substitute for feature closure.
Record unresolved defects, coverage holes and justified exclusions.

Check VALID/payload stability during stalls, beat/LAST counts, write association and response routing.
Fairness/progress checks assume bounded delays and eventual readiness.
Demonstrate detection of an ID-routing fault and a data/beat fault.
Keep injected-fault runs separate from the clean final regression.

See the [project README](../README.md) for ownership and weekly milestones, and the [architecture](architecture.md) for implementation contracts.
