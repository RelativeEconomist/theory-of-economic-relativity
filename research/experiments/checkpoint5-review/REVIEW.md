# Checkpoint 5 · Adversarial review

**Recommendation: REVISE.** The verification is sound. Both Lean projects check, use only standard axioms, and agree exactly on the four traces and the replay. Four issues block approval: three in the report's framing and method, and one about how the comparison was set up. None of them requires changing either implementation.

**Reviewer conflict.** This reviewer (Claude) wrote the competitor's proposal and its Lean implementation. Weigh findings that favour the competitor accordingly.

## Evidence base

- **Evidence archive.** The `/private/tmp/ter-checkpoint5.r2Eh18/` evidence is copied to [`evidence/`](evidence/), without the competitor's 7.8 GB `.lake` cache. `evidence.sha256`, `competitor-sources.sha256` and TER's `SHA256SUMS` all pass against the live trees.
- **The report.** It existed only as a Codex chat message. It is recovered verbatim as [`checkpoint5-report.md`](checkpoint5-report.md), from session `rollout-2026-11-25T13-57-24-01a214b6…` at 2026-11-27T21:51Z.
- **Audit logs.** They cover 24 TER and 120 competitor declarations. The only axioms are `propext`, `Classical.choice` and `Quot.sound`. In `SharedCheck`, all four equalities hold by `decide`.

## Blocking issues

| # | Severity | Issue | Evidence |
|---|---|---|---|
| B1 | High | **Independence was not controlled and is not disclosed.** The Codex session that wrote the TER implementation (Checkpoint 4) had reviewed the competitor proposal three times the day before. The same session then wrote the comparison. The competitor was designed without seeing TER, so exposure ran one way only. | The Codex log shows proposal reviews on Nov 26 at 20:41, 23:35 and 23:42Z, and the freeze check on Nov 27 at 00:01Z. TER files were edited from 21:08 to 21:15Z on Nov 27, and the Checkpoint 5 prompt came at 21:41Z, all in one session. The Checkpoint 4 prompt forbade reading the competitor's *source*, not its proposal. |
| B2 | High | **The line counts are not adjusted for theorem coverage, although the Checkpoint 5 prompt required it.** The groups are also asymmetric. TER's "benchmark" group holds its whole economic model (`R`, `K`, `T`, `D`, `run`). The competitor's "benchmark" group holds only data and traces. Raw counts also mix a 2-agent, 2-period model with a general engine for any number of agents and periods. Theorem counts (24 vs 120) mix headline results with helper lemmas. | `metrics.json`; `measure.py` `category()`; the report's complexity table, followed by one qualifying sentence. |
| B3 | Medium | **Some TER generality claims are presented as facts but are hypotheses.** The report says "TER's interfaces permit alternative realization rules, transitions, and stochastic choice." In the code, `DecisionProcess` is deterministic by its own docstring, and `T` and `ρ` are concrete in `Rationing.lean`. Only `realize` and `replay` are generic, over `R`. The Checkpoint 5 prompt required unsupported generality to be stated as a hypothesis. | `TER.lean:5-8`, `Rationing.lean` `T` and `ρ`. |
| B4 | Medium | **The "frozen" fixture was written after both implementations existed.** `SharedInputs.json` (13:44) is dated after both implementations. The only expectations fixed before implementation are the brief's three expected cases. The four complete traces, private histories included, confirm agreement after the fact; they were never pre-registered. | File timestamps; `EVIDENCE.md`. |

## Review questions

1. **Are the economic assumptions identical?** Yes on the benchmark instance. The competitor's general theorems add conditions on the event schedule (well-formedness `WF_F`/`WF_C`, `π.Nodup`). These restrict scheduling, not economics. TER puts the public schedule in `M`; the competitor's policies never receive it. No outcome is affected, because the request rules B1–B3 ignore the schedule. Equivalence is checked only for opening stocks {0, 3}. No theorem relates the two models at other stocks. *(Low)*
2. **Do the Lean proofs establish the claims?** Yes for the stated statements, with two caveats.
   - **TER's general theorems are mostly true by definition.** `selection_mem` is a subtype projection, and `replay_factual` and `late_receipt_cannot_change_A_second_selection` hold by `rfl`. `persistence_requires_feasible_continuation` defines `CanContinue` as `min stock requests = 0` over one interval, so the theorem restates conservation. The report presents it as a distinctive TER capability. *(Medium)*
   - **TER does not show its constraints `K` determine `R` uniquely.** The competitor proves the equivalent result as T5. *(Low)*
3. **Is the complexity comparison fair?** No; see B2.
   - **Mathlib's weight is not reported.** The competitor depends on Mathlib (18,313 build jobs, 7.8 GB cache), though only two files import it. TER uses Lean's core library alone.
   - **Effort is not reported.** The competitor went through four proposal revisions and four milestones. TER was written in about 7 minutes of edits.
   - **Kernel replay differs.** TER ran `leanchecker --fresh`. The competitor replayed only its 11 project modules, without `--fresh`. *(Medium)*
