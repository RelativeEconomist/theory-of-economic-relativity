# IndependentArch — Lean 4 formalization (Milestones 1–3)

Formalizes the frozen proposal `../independent-architecture-proposal.md`
(Revision 4, SHA-256
`1cfed746e453e83dfa8575274c9e383af6c7efbcc524d1024ed4af9bd88a45f9`).

- Milestone 1: serial priority allocation over remaining stock, T1–T5.
- Milestone 2: events, well-formed schedules, transitions, runs, private
  histories, audit log; T8–T12; benchmark traces T16.
- Milestone 3: privacy (T13), measurability (T14), benchmark information
  results T15, T17–T21, counterexamples C7, C8.

## Versions

| Component | Version |
|---|---|
| Lean | 4.37.0-rc1 (commit `0b77e12952ad39077d80d8bd6b66d601f225c321`), toolchain `leanprover/lean4:v4.37.0-rc1` |
| Mathlib | tag `v4.37.0-rc1`, commit `31ce06eaadf4a200c0e1407c5f10953cf606b8f8` |
| Lake manifest | `lake-manifest.json` (pins all transitive dependencies) |
| elan | 4.4.0 |

## Layout

| File | Contents |
|---|---|
| `IndependentArch/Allocation/Basic.lean` | `listSum`, `serial`, `rem`, and the A1–A4 predicates (general `I`, no benchmark data) |
| `IndependentArch/Allocation/Theorems.lean` | T1–T5 and their corollaries (general) |
| `IndependentArch/Allocation/StockTheorems.lean` | T6, T7 (general) |
| `IndependentArch/Benchmark/Data.lean` | E1 population `{A, B}`, priority `[A, B]`, and the §4 stock-1 evaluations |
| `IndependentArch/Schedule/Basic.lean` | `Obs`, `Event`, `AuditReceipt`, `Model`, `Config`, `init`, `step`, `runL`/`run`, `WF_F`, `WF_C`, `WF` (decidable) |
| `IndependentArch/Schedule/Lists.lean` | generic list lemmas (once-occurrence, "comes before") |
| `IndependentArch/Schedule/Theorems.lean` | T8–T12 (general) |
| `IndependentArch/Benchmark/Traces.lean` | E5 policies, `S_LATE`, `S_EARLY`, WF checks, T16 records, §4 pre-lock histories |
| `IndependentArch/Schedule/Privacy.lean` | `proj`, `obsStep` replay, `preLockHist`; T13, T14 (general) |
| `IndependentArch/Benchmark/Information.lean` | T15, T17–T21, C7, C8 (benchmark) |
| `AxiomAudit.lean` | `#print axioms` for every theorem |

## Theorem map

| Proposal | Lean | Explicit hypotheses |
|---|---|---|
| T1 | `serial_le_req` | none |
| T2 | `serial_sum_eq_min` | `π.Nodup` |
| T3 | `serial_conservation`, corollary `serial_feasible` (A2) | `π.Nodup` |
| T4 | `serial_priority` | `π.Nodup`, `[i, j] <+ π`, `0 < serial π s r j` |
| T5 | `serial_unique` (on `π`); `serial_unique_fun` (as functions) | `π.Nodup`, A1, A3, A4 on `π`; `serial_unique_fun` also needs `∀ i, i ∈ π` |
| — | `serial_satisfies_axioms` | `π.Nodup` |
| T8 (open = grants + close) | `run_open_eq` | `π.Nodup` (no WF needed) |
| T8 (carryover) | `run_carryover` | `WF_F n S`, `t ∈ T`, `t < n` |
| T8 (opening stock) | `run_open_one` | `WF_F n S`, `1 ≤ n` |
| T9 | `run_grant_bounds` | `π.Nodup`, `WF_F n S`, `t ∈ T` |
| T10 | `collection_backed` | `π.Nodup`, `WF M S` (n ≥ 1 and n = 0 clauses) |
| T11 (qty) | `audit_truthful` | `WF_F n S` |
| T11 (ordinals) | `audit_ord` | none |
| T11 (stages, schedule order) | `audit_stages` | none |
| T11 (completeness, `|audit| = |π|·n`) | `audit_complete` | `π.Nodup`, `∀ i, i ∈ π`, `WF M S` |
| T12 | `receipt_causal` | `WF_F n S`, `S = P ++ R` |
| T13 | `privacy_noninterference` | one model; `WF_F` for both schedules; `S = P ++ R`, `S' = P' ++ R'`; `proj i P = proj i P'`; equal own grants on `deliver i t ∈ proj i P` |
| T14 | `requests_measurable` (via `run_req_eq_policy`) | one model; `WF_F` for both; `t ∈ T`; equal pre-lock histories ∀ i |
| T15 | `hidden_stock_changes_grants` (+ `hidden_stock_witness_values`, `period2_equal_requests_remark`) | benchmark model; `S ∈ {S_LATE, S_EARLY}` |
| T16 | `case1_record`, `case2_record`, `case3a_record`, `case3b_record` | by `decide` |
| T17 | `timing_changes_requests_and_grants` | by `decide` |
| T18 | `schedules_differ_by_one_move` | by `decide` |
| T19 | `zero_receipt_no_suppression` | by `decide` |
| T20 | `late_counterfactual_replay` | by `decide` |
| T21 | `ordinal_projection_insufficient_zero`, `ordinal_projection_insufficient_three` | by `decide` |
| C7 | `C7_global_ordinals_break_privacy`, `C7_hist_by_T13` | one-period instance `model1` |
| C8 | `C8_unconditional_noninterference_false` | by `decide` |
| T6 | `serial_monotone_stock` | `s ≤ s'` |
| T7 (singleton) | `serial_stock_one_singleton` | `i ∈ π` |
| T7 (not both) | `stock_one_not_both`; corollary `serial_stock_one_not_both` | `a ≠ b`, `a ∈ π`, `b ∈ π`, A2 at stock 1; corollary adds `π.Nodup` |

## Verify

```sh
export PATH="$HOME/.elan/bin:$PATH"
lake exe cache get        # prebuilt Mathlib
lake build                # elaborates and kernel-checks every declaration
lake env lean AxiomAudit.lean
```
