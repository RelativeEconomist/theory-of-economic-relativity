# TER Research Framework

Practical guide to building, running, and extending TER specifications in code.

This file is the practical companion to [`../theory/academic.md`](../theory/academic.md) (canonical theory) and [`ter-methodology-notes.md`](ter-methodology-notes.md) (deeper modeling discipline and variable boundary guidance). It does not restate the theory — see those files for definitions, axioms, and modeling judgment calls. For contribution workflow (proposing changes, submission checklist, reporting a TER problem), see [`../CONTRIBUTING.md`](../CONTRIBUTING.md).

In short: this file is *how to use the software* — the API, test structure, and running results. [`ter-methodology-notes.md`](ter-methodology-notes.md) is *how to specify TER correctly* — where a concept belongs among the variables and how to avoid known modeling mistakes.

## Start Here

1. Read the [formal architecture](../theory/academic.md#5-formal-architecture) or the [v0.6.0 release notes draft](proposals/ter-v0.6.0-release-notes.md).
2. Review the modeling guidance in [`ter-methodology-notes.md`](ter-methodology-notes.md) before writing a new specification.
3. Run the suite and read [`test_01_basic_agent_choice.py`](tests/test_01_basic_agent_choice.py) — the simplest scenario, and the clearest map from a plain economic question to the API below.
4. Modify an existing test.
5. Create a new test.

## Running Tests

Run the suite from the repo root with Python 3.10 or newer:

    python3 run_tests.py

It runs every `test_*.py` in `research/tests/` and `research/reproductions/`, prints one ✓ or ✗ per test, and exits nonzero on any failure or if no tests are found.

Run a single test file by its path, from the repo root:

    python3 run_tests.py research/tests/test_24_cobweb_oscillation.py

For unittest's own verbose output, run it as a module instead:

    python3 -m unittest research.tests.test_24_cobweb_oscillation -v

## Architectural Research

### Canonical theory

**Current baseline.** TER v0.6.1 defines the objects, axioms, and models used to assess TER specifications. [Canonical paper](../theory/academic.md)

### Research status and reproduction

Use the flagship benchmarks and shared interfaces as baselines for new work. Historical pilots, proposals, and evidence stay at their recorded paths.

Keep the TER repository layout and run Lake from each project directory. Its `lean-toolchain` pins Lean and `lake-manifest.json` pins the exact library revisions. Ignored `.lake/` caches are disposable. For historical results, use the TER commit named in the reproduction recipe. Flagship 1 uses `443fc56`, which contains the v0.6.0 paper required by its checksum manifest. [Flagship 1 reproduction](experiments/ter-flagship-1/README.md#reproduce)

The four Econlib correspondences reuse Daniel Lyng's Econlib at `d7bd947`, whose lockfile pins Mathlib and Optlib. The competitor and historical pilot pin Mathlib separately. These libraries use Apache 2.0. [Econlib source](https://github.com/danlyng/Econlib/tree/d7bd9477476cade1c6695c8891746048ceddc52f) · [Econlib license](https://github.com/danlyng/Econlib/blob/d7bd9477476cade1c6695c8891746048ceddc52f/LICENSE) · [Mathlib license](https://github.com/leanprover-community/mathlib4/blob/8a178386ffc0f5fef0b77738bb5449d50efeea95/LICENSE) · [Optlib license](https://github.com/danlyng/optlib/blob/14bc8b7c3a47f29cc00625c4d3497ac0abd3d1b8/LICENSE.txt)

### Completed experiments

- **Bank-run identification comparison (completed, synthetic).** TER, Architecture B, and the conventional model agreed on 648 exact histories, equilibrium sets, and forecast laws for the specified game. [Results and reproduction commands](experiments/bank_run_identification/comparison.md)
- **Lean economics pilot (completed, historical, kernel-verified).** Verified finite choice and joint resource conservation, and established overlap with TER for the one-stage model. [Pilot and proof checks](experiments/lean-econ-pilot/README.md)
- **Econlib Cobb–Douglas correspondence (completed, kernel-verified).** Econlib's verified Cobb–Douglas demand theorem maps into TER Model 5.1 with the `DecisionProcess` interface unchanged. Maximizing selection equals unique demand. Correctly perceived prices and wealth guarantee objective affordability. [Correspondence and reproduction](experiments/econlib-cobb-douglas/README.md)
- **Econlib matching-pennies correspondence (completed, kernel-verified).** Econlib's verified matching-pennies theorems map into TER §§5.1, 5.3 and 5.7 with TER's interfaces unchanged. Belief consistency and optimality against mixed deviations hold exactly at the uniform profile. Stochastic selection is not executed. [Correspondence and reproduction](experiments/econlib-matching-pennies/README.md)
- **Econlib Edgeworth-box correspondence (completed, kernel-verified).** Econlib's verified Cobb–Douglas exchange equilibrium maps into TER §§5.1, 5.3 and 5.7 with TER's interfaces unchanged. The TER equilibrium conditions coincide with Econlib's Walrasian equilibrium, fixing relative prices and the allocation. Price adjustment and trade execution are not modelled. [Correspondence and reproduction](experiments/econlib-edgeworth/README.md)
- **Econlib grim-trigger correspondence (completed, kernel-verified).** Econlib's verified grim-trigger equilibrium of the repeated Prisoner's Dilemma maps into TER §§5.1, 5.3 and 5.5 with TER's interfaces unchanged. Realized profiles are published once per round before the next selection, and the history-dependent TER selection reproduces the source's subgame-perfect strategy. [Correspondence and reproduction](experiments/econlib-grim-trigger/README.md)
- **Cross-model resource shortfall bound (completed, kernel-verified).** The first demonstration of one theorem reused across two TER applications. For any allocation rule, if total allocations of a good do not exceed supply `s`, the total unmet quantity `Σ max(qᵢ − yᵢ, 0)` is at least `max(Σ qᵢ − s, 0)`. When demand is at least supply, the bound is attained exactly when supply is fully used and no agent gets more than its quantity. The bound and its tightness condition are framework-independent finite-sum facts. The reuse runs through TER's architecture: the quantities are TER selections, and the cap is an objective condition on the joint result. In Flagship 1, two selected one-unit requests against one unit of stock leave a shortfall of at least 1, and the priority rule attains it. In the Edgeworth application, at the off-equilibrium quote `(1, 2)`, the selections of the maximizing decision process `Dstar` demand 9/2 units of the first good against an endowment of 3. Every allocation that is feasible in Econlib's sense therefore leaves a shortfall of at least 3/2. This is a feasibility result away from equilibrium. The allocation that attains the bound is a hypothetical witness, not an executed trade, because the exchange model specifies no trading. Reproduce from `research/experiments/econlib-edgeworth`: `lake exe cache get`, then `lake build TERResourceShortfall`, which prints the axiom audit (`propext`, `Classical.choice` and `Quot.sound` only). [Lean module](experiments/econlib-edgeworth/TERResourceShortfall.lean) · [Flagship 1](experiments/ter-flagship-1/README.md) · [Edgeworth application](experiments/econlib-edgeworth/README.md)
- **Earlier Architecture B bank-run experiments (completed, historical).** Compared TER v0.5.0 and Architecture B on coordination and funded insurance. [Coordination study](experiments/architecture-adversarial-bank-run.md) · [Structural study](experiments/architecture-adversarial-bank-run-structural.md)

The mathematical checks establish results under their stated assumptions. Architecture-wide superiority remains untested.

### Historical architectural proposals

- **Independent adversarial review (historical review).** Examined TER v0.5.0's assumptions and boundaries. [Review](proposals/ter-independent-adversarial-review.md)
- **v0.6.0 candidate (historical draft).** Proposed consolidating the axioms and making the formal interfaces explicit. [Candidate](proposals/ter-v0.6.0-candidate.md)
- **v0.6.0 reconciliation (historical analysis).** Compared the review and the candidate and identified unresolved questions. [Reconciliation](proposals/ter-v0.6.0-reconciliation.md)
- **Architecture B specification (historical draft).** Defined the independent state–decision–transition architecture used in the bank-run comparisons. [Specification](experiments/architecture-b-state-transition.md)

### Current research priorities

- **Flagship 1 – Two-period rationing with delayed receipts (completed, kernel-verified).** TER and an independent architecture both reproduce the frozen economic benchmark and pass Lean verification. Architectural superiority and empirical validity remain untested. [Comparison report](experiments/checkpoint5-review/checkpoint5-report-revised.md)
- **Flagship 2 – Bank-run identification (completed baseline).** Reuse the frozen comparison to test settlement, replay, and what the evidence identifies. [Benchmark](experiments/bank_run_identification/comparison.md)
- **Flagship 3 – Krugman Configuration K (completed reproduction).** Check TER's pricing, trade, and welfare results against the standalone analytical solution. [Configuration and assumptions](reproductions/krugman_1980_configuration.md)
- **Teaching example – Lottery tickets (available).** Shows how different decision rules can match an initial choice and respond differently to odds disclosure. [Lottery example](tests/test_28_lottery_tickets.py)

## Academic Reproductions

[`reproductions/`](reproductions/) holds reproductions of published models. Each has an independent analytical benchmark that does not import TER, a TER configuration run through `research.ter`, and tests comparing the two. Its configuration document maps the source model's assumptions to TER, and its validation document sets the validation order, anti-circularity rules, and what each result does and does not show.

Krugman (1980), Section I, is Configuration K:

- [`krugman_1980.py`](reproductions/krugman_1980.py) and [`test_krugman_1980.py`](reproductions/test_krugman_1980.py) — Krugman's closed-form solution, without TER
- [`krugman_1980_ter.py`](reproductions/krugman_1980_ter.py) and [`test_krugman_1980_ter.py`](reproductions/test_krugman_1980_ter.py) — the TER configuration and its validation
- [`krugman_1980_configuration.md`](reproductions/krugman_1980_configuration.md) and [`krugman_1980_validation.md`](reproductions/krugman_1980_validation.md) — mappings, assumptions, evidence, and limitations

Start a new reproduction from [`templates/established-model-configuration-template.md`](templates/established-model-configuration-template.md).

## The Research API

The core research objects come from `research.ter`; shared rule functions
come directly from `research.ter.rules`:

```python
from research.ter import (
    AgentSpec,
    AgentGroup,
    Scenario,
    RealityResult,
    Schedule,
    run_scenario,
)
from research.ter.rules import mapped_value, maximize_value
```

You define agents and a scenario declaratively, run it, and read named results back. You should not need to open any file under `research/ter/` to do this — see "Framework Internals" at the end of this guide if you ever do.

The one deliberate exception is [`test_07_supply_and_demand.py`](tests/test_07_supply_and_demand.py), which imports `evaluate_market`/`find_market_clearing_states` directly from `research.ter.market`. Market clearing is found by scanning a price grid, not by running a `Scenario` over time, so it doesn't fit the `run_scenario`/`AgentResult` API — see the comment in that file and [`ter/market.py`](ter/market.py).

## The TER Components, in Plain Language

The symbols below describe selection, realization, and their inputs. [Canonical definitions](../theory/academic.md#3-core-definitions) · [Variable placement](ter-methodology-notes.md#variable-placement)

- **Objective (G)** — what the agent is trying to achieve.
- **Model of reality (M)** — what the agent believes or knows, right or wrong.
- **Objective feasible state of reality (F_t)** — the objective conditions and constraints relevant when selected actions are realized. The specification may approximate them.
- **Perceived feasible set (F̂)** — the actions the agent perceives as available to attempt.
- **Valuation (V)** — how the agent evaluates an action when it uses valuation.
- **Time horizon (H)** — which future consequences it considers in valuation.
- **Decision process (D)** — how the agent selects from `F̂` using its own inputs.
- **Selected action (C)** — the action the agent actually chose.
- **Outcome (O)** — what the reality function `R` delivers. `O_{i,t}` is an individual outcome. `O_t` is the system outcome of joint realization.

A test's docstring should name only the components that matter for *that* test, in this plain-language-first style — not repeat this whole list every time. See `test_01`'s or `test_08`'s "TER instantiation" table for the pattern.

## The Building Blocks

- **`AgentSpec`** — one agent's G, M, F̂, V, H, D, declared as data: `objective`, `model_of_reality`, `perceived_feasible_set`, `valuation`, `valuation_rule`, `decision_process`, `decision_parameters`, `horizon` — plus `update_rule`, how the agent turns what it observes into changed beliefs or perceptions (Model 5.5).
- **`AgentGroup`** — a convenience for declaring several structurally identical agents at once: `AgentGroup(base=BASE_AGENT, count=3, name_prefix="seller", model_of_reality={...})` produces `seller_1`, `seller_2`, `seller_3` as ordinary `AgentSpec`s. It's sugar for a loop over `AgentSpec.variant()`, not a TER primitive — reach for it only when a test would otherwise repeat the same agent construction several times (see `test_04_asymmetric_information.py`, `test_09_bank_run.py`).
- **`Scenario`** — the agents, `initial_state`, fixed `parameters`, and optional reality, transition, observation, and scheduling rules.
- **Shared rule functions** — reusable D/V/R/transition/observation/update implementations in `research.ter.rules`, such as `maximize_value`, `satisfice`, `net_value`, and `social_value_reality`. Import and pass the function directly.
- **`run_scenario(scenario)`** — executes it and returns a `ScenarioResult`.
- **`AgentResult`** — what `result.agent(name)` gives you back: one agent's final state and outcome, addressed by name.

## How TER Maps to Python

The canonical architecture is defined in `theory/academic.md` §3 and §5; this section only names the current `research.ter` objects that implement or configure each part of it. For *why* a fact belongs in one TER variable rather than another, see [`ter-methodology-notes.md`](ter-methodology-notes.md) (Variable Placement) — this section doesn't repeat that reasoning.

### TER variable to Python mapping

| TER | Python | Notes |
| --- | --- | --- |
| `G` | `AgentSpec.objective` / `AgentState.objective` | the objective value itself |
| `M` | `AgentSpec.model_of_reality` / `AgentState.model_of_reality` | a dict of beliefs; changes only through the agent's own `update_rule`, applied to what it observes |
| `F_t` | The objective conditions relevant to `R`, represented by scenario state and parameters | The runner advances objective state through the `transition`. `D` receives the agent's own inputs. |
| `F̂` | `AgentSpec.perceived_feasible_set` / `AgentState.perceived_feasible_set` | agent-side; what the decision process selects from. Not a copy of what the scenario permits. A list, or an `Interval` / `Region` from `research.ter.feasible` for continuous or multidimensional actions; `C ∈ F̂` is checked by membership |
| `V` | `AgentSpec.valuation` (data) + `AgentSpec.valuation_rule` (a callable) | `valuation` is declarative data (e.g. a value map); `valuation_rule` is the function that reads it and returns a score. Together they implement `V`. |
| `H` | `AgentSpec.horizon` / `AgentState.horizon` | carried as data; no shared rule currently reads it |
| `D` | `AgentSpec.decision_process` (a callable) + `AgentSpec.decision_parameters` (data) | selects from `F̂` and may use `M` and `V`. When used, `V` is conditioned on `G`, `M`, and `H`. Objective `F_t` enters realization through `R`. `decision_parameters` configures `D` (e.g. `search_limit`, `search_order`). |
| `C` | return value of `select_action()` (`research/ter/decision.py`); read back as `AgentResult.selected_action` | the action actually selected |
| `O` | the `RealityResult` the `reality` rule returns — `.system` is `O_t`, `.agents[name]` is `O_{i,t}` — recorded on `ScenarioResult.trace[t].reality`; read back per agent via `AgentResult` | `O_{i,t}` (Model 5.2) or `O_t` (Model 5.3), by the scope of the specification; the framework defines no aggregation of `O_{i,t}` into `O_t` |
| `R` | `Scenario.reality` (a callable) | implements the Model 5.2 relation for `O_{i,t}` in an agent-level specification and the Model 5.3 relation for `O_t` where interactions are explicitly modeled — the rule itself, not its output |

Prevailing conditions, shocks, laws, institutions, resources, physical and market conditions, and other objective constraints are aspects of `F_t` (`theory/academic.md` §3), not separate variables. In an implementation, a `reality` rule reads the scenario-relevant conditions from `objective_state` (conditions that change over time, e.g. `liquidity`, `price`) and `Scenario.parameters` (fixed conditions, e.g. `actual_payoff_matrix`). Some specifications also use permission data, `objective_state["permitted_actions"]`, which maps an agent name to the actions the scenario permits for that agent. It is an implementation representation of a scenario-relevant constraint, indexed by agent for convenience — not `F_t` itself, not an agent-specific `F_t`, and not agent state. It is read only on the reality side, through `permitted_actions_for()` and `is_actually_feasible()` (`research/ter/outcome.py`, a per-agent membership check), never by a decision process. The Model 5.5 pathway is split in three (none a TER primitive): a `transition` carries the realized outcome into `F_t+1`, an `observation` rule decides what each agent learns, and each agent's `update_rule` turns its own observation into changed agent-side components. A shock that changes what reality permits is a scenario-specific change to the objective state or `parameters` independent of realized outcomes.

### Agent specification vs. Scenario

> If it changes how an agent chooses, it usually belongs in the agent specification. If it describes objective scenario conditions or configures how reality responds, it usually belongs in the Scenario.

In practice: `objective`, `model_of_reality`, `valuation`, `valuation_rule`, `decision_process`, `decision_parameters`, `horizon`, `perceived_feasible_set`, and `update_rule` all live on `AgentSpec`. `initial_state` (which may include permission data such as `permitted_actions`), `parameters`, `reality`, `transition`, `observation`, and `schedule` all live on `Scenario`. `F_t` is not agent specific, so it is never declared on an `AgentSpec`. "Usually," because placement still depends on the role a concept plays — e.g. a price an agent merely observes is objective state (the agent learns it through an `observation` and its `update_rule` writes it into `model_of_reality`), while a price threshold that changes how the agent decides is agent data (`valuation`), and how an agent interprets what it observes (e.g. `reference_liquidity`, `feedback_strength`) is its own belief (`model_of_reality`).

### Configuration distinction

- `AgentSpec.decision_parameters` configures `D` — e.g. `search_limit`, `search_order`, `satisficing_threshold`, `tie_break_preference` (all read by the `decision_process` callable assigned to that same `AgentSpec`).
- `Scenario.parameters` configures the model-specific `reality`/`transition`/`observation` mechanics and encodes fixed scenario conditions a `reality` rule reads — e.g. `withdrawal_amount`, `price_sensitivity`, `actual_payoff_matrix`, `external_effects`. An `update_rule` never reads `parameters`; anything it needs beyond the observation belongs in the agent's own `model_of_reality`.

## Execution: One Decision Point at a Time

`run_scenario` records every decision point in an immutable `Trace`. At each decision point `t`:

1. **Schedule** (`Schedule.simultaneous()` — the default — or `Schedule.sequential("a", "b")`) names the actors. Inactive agents do not decide and contribute no action. Sequential schedules cycle over `periods`.
2. Every actor selects `C_i,t` from a frozen copy of its own state (Model 5.1), before anything at `t` is realized.
3. **`reality`** — `R(actions, objective_state, parameters) -> RealityResult`. It reads selected actions and the relevant objective conditions from frozen inputs. `RealityResult.system` and `.agents[name]` carry the system and individual outcomes of that realization.
4. **`transition`** — `(objective_state, reality, parameters) -> objective_state`. It advances objective state from the realized result. Without one, the objective state carries forward.
5. **`observation`** — `(agents, actions, reality, objective_state, parameters) -> {name: data}`. The callback receives the post-transition state. Each agent receives only its own entry.
6. **`AgentSpec.update_rule`** — `(agent, observation) -> {component: new value}`: the agent's own rule for turning its `Observation` into a new `M`, `F̂`, `G`, `V` data, `H`, or `decision_parameters`. It sees only its own `UpdateView` and that observation — never `F` or `O` — and cannot replace the agent's decision or valuation rule. This is the only way agent state changes.

Initialize `model_of_reality` with information available before the first choice. Use an earlier stage to deliver information for a later choice. The runner supplies no random stream. For replayable scenarios, record resolved draws as part of the relevant realization conditions.

### Result API

```python
result = run_scenario(SCENARIO)

result.trace[t].actors                  # derived from ordered action keys
result.trace[t].actions[name]           # C_i,t
result.trace[t].reality.system          # O_t
result.trace[t].reality.agent(name)     # O_i,t
result.trace[t].observations[name]      # what that agent received
result.trace[t].objective_state         # objective state after the transition
result.trace[t].agents[name]            # that agent's state after its update
result.trace.objective_state_before(t)  # recorded objective state for realization
result.trace.agents_before(t)           # every agent's state when t's actors decided
result.history                          # recorded objective states, from result.initial to result.final

result.agent(name)                      # AgentResult from that agent's last decision point
result.agent(name).outcome_for(action)  # counterfactual re-run of R there, this agent's action replaced
result.counterfactual(t, {name: action})  # the full RealityResult for a joint counterfactual
```

A counterfactual re-runs R alone, with `F_t` and the other actors' recorded actions held fixed — it answers "what would reality have made of this action here", not "how would the run have unfolded". It first re-runs R on the recorded actions and refuses (`RuntimeError`) if that does not reproduce the recorded result. Everything in a `Trace` is frozen; mutating it raises `TypeError`.

See [`test_scheduled_engine_contract.py`](tests/test_scheduled_engine_contract.py) for the contracts themselves, and `test_08` (single agent), `test_25`, `test_05` and `test_13` (joint R and joint counterfactuals), `test_26` (sequential observation), `test_09`, `test_10`, `test_23` and `test_24` (multi-period transition and updates), and `test_22` (learning `F̂`) for them in use.

## Standard Test Structure

Follow the layout of [`templates/ter_test_template.py`](templates/ter_test_template.py): a short docstring, then three code sections.

```python
"""
TER Replication Test NN: <Title>
Canonical TER: theory/academic.md, <the models the test actually uses>

Purpose
-------
What happens and why, in a few plain sentences.

TER mapping
-----------
One row per component the test uses, marked fixed, varied, or observed,
with its value in this example. A test without R says that F_t and
outcomes are outside its scope.

Assumptions
-----------
Test-specific choices that are not part of TER.

Hypothesis
----------
Numbered claims that the tests check.
"""

# Agent
# Reality / Scenario
# Tests
```

- **Agent** — action names, the agent's key numbers as named constants, and the `AgentSpec`. A one-line comment on a field can say which TER component it is.
- **Reality / Scenario** — `F_t`, a local `R` only if no shared rule fits, the `Scenario`, and any variants.
- **Tests** — one `unittest.TestCase`; run the scenarios once in `setUpClass`, then one test method per hypothesis claim.

Existing tests in `tests/` use a longer docstring and separate `# Actions` and `# Economic assumptions` sections. That still works; new tests can follow the shorter template.

## Naming Constants vs. Inline Values

Every important economic assumption and its actual numeric value should be visible and easy to edit near the top of the file — that's the point of the `# Economic assumptions` section.

- Name a constant for any action token or economic fact that appears inside an `AgentSpec`/`Scenario` **and** is referenced again anywhere else (another variant, an assertion). See `PRODUCE_PRIVATE_VALUE`, `PRODUCE_EXTERNAL_EFFECT` in `test_08`.
- A value used exactly once, nowhere else, can stay inline.
- Express a *derived* fact as a computation from its raw constants at the point you need it (`PRODUCE_PRIVATE_VALUE + PRODUCE_EXTERNAL_EFFECT`), rather than pre-baking it into its own constant. That way every number a reader can see still traces back to a raw, editable assumption.
- Sign-boundary literals like `0` in `assertGreater(x, 0)` always stay inline — that `0` is a universal mathematical boundary, not a scenario fact, and naming it would obscure rather than clarify.
- Reference an agent by its own spec, never a retyped string: `result.agent(BASE_AGENT.name)`, not `result.agent("coffee_buyer")`. Don't introduce an alias constant for it either — `BASE_AGENT.name` already is one.

## Reading Results

```python
result = run_scenario(SCENARIO)
agent = result.agent(BASE_AGENT.name)

agent.selected_action          # C: what the agent actually chose
agent.outcome["social_value"]  # an O_i,t field reported by this scenario's reality rule
agent.state.model_of_reality["failure_probability"]
agent.value_of("coffee_c")     # V: the agent's own valuation of any action, selected or not
agent.outcome_for(DO_NOT_PRODUCE).outcome["social_value"]
```

`.agent(name)` looks up by name, never by position. Provenance is explicit: read realized fields from `.outcome` and final agent-side state from `.state`.

`.value_of()` reads the agent's own value function directly (the same one its decision used); it runs no reality rule. `.outcome_for()` re-runs only `R`, at the agent's last decision point, with that agent's action replaced and everything else held as recorded — a counterfactual, not another realized outcome.

## Shared Rules vs. Local Rules

Import shared rule functions directly from `research.ter.rules`. Rule fields accept callables only; symbolic strings such as `"maximize_value"` are not supported.

If no existing rule fits, define a **local** rule — one that's genuinely specific to the test's economics — in the same file, before its first use, with a short docstring saying what it computes and why it isn't shared. Pass the function directly to `AgentSpec` or `Scenario`; see `test_26_sequential_entry.py`.

The trigger to move a local rule into `research.ter.rules` is simple: a **second** test wants the same mechanism. (`social_value_reality`, `private_value`, and `internalized_value` all started this way.)

Whole scenarios follow the same rule. When a real second consumer, such as a web simulator adapter, needs a test's scenario, move it to [`scenarios/`](scenarios/) and import it back into the numbered test, which remains the source of truth for the hypotheses. Adapters in [`adapters/`](adapters/) import scenarios and contain no economic mechanisms; a scenario and its adapter share a filename where practical.

## The Website Simulator

The website's interactive scenarios run this code. The chain is:

```text
browser → POST /simulate → applications/api/ → adapters/ → scenarios/ → ter/
```

[`applications/api/`](../applications/api/) only moves JSON between HTTP and an adapter: `endpoint.py` holds the rules both servers share, `simulation.py` is the local server, and `worker.py` is the production Cloudflare Worker. `test_simulation_http.py`, `test_simulation_worker.py`, and the `*_adapter.py` tests in `tests/` cover them. Running the simulator locally and deploying it are described in [`applications/web/README.md`](../applications/web/README.md).

## Modify an Existing Test

Changing a test is encouraged. You can experiment with:

- agent information or beliefs (`model_of_reality`)
- perceived feasible actions, or permission data (`objective_state["permitted_actions"]`) where the specification uses it
- objectives, decision rules, valuation rules
- interactions between agents (`reality`) and who acts when (`schedule`)
- feedback between outcomes and future decisions (`transition`, `observation`, `update_rule`)
- scenario-specific `parameters`

Keep assumptions introduced by the test separate from TER itself — see "Keep This Distinction Clear" in [`CONTRIBUTING.md`](../CONTRIBUTING.md).

## Create a New Test

Before defining agents, consult [`ter-methodology-notes.md`](ter-methodology-notes.md) — it's the place to go when you're creating a new TER specification, deciding where a concept belongs among the TER variables (e.g. `M` vs. `F̂`, `G` vs. `V`), resolving any other modeling boundary, introducing a new model-specific mechanism (like a local `R` or `D` rule), or checking your specification against known modeling mistakes.

1. Copy the existing test closest to your economic question — `test_01` for a single-agent decision, `test_08` for per-agent economic outcomes.
2. Rename it `test_NN_your_topic.py`.
3. Update the economic question and assumptions in the docstring.
4. Define agents (`AgentSpec`) and a scenario (`Scenario`), importing shared rule functions from `research.ter.rules` where they fit.
5. Run it with `run_scenario` and read results with `.agent(name)`.
6. Add assertions for your hypothesis; run the new test, then the full suite.

A useful test answers one clear economic question:

> Can feedback amplify an initial change under these conditions?

> Can bounded search produce a different action than exhaustive search?

## Test Template and Verification Checklist

- [`templates/ter_test_template.py`](templates/ter_test_template.py) — a small, runnable example: one buyer chooses using an expected price and pays the actual price. Copy it to `tests/test_NN_your_topic.py` and replace the example with your own economics.
- [`templates/TEST_VERIFICATION.md`](templates/TEST_VERIFICATION.md) — the checklist to complete before submitting a new or changed test.

The template is outside `tests/`, so `run_tests.py` does not discover it; run it with `python3 -m unittest research.templates.ter_test_template -v`.

## Framework Internals (Advanced)

Only needed if you're authoring a new **shared** reusable rule or working on the framework itself — not for writing or modifying a test.

- [`ter/scenario.py`](ter/scenario.py) — `AgentSpec`, `AgentGroup`, `Scenario`, `ScenarioResult`, `AgentResult`
- [`ter/runner.py`](ter/runner.py) — `run_scenario`
- [`ter/rules.py`](ter/rules.py) — shared rule functions and the six rule signatures every rule follows (decision, value, reality, transition, observation, update — see the comment block near the top of the file)
- [`ter/agent.py`](ter/agent.py) — `AgentState`, the executable form of an agent
- [`ter/decision.py`](ter/decision.py) — `select_action`, the shared decision step
- [`ter/outcome.py`](ter/outcome.py) — `is_actually_feasible` and `permitted_actions_for`, the per-agent lookups against the permission data in `objective_state["permitted_actions"]`, used on the reality side (Model 5.2)
- [`ter/reality.py`](ter/reality.py), [`ter/schedule.py`](ter/schedule.py), [`ter/observation.py`](ter/observation.py), [`ter/trace.py`](ter/trace.py) — `RealityResult`, `Schedule`, `Observation`/`UpdateView`, and `Trace`, the engine's contracts
- [`ter/immutable.py`](ter/immutable.py) — `freeze`/`thaw` and the frozen containers the engine records with
- [`ter/market.py`](ter/market.py) — `evaluate_market`, `find_market_clearing_states`; the price-grid comparative-statics path `test_07_supply_and_demand.py` uses instead of `run_scenario`

Use direct function references for shared and local rules (see "Shared Rules vs. Local Rules" above). Read named agent results via `.agent(name)` rather than positional indexing.


## AI Usage

AI is a powerful tool and accelerant, not a replacement for economic and engineering judgment. AI tools were used in the development of TER for research assistance, adversarial review, software implementation, testing, editing, and documentation.

TER is an open framework developed with extensive use of modern AI systems. AI is treated as a tool, not a source of authority.

The theory, assumptions, models, tests, and claims are evaluated against economic literature, internal consistency, reproducible tests, and external criticism rather than accepted because an AI system produced them.

The use of AI should make the work easier to inspect, test, and challenge, not exempt it from those standards.


## Next

Pick `test_01` or `test_08`, change one assumption, and run it. That is the fastest way to start working with TER. When you're ready to submit, see [`CONTRIBUTING.md`](../CONTRIBUTING.md) for the submission checklist.