4. **Are TER's strengths and limits described accurately?** Partly. The real strengths are understated: types enforce the boundaries. `D` sees only `M`, `U` receives only a `LocalInput`, and `R` has no agent-side input. Replay is a generic, first-class operation. The weaknesses are omitted; see A2 for the ordering defect and B3 for the overstated generality.
5. **Is the competitor's broader proof coverage kept separate from superiority?** Mostly. "No basis for ranking" is the correct conclusion. But the framing is lopsided: the competitor's results are framed as extra proof effort, and TER's boundaries as architecture. Part of the competitor's generality is itself architectural; see A2. Part of TER's narrow scope is an implementation choice that could be generalized. *(Medium)*
6. **Were important limits overlooked?** Yes; see A1. In both models, agents follow fixed, exogenous request rules: no beliefs, no optimization, no inference about the hidden stock. The timing effect (T17) therefore follows from the assumed rule B2, not from economic behaviour. The model has one indivisible good, no prices and no randomness. TER's "A can distinguish stocks" in its README is not stated as a theorem. *(High importance)*
7. **Does the bank-run benchmark test new capabilities?** Only partly, as currently proposed. Of its three priorities:
   - Fixed-state replay is already covered by T20 and TER's `replay`.
   - Cash conservation is already covered by T10 and TER's `run_stock_conservation`.
   - Two request profiles giving the same aggregate payment repeats T21's point, that a coarse projection loses information.

   The existing Python study already found identical outcome laws across architectures. Matched outcomes cannot separate the architectures. *(High)*

## Three most important architectural findings

- **A1. Flagship 1 does not use TER's distinctive primitives.**
  - Valuation `V`, its inputs `G` and `H`, choice draws, and any gap between perceived and objective feasibility are all inactive.
  - The perceived feasible set `F̂` is every action, so `selected_from_Fhat` holds trivially.
  - What the benchmark tests is bookkeeping: allocation, event order, information filtering and replay. Both architectures share these, so agreement was expected.
- **A2. How the schedule is represented is the real structural difference, and it cuts both ways.**
  - **Competitor:** the schedule is a list of events, and its well-formedness is decidable. That makes general timing and privacy theorems possible (T13, T14), and a schedule change is a single list edit (T18).
  - **TER:** timing lives in hand-written stage tables and filters. `finalModel` and the audit ordinals (`zipIdx`) order receipts by their position in `receiptDeliveries`, not by stage. Any schedule where A's period-1 receipt arrives after its period-2 receipt would put the history and ordinals in the wrong order, against the event order canonical §5.5 requires. The two benchmark schedules are unaffected.
  - **TER's counter-strength:** types enforce the information boundary. The competitor instead proves that boundary as a theorem over one shared configuration record, and its `step` fixes serial allocation, where TER's `replay` is generic over `R`.
- **A3. Most of the coverage gap is scope, not architecture.**
  - The competitor's generality cost about 1,100 lines of engine code and proofs.
  - TER's 2-agent, 2-period specialization was an implementation choice, and its run theorems already hold for every opening stock.
  - Whether TER can reach a T13-style general privacy result at a similar cost has not been tested.

## Methodology improvements

1. **Pre-register.** Before either side implements, agree the obligation statements, the fixture and the benchmark brief, and tag them in git. Today the evidence is untracked, and the report linked only to `/private/tmp`.
2. **Separate authors.** Use separate implementer and evaluator sessions, with no exposure to the other side, and keep a log of what each was shown.
3. **Measure cost per obligation.** For each matched obligation, count the statement, the proof and the transitive project lemmas it uses. Also report dependency footprint, build time and authoring effort.
4. **Cover all stocks.** Add a cross-model equivalence theorem over every opening stock, not just {0, 3}.
5. **Measure extension cost.** Run timed probes: add a third agent, add a third period, swap the allocation rule, and reorder deliveries. That last probe would surface A2.
6. **Verify uniformly.** Run `leanchecker --fresh` on both projects.
7. **Fix the stale index.** `research/README.md` still lists Flagship 1 as "planned" and calls the bank run "Flagship 2 (completed baseline)".

## Flagship 2

Do not start it until B1–B4 are resolved in a revised Checkpoint 5 report and the Flagship 1 materials are frozen in git; committing is the owner's decision. Then start the bank-run benchmark only with obligations that exercise capabilities Flagship 1 did not:

- a random service order recorded in the realization conditions `F`, with replay that keeps the realized draw fixed (canonical §5.2);
- exact mixed-strategy equilibrium consistency (§5.7), for example the early-request probabilities 3/11, 1/4 and 27/35;
- disclosure acting through `M` and valuation;
- results for any number of depositors.

Use fresh implementer sessions for both sides.
