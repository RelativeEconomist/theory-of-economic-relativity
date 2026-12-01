# Checkpoint 5 · Revised Flagship 1 comparison

**Recommendation: CLOSE FLAGSHIP 1.** Both Lean implementations passed equivalent fresh kernel replay and agree exactly on the four frozen traces and fixed-state settlement replay. This establishes agreement for the specified deterministic rationing mechanism. TER’s receipt-ordering fix also passed its separate regression. Architectural superiority and empirical validity remain untested. [Original report](checkpoint5-report.md) · [Adversarial review](REVIEW.md)

## Independence and timing of the fixture

Codex reviewed the competitor proposal before implementing TER, then performed the comparison in the same session. The review reports that exposure ran one way during design. Claude wrote the competitor proposal and Lean implementation, then authored the adversarial review. The implementations had separate authors, with asymmetric design exposure and author involvement in evaluation. Treat comparative judgments about simplicity and reuse as unblinded. [Review record](REVIEW.md#blocking-issues)

The economic brief and its expected cases were frozen before implementation. The shared four-trace fixture, including both agents’ complete private histories and the normalized replay record, was assembled after both implementations existed. Its hash identifies the archived comparison inputs. The resulting checks establish exact retrospective agreement on those inputs. [Fixture](evidence/SharedInputs.json) · [Fixture and source hashes](evidence/evidence.sha256) · [Lean equality checks](evidence/SharedCheck.lean)

## What the proofs establish

The shared checks cover both schedules at stocks 0 and 3, including stock, requests, grants, receipt stages and ordinals, private histories, and collection. With stock 3, early receipt moves the final unit from A to B because A’s prescribed rule B3 suppresses a second request after a positive receipt. At stock 0, timing changes A’s private history while both economic outcomes agree. For factual replay at stock one, both return grants `(1,0)`. Changing only A’s request yields `(0,1)`. [Checked results](evidence/shared-check.log) · [Frozen economic assumptions](evidence/independent-architecture-proposal.md#22-benchmark-specific-economic-assumptions)

| Obligation | TER implementation | Competitor implementation |
|---|---|---|
| Selection and realization | `D` takes the agent-side model and returns a member of the perceived menu. `R` takes actions and objective conditions. `K` checks the two-agent allocation. | Policies take private histories and return bounded requests. Serial allocation satisfies the resource and priority constraints and is unique under the stated conditions on priority and allocation. |
| Timing and information | The delivery filter checks recipient and strict availability. `U` receives local inputs. The run proofs cover the two frozen schedules and the reversed-delivery regression at arbitrary opening stock. | A decidable well-formedness predicate supports arbitrary finite horizons and priority lists under its hypotheses. The prefix privacy theorem requires equal projected private events and equal own delivered grants. |
| Transition and replay | `T` carries reservations and stock. The one-interval persistence implication follows from conservation and the mandatory-grant rule. The replay interface is generic over deterministic `R`. | Settlement deducts stock and collection sums grants. General conservation and carryover proofs use schedule conditions. Fixed-state replay is verified for the benchmark. |

TER’s selection membership proof uses the result type, and factual replay reduces to the recorded application of `R`. These are interface guarantees. Both benchmark implementations use every binary attempt in the perceived menu or its counterpart, including requests that cannot be filled. Neither implements belief updating or inference about hidden stock, valuation, optimization, or stochastic choice. Distinguishability from the recorded receipts is a property of these cases. [TER interfaces](evidence/ter/research/experiments/ter-flagship-1/TERFlagship1/TER.lean) · [Competitor theorem map](evidence/competitor/README.md#theorem-map)

The competitor’s general results establish support for additional agents and periods within serial, single-good settlement and its schedule conditions. Its scheduler fixes serial allocation. TER’s Lean `run`, `T`, and `ρ` are concrete and its `DecisionProcess` is deterministic. Canonical TER describes stochastic choice and model-specific transitions. The Lean effort to cover those cases, additional goods, alternative institutions, or general prefix privacy is unmeasured. Cross-model equality for every opening stock is also unproved. [Canonical architecture](../../../theory/academic.md#5-formal-architecture) · [Competitor schedule and transition](evidence/competitor/IndependentArch/Schedule/Basic.lean)

## Archived complexity under unequal proof scope

These measurements describe the original Checkpoint 5 source snapshots, before the TER receipt-ordering fix. The final audit below uses the current TER source manifest.

| Source group | Code lines | Definition lines | Theorem lines | Named theorems |
|---|---:|---:|---:|---:|
| TER generic interfaces | 44 | 20 | 21 | 3 |
| TER two-agent model and run | 246 | 141 | 102 | 14 |
| TER traces and replay | 119 | 42 | 74 | 7 |
| Competitor general allocation | 242 | 15 | 210 | 22 |
| Competitor general schedule engine | 837 | 137 | 649 | 66 |
| Competitor data and benchmark checks | 237 | 52 | 170 | 32 |

Counts exclude comments and blanks. Definition lines include types and instances, and theorem lines include statements and proofs. Import and audit modules add 50 TER and 68 competitor code lines. The original benchmark rows grouped different responsibilities. TER’s benchmark files contain the economic model and run. The competitor’s benchmark files call a separately verified engine. The 24 and 120 theorem counts include helper results, and the different scopes prevent an estimate of relative cost from these totals. [Per-file counts](evidence/metrics.json) · [Counting method](evidence/measure.py)

For the matched closed checks, the four-trace equality reaches **189 TER and 102 competitor code lines** in named project declarations. The replay equality reaches **139 and 97** respectively. These counts follow Lean’s `ConstantInfo.getUsedConstantsAsSet` through the shared harness and each project, then count each handwritten named declaration once. They exclude the harness, generated declarations, anonymous instances, and libraries. All four equalities use `decide` and reach zero named project theorems. This measures the referenced source footprint of the closed checks. General proof costs remain unmeasured on matched obligations. [Shared proof roots](evidence/SharedCheck.lean) · [Source counting method](evidence/measure.py)

The matched equalities depend on `propext` and `Classical.choice` for TER and `propext` for the competitor. Over all audited project theorems the union also includes `Quot.sound`. TER uses the Lean distribution alone. The competitor imports Mathlib and pins nine packages including its transitive dependencies. The review records 18,313 Lake jobs and a 7.8 GB dependency cache for that run. These figures include dependency machinery, and the cache was reused during verification. There is no matched build-time or authoring-effort measurement. [Proof audit](evidence/shared-check.log) · [Dependency lock](evidence/competitor/lake-manifest.json) · [Review of costs](REVIEW.md#review-questions)

## TER receipt-ordering fix

The original implementation listed A’s receipts by source period. Reversing their delivery stages reproduced the defect. A’s history appended the period-1 receipt first, and its audit ordinal preceded the period-2 receipt despite arriving later. The corrected `receiptDeliveries` inserts each receipt by declared delivery stage. Both the private-update fold and audit ordinal assignment use that ordered list, as required by canonical Model 5.5. [Archived receipt handling](evidence/ter/research/experiments/ter-flagship-1/TERFlagship1/Rationing.lean) · [Current receipt handling](../ter-flagship-1/TERFlagship1/Rationing.lean) · [Canonical event order](../../../theory/academic.md#55-dynamic-feedback-model)

The `lateReversed` regression passed in the clean build and fresh TER kernel replay. A’s private history appends the period-2 receipt first, at stage 6, then the period-1 receipt at stage 7. Their audit ordinals are 2 and 3. For every opening stock, the theorem preserves both preselection histories, B’s final history, requests, grants, opening and closing stocks, and collection from the original late schedule. At stock 3 the executable trace still gives grants `(1,1)` then `(1,0)`, stock `3 → 1 → 0`, and collection `(2,1)`. This schedule is a TER regression outside the four frozen cases. [Regression theorem and trace](../ter-flagship-1/TERFlagship1/Traces.lean)

## Final verification

Both clean project builds passed with Lean 4.37.0-rc1 at commit `0b77e12952ad39077d80d8bd6b66d601f225c321`. The competitor used the cached dependency builds for all nine verified lockfile revisions, including Mathlib `31ce06eaadf4a200c0e1407c5f10953cf606b8f8`. Its build emitted the existing Mathlib module-system warnings. [Competitor lockfile](evidence/competitor/lake-manifest.json)

| Check | Result |
|---|---|
| Fresh Lean kernel replay | **PASS for both** · `leanchecker --fresh -v TERFlagship1` and `leanchecker --fresh -v IndependentArch` both exited 0. Each run started from an empty kernel environment and replayed its pinned import closure. |
| Sources and dependencies | **PASS** · Current TER and archived competitor manifests match both project copies. The archived comparison inputs and frozen proposal also match their hashes. |
| Theorem audits and proof-source scan | **PASS** · 25 TER public theorems, 120 competitor named theorems including the 55 shipped audit entries, and four shared equalities. The only axiom dependencies are `propext`, `Classical.choice`, and `Quot.sound`. Source scans found no `sorry`, `admit`, custom axioms, or `native_decide`. |
| Frozen traces and settlement replay | **PASS** · The archived `SharedCheck.lean` compiles as written against both clean builds. Its expected records match the frozen JSON field for field. |
| TER `lateReversed` regression | **PASS** · The exact trace proof and executable run verify delivery order and ordinals. The proof preserves economic outcomes for every opening stock. |

The original archive records fresh replay for TER and replay of the competitor’s 11 project modules using imported environments. Its audit and manifest files describe that earlier source snapshot. [Archived verification record](evidence/EVIDENCE.md) · [Current TER audit](../ter-flagship-1/TERFlagship1/Audit.lean) · [Full competitor audit](evidence/competitor-all-audit.lean)

### Reproduction inputs

The final checks use the live TER manifest for the corrected implementation and the archived competitor manifest for the unchanged implementation. The frozen fixture, comparison proof, and competitor proposal retain their original digests.

| Input | SHA-256 |
|---|---|
| TER manifest used in the final checks | `2b66487ef9ef232949196c2caff712854c929fc39dfa469021ae67952c6286b3` |
| [Current TER manifest](../ter-flagship-1/SHA256SUMS) after the `DecisionProcess` documentation edit | `a45f6450505792218a927de5fa9b997c2238d6154968c0aef5bc476ee442dfd9` |
| [Competitor manifest](evidence/competitor-sources.sha256) | `9280653715091a2ae35d74fcc31d0467bcddd13b96f08ec3af11c4af59e0c2a7` |
| [Shared fixture](evidence/SharedInputs.json) | `3e37fccc3abca099d12981b72afcead317775744c2ae1486c9f148b0f9b2705d` |
| [Shared Lean check](evidence/SharedCheck.lean) | `8f9303077b886ee00b9092ef2595c48806735a8f17339a8b5e8be3311912d9a6` |
| [Frozen proposal](evidence/independent-architecture-proposal.md) | `1cfed746e453e83dfa8575274c9e383af6c7efbcc524d1024ed4af9bd88a45f9` |

With Elan on `PATH`, run from the repository root. The commands extract TER snapshot `443fc56`, including its v0.6.0 paper. Set `flagship_competitor_project` to the absolute path of a clean competitor project copy and `flagship_evidence_dir` to the absolute path of the archived evidence. Prepare the competitor’s dependency cache from its lockfile. The TER build includes its guarded axiom audit and `lateReversed` theorem. [TER reproduction commands](../ter-flagship-1/README.md#reproduce) · [Competitor dependency setup](evidence/competitor/README.md#verify)

```sh
flagship_ter_checkout=$(mktemp -d)
git archive 443fc56 | tar -xf - -C "$flagship_ter_checkout"
flagship_ter_project="$flagship_ter_checkout/research/experiments/ter-flagship-1"
(cd "$flagship_ter_project" && shasum -a 256 -c SHA256SUMS && lake build &&
  lake env leanchecker --fresh -v TERFlagship1)
(cd "$flagship_competitor_project" &&
  shasum -a 256 -c "$flagship_evidence_dir/competitor-sources.sha256" && lake build &&
  lake env leanchecker --fresh -v IndependentArch &&
  lake env lean AxiomAudit.lean && lake env lean "$flagship_evidence_dir/competitor-all-audit.lean")
flagship_ter_path=$(cd "$flagship_ter_project" && lake env printenv LEAN_PATH)
flagship_competitor_path=$(cd "$flagship_competitor_project" && lake env printenv LEAN_PATH)
(cd "$flagship_ter_project" &&
  LEAN_PATH="$flagship_ter_path:$flagship_competitor_path" lean "$flagship_evidence_dir/SharedCheck.lean")
```

## Remaining methodological limitations

The [independence and fixture limitations](#independence-and-timing-of-the-fixture) and [unequal proof scopes](#archived-complexity-under-unequal-proof-scope) still bound the comparison. Matched-obligation effort and extension costs remain unmeasured. The four shared equalities establish agreement on the frozen inputs, and the reordered-delivery theorem applies to TER’s separate regression. No verification blocker remains within Flagship 1’s scope.
