<!-- Recovered verbatim from Codex session rollout-2026-11-25T13-57-24-01a214b6, message at 2026-11-27T21:51:13.149Z -->

# Checkpoint 5 · Controlled architectural comparison

**Both implementations passed verification and agree exactly on the four frozen traces and fixed-state settlement replay.** The competitor proves more general results for its single-good priority model. TER makes the settlement boundary and the distinction between objective transitions and agent updates explicit. Flagship 1 supports both findings and gives no basis for ranking the architectures overall.

## Verification and frozen results

Both projects rebuilt in temporary copies using Lean **4.37.0-rc1**. TER passed fresh kernel replay. The competitor passed kernel replay for all 11 project modules, with its nine dependency revisions matching the lockfile. Its build emitted Mathlib module-system warnings. TER’s recorded hashes and the frozen Revision 4 proposal hash matched. The competitor’s Lean source hashes were recorded for this checkpoint.

All **24 TER** and **120 competitor** explicit theorem declarations were audited. The competitor’s shipped audit covers 55, so a supplemental audit covered the other 65. Across both projects, the only axiom dependencies were `propext`, `Classical.choice`, and `Quot.sound`. [Source manifests, commands, and audit logs](/private/tmp/ter-checkpoint5.r2Eh18/checkpoint5-evidence.zip)

Independent Lean projections matched the shared fixture on stock, requests, grants, receipt quantities and stages, both agents’ preselection and final private histories, and collection.

| Opening stock | A’s first receipt | Period-2 requests | Period-2 grants | Collected `(A,B)` |
|---:|---|---|---|---|
| 3 | Late, stage 6 | `(1,1)` | `(1,0)` | `(2,1)` |
| 3 | Early, stage 4 | `(0,1)` | `(0,1)` | `(1,2)` |
| 0 | Late, stage 6 | `(1,1)` | `(0,0)` | `(0,0)` |
| 0 | Early, stage 4 | `(1,1)` | `(0,0)` | `(0,0)` |

Both reproduced the factual late settlement `(1,0)` at stock one, then obtained `(0,1)` by changing only A’s request. At zero stock, moving the receipt changes A’s private information while requests, grants, quantities, and delivery ordinals agree. The audit stage preserves that distinction. [Frozen fixture](/private/tmp/ter-checkpoint5.r2Eh18/SharedInputs.json)

**Fixture SHA-256** `3e37fccc3abca099d12981b72afcead317775744c2ae1486c9f148b0f9b2705d`

## Architecture and proof scope

| Boundary | TER | Independent architecture |
|---|---|---|
| Selection | `D` selects from the perceived feasible set using preselection `M`. Both attempts remain available at zero stock. | A deterministic policy maps each private pre-lock history into `Fin (κ+1)`. One lock fixes the request profile. |
| Realization and replay | Joint `R(C,F)` produces `Y`, with separate readouts and an independently stated constraint `K`. Replay holds the recorded `F` fixed. | `settle` applies serial allocation to the locked requests and opening stock. Replay changes one request in the recorded pre-settlement configuration. |
| Information and feedback | `σ` produces truthful receipts. Recipient and stage determine availability. `U` updates private state separately from objective transition `T`. | Event transitions update histories and audit records. A general prefix theorem proves private-history equality given equal private event projections and equal own delivered grants. |
| Transition and persistence | `T` carries available stock and reservations. An explicit `CanContinue` theorem rules out unchanged state when the fixed requests require a positive grant. | Settlement deducts grants, and final collection sums recorded grants. Conservation, carryover, and receipt audit properties hold across well-formed schedules. |

The competitor verifies finite priority lists, arbitrary horizons within its schedule rules, allocation uniqueness, and fixed-request stock monotonicity. TER verifies generic typed selection, replay, and delivery filtering, with economic run proofs specialized to two agents and two periods. TER’s trace equalities explicitly include both agents’ final histories. [Canonical TER](/Users/francisco/Development/theory-of-economic-relativity/theory/academic.md:221) · [TER mapping](/Users/francisco/Development/theory-of-economic-relativity/research/experiments/ter-flagship-1/README.md:24) · [Competitor theorem map](/Users/francisco/Development/theory-of-economic-relativity/econ-lean-competitor/IndependentArch/README.md:38)

## Measured complexity

Code lines exclude comments and blanks. Definition lines include types and instances. Theorem lines include statements and proof bodies.

| Lean source group | Physical / code lines | Definition lines | Theorem lines |
|---|---:|---:|---:|
| TER generic interfaces | 61 / 44 | 20 | 21 |
| TER benchmark | 445 / 365 | 183 | 176 |
| TER imports and audit | 100 / 50 | 0 | 0 |
| Competitor general allocation | 376 / 242 | 15 | 210 |
| Competitor general event engine | 1,124 / 837 | 137 | 649 |
| Competitor benchmark | 386 / 237 | 52 | 170 |
| Competitor imports and audit | 82 / 68 | 0 | 0 |

The competitor’s benchmark layer is smaller because it can call a separately proved engine. The largest source cost is the general schedule and prefix proofs. TER’s two-period composition is easier to inspect locally, with timing represented in both stage definitions and delivery construction. The competitor’s settlement branch repeats the same allocation expression. Those are concrete simplification opportunities. [Per-file measurements](/private/tmp/ter-checkpoint5.r2Eh18/metrics.json)

## Limits and next benchmark

Additional agents and periods are verified for the competitor within its serial, single-good model, including the requirement that settlement precede the next lock. Its priority list can vary, while `step` currently fixes the allocation algorithm. TER’s interfaces permit alternative realization rules, transitions, and stochastic choice, with extension costs still untested. Multiple goods and stochastic decisions remain unverified in both projects.

**Next flagship: bank-run identification.** Reuse the frozen protocol and agree on matched proof obligations before either implementation starts. Prioritize factual replay at fixed requests and queue, conservation of cash and funded claims, and the existing case where two request profiles produce the same aggregate payment. That gives the next comparison a concrete test of information loss and proof reuse beyond trace agreement. [Bank-run baseline](/Users/francisco/Development/theory-of-economic-relativity/research/experiments/bank_run_identification/comparison.md)
