# Flagship 1 · TER rationing with delayed receipts

Independent Checkpoint 4 implementation of the frozen economic benchmark using [TER v0.6.0](../../../theory/academic.md#5-formal-architecture) and its [methodology](../../ter-methodology-notes.md). The generic deterministic selection, realization record, replay, and information filter are in [TER.lean](TERFlagship1/TER.lean). The economics and two-period composition are in [Rationing.lean](TERFlagship1/Rationing.lean). [Traces.lean](TERFlagship1/Traces.lean) states the four complete records and the replay as Lean equalities.

## Frozen economic assumptions

- Two agents simultaneously choose zero or one unit to request in each of two periods. Both choices remain available to attempt, including at zero stock. Both agents request in period 1. B always requests. In period 2, A abstains only after receiving a strictly positive period-1 receipt. A zero receipt does not suppress the request.
- One stock of identical, indivisible units opens at 0 or 3. The allocator sees the realized stock. Agents know the possible stocks, priority, and schedule. No replenishment or cancellation occurs. The allocator fills A first, then fills B from the remainder. Binding reservations immediately reduce unreserved stock, can accumulate per agent, and are handed over at final collection.
- Agents know their own selected actions and receive only their own truthful receipts. B receives its first receipt before period-2 choice. A receives its first receipt before period-2 choice in the early schedule and after period-2 settlement in the late schedule. Both agents receive their second receipts before collection. A receipt can reveal which opening stock occurred without the allocator exposing stock directly.

| Stage | Late | Early |
| --- | --- | --- |
| 1 | Period-1 selection | Period-1 selection |
| 2 | Period-1 realization and stock transition | Period-1 realization and stock transition |
| 3 | B receives period-1 receipt | B receives period-1 receipt |
| 4 | Period-2 selection | A receives period-1 receipt |
| 5 | Period-2 realization and stock transition | Period-2 selection |
| 6 | A receives period-1 receipt | Period-2 realization and stock transition |
| 7–8 | A, then B, receive period-2 receipts | A, then B, receive period-2 receipts |
| 9 | Collection | Collection |

The formalization adds no economic assumptions. It records one receipt per agent per period, including zero grants and abstentions, as required by the frozen traces. A local update follows each recipient's delivery before the next event. An agent remembers its own selection immediately after choosing. Ordered folds apply those updates to the current local state, with state carrying forward between updates. Stage numbers and delivery ordinals are audit fields.

## Canonical TER mapping

| TER model or constraint | Lean specification |
| --- | --- |
| 5.1 and Axiom 1 | `D` selects `C` from `Fhat` using preselection `M`. The public schedule and private observations enter `M`. The fixed policy responds only to the specified receipts. Valuation, its `G` and `H` inputs, and choice draws are inactive. |
| 5.2–5.3 and Axiom 2 | `ρ` supplies `F` as unreserved inventory and the A-first institution. Joint `R` settles the recorded profile `C` against that `F`. `P_i` reads each reservation and `P_sys` reads the total from the same `Y`. `K` states request bounds, stock feasibility, non-wastefulness, and priority independently of `R`. |
| 5.5 and Axiom 3 | `S` holds available and reserved stock. `T` carries the realized reservations into the next objective state. `σ` reports a recipient's realized reservation. `U` updates the current `M` from own actions and reports already delivered to that recipient. Before period 2 it has access only to first-settlement reports with delivery stages strictly before selection. |
| 5.4 and Axiom 4 | `CanContinue` evaluates unchanged available and reserved stock over one settlement interval. Given fixed requests, unchanged continuation requires the independently specified mandatory allocation `min(stock, total requests)` to be zero. The theorem rules out equality when that condition fails. |

TER leaves the concrete event order, observation and transition rules, outcome constraints, and economically relevant state for persistence to the specification. Those are explicit here. Collection reads cumulative valid reservations at the terminal stage. No later post-collection state is needed for the two-period brief. No conflict with the canonical definitions was encountered.

## Verified results

| Exact theorem statements | Proved result |
| --- | --- |
| `selection_mem`, `selected_from_Fhat`, `request_bound` | Selection is in the perceived set and requests are at most one. |
| `joint_realization_satisfies_K`, `run_allocation_constraints` | Each grant is at most its request, total grant is at most stock and equals the lesser of stock and total requests, and a positive B grant implies A was fully served. |
| `stock_conservation`, `stock_carries_over`, `run_stock_conservation`, `persistence_requires_feasible_continuation` | Grants plus closing stock equal opening stock, closing stock carries into period 2, collected stock plus ending unreserved stock equal the initial stock, and infeasible unchanged continuation implies a state change. |
| `selection_precedes_realization`, `mem_reportsBefore`, `deliveries_causal_and_truthful`, `preselection_reports_match_delivery_prefix` | Each selection precedes its realization. Each receipt follows, and matches the recipient's grant from, the source realization. A choice's reports equal the actual delivery prefix filtered by recipient and strict availability. |
| `preselection_private_inputs`, `selection_consistent_at_fixed_agent_inputs`, `late_receipt_cannot_change_A_second_selection` | The exact private histories determine the selections under fixed rules. In particular, varying hidden stock cannot affect A's period-2 choice under the late schedule. |
| `one_unit_individually_fillable`, `one_unit_cannot_fill_both`, `replay_factual`, `late_second_settlement_replay` | Either one-unit request can be filled alone, but both cannot be filled from one unit. Replay first reproduces `(1,0)` using the recorded period-2 actions and stock 1. Replacing only A's request gives `(0,1)` at the same `F`. |

Requests and grants are ordered `(A,B)`. Period-1 requests are `(1,1)` in every case. Stock 3 gives period-1 grants `(1,1)` and closes at 1. Stock 0 gives grants `(0,0)` and closes at 0. Period 2 opens at that closing stock and ends with zero unreserved units in all four traces.

| Opening stock | Schedule | A's first receipt | Period-2 requests | Period-2 grants | Collected (A,B) |
| ---: | --- | --- | --- | --- | --- |
| 3 | Late | 1 at stage 6 | `(1,1)` | `(1,0)` | `(2,1)` |
| 3 | Early | 1 at stage 4 | `(0,1)` | `(0,1)` | `(1,2)` |
| 0 | Late | 0 at stage 6 | `(1,1)` | `(0,0)` | `(0,0)` |
| 0 | Early | 0 at stage 4 | `(1,1)` | `(0,0)` | `(0,0)` |

The four frozen `trace_*` equalities include every receipt's source, recipient, quantity, stage and ordinal, both preselection histories, and both final private histories. Before period 1 neither agent has a private observation. Before period 2 both know their own first request, B has its first receipt, and A has its first receipt exactly in the early schedule. Given the two possible initial stocks, B can distinguish them in both schedules, A can distinguish them in the early schedule, and A's private inputs coincide across stocks in the late schedule.

The separate `trace_late_reversed` regression delivers A's period-2 receipt at stage 6 and its period-1 receipt at stage 7. Private updates and audit ordinals follow the same stage-ordered delivery list. A's history records the period-2 receipt before the period-1 receipt. Their audit ordinals are 2 and 3. Every opening stock gives the same requests, grants, stock and collection as the late schedule.

## Reproduce

The project pins Lean **4.37.0-rc1** (`0b77e12952ad39077d80d8bd6b66d601f225c321`) and Lake **5.0.0-src+0b77e12**. It uses Lean's library alone. The model and proofs take 538 lines across three modules. The audit adds 103 lines. The run uses two joint settlements, four deliveries, and one collection with fixed-size profiles. Proofs use subtype membership, reduction, finite case splits, and `omega` for natural-number arithmetic. [Audit.lean](TERFlagship1/Audit.lean) checks all 25 public theorems for their exact transitive axiom dependencies. Their union is `propext`, `Classical.choice`, and `Quot.sound`.

`SHA256SUMS` pins the TER v0.6.0 paper. With Elan's `lake` on `PATH`, run from the repository root to verify the historical snapshot `443fc56` in a temporary directory.

```sh
flagship_ter_checkout=$(mktemp -d)
git archive 443fc56 | tar -xf - -C "$flagship_ter_checkout"
cd "$flagship_ter_checkout/research/experiments/ter-flagship-1"
shasum -a 256 -c SHA256SUMS
lake build
lake env leanchecker --fresh -v TERFlagship1
lake env lean --stdin <<'LEAN'
import TERFlagship1
open TER.Flagship1
#eval trace .late 3
#eval trace .early 3
#eval trace .late 0
#eval trace .early 0
#eval trace .lateReversed 3
LEAN
cd ../../..
python3.14 -B run_tests.py research/tests/test_feedback_ordering_contract.py
python3.14 -B run_tests.py research/tests/test_scheduled_engine_contract.py
python3.14 -B run_tests.py research/tests/test_single_unit_allocation_contract.py
python3.14 -B run_tests.py
```

The warning-as-error build, fresh kernel replay, 25 guarded axiom checks, and the four frozen traces and reversed-delivery regression passed on arm64 macOS. The Python 3.14.7 focused runs passed 3, 30, and 2 tests respectively. The full suite passed all 366 tests with loopback available for its HTTP tests. [SHA256SUMS](SHA256SUMS) records the canonical and methodology source hashes, the Lean sources, and the pinned build configuration.

For the comparative checkpoint, freeze these exact traces and the fixed-state replay as evaluation inputs. Compare information timing and the scope of the proofs under the same economic assumptions. Matching outcomes establish benchmark agreement.
