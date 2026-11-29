# Independent Architecture Proposal: Event-Scheduled Priority Rationing with Private Receipts

Status: design only (no implementation). Revision 4 (frozen). The revision
logs are §7, §7.3, and §7.4.
Scope: a minimal, general mathematical architecture that can represent the
benchmark "Two-Period Rationing with Delayed Receipts" and state its required
properties so they can be checked in Lean 4.

---

## 0. Design summary

The architecture has **five primitives** and everything else is derived:

| # | Primitive | Role |
|---|-----------|------|
| P1 | A finite set of requesters `I` with a priority list `π` | who can request, in what order they are served |
| P2 | A hidden state space `Ω ⊆ ℕ` (possible opening stocks) and a realized `ω ∈ Ω` | what the allocator sees and requesters do not |
| P3 | A finite horizon `T = {1,…,n}` | periods |
| P4 | A **schedule**: a finite list of events | timing of locks, settlements, receipt deliveries, collection |
| P5 | **Request policies** `σ_{i,t} : H_i → {0,…,κ}` | how each requester's request depends on its private history |

Derived objects: per-period stocks, request profiles, grant profiles,
receipts, private histories, indistinguishability (knowledge) relations,
collection totals, and the run record.

The central design choice: **time is a list of events, and information is
what a requester has observed of that list so far.** Changing *when* a
receipt is delivered means moving one event in the list. The allocation rule,
the stock transition, and the request policies stay the same. This keeps
"timing" separate from "allocation" and from "behavior".

There are two kinds of record, and they are kept apart:

- the **private history** `hist i`: what requester `i` actually observes;
- the **audit log**: the global record, with global delivery ordinals and
  stages. No requester reads it.

---

## 1. Fundamental mathematical objects and relationships

### 1.1 Requesters and priority

- `I`: a finite type with decidable equality.
- `π : List I`: the priority list, with `π.Nodup` and `∀ i, i ∈ π`.
- The allocator is **not** an element of `I`. It is the deterministic
  allocation map in §3.2 and has no preferences or choices of its own.

### 1.2 Stock, hidden state, periods

- Units are identical and indivisible, so a stock is a natural number `s ∈ ℕ`.
- `Ω ⊆ ℕ` is the commonly known set of possible opening stocks.
- `ω ∈ Ω` is the realized opening stock of period 1. Only the allocator
  sees it.
- `T = {1,…,n}` is the set of periods.

### 1.3 Profiles

- `κ ∈ ℕ` is the per-period request cap. Requests take values in
  `Req_κ := {0,…,κ}`.
- A **request profile** is `r : I → Req_κ`, read as `I → ℕ` through the
  inclusion.
- A **grant profile** is `g : I → ℕ`.
- Notation: `Σr := Σ_{i∈π} r(i)`, and `g ≤ r` means `∀ i, g(i) ≤ r(i)`.

### 1.4 Observations and audit receipts

**Private observations.** Each element of `hist i` is one of:

```
Obs ::= ownReq t q     -- i's own locked request q in period t
      | rcpt t q       -- i's receipt for source period t, reporting quantity q
```

The order of `rcpt` entries inside `hist i` is `i`'s **private delivery
order**. A private observation contains no global index, so nothing in
`hist i` depends on when *other* requesters receive their receipts.

**Audit receipts.** The global log holds records of the form

```
AuditReceipt = (recipient : I, source : T, qty : ℕ, ord : ℕ, stage : ℕ)
```

- `ord` is the 1-based rank of the delivery among all `deliver` events in
  the schedule.
- `stage` is the 1-based position of the delivery in the schedule.

Both are kept for auditing only.

### 1.5 Events and schedules

```
Event ::= lock t            -- all period-t requests are formed and locked
        | settle t          -- allocator grants in priority order, reserves, records closing stock
        | deliver i t       -- the receipt for (i, t) is delivered to i
        | collect           -- reserved units are handed over
```

A schedule is `S : List Event`. The well-formedness predicate is
`WF S := WF_F S ∧ WF_C S`. Its first part is fundamental (§2.1). Its second
part records conventions (§2.3).

`WF_F` (fundamental):

- (F-a) Every period mentioned by an event lies in `T`.
- (F-b) For each `t ∈ T`, `lock t` and `settle t` each occur exactly once.
- (F-c) `lock t` comes before `settle t`.
- (F-d) For `t < n`, `settle t` comes before `lock (t+1)`.
- (F-e) Receipt causality: `deliver i t` comes after `settle t` whenever it
  occurs.
- (F-f) Every `deliver i t` occurs at most once.

`WF_C` (conventions):

- (C-a) Every `(i,t) ∈ I × T` has a `deliver i t` (convention U1).
- (C-b) `collect` occurs exactly once and is last (convention U5).

`WF` is a decidable predicate on finite lists.

Stage and ordinal:

- The **stage** of an event is its 1-based index in `S`.
- A receipt's **audit ordinal** is its rank among the `deliver` events of `S`.

**Benchmark schedules.** Their tie-ordering conventions are in §2.3.

```
S_LATE  = [lock 1, settle 1, deliver B 1, lock 2, settle 2,
           deliver A 1, deliver A 2, deliver B 2, collect]

S_EARLY = [lock 1, settle 1, deliver B 1, deliver A 1, lock 2,
           settle 2, deliver A 2, deliver B 2, collect]
```

Mapping to the benchmark's numbered timing:

- Steps 1–3 are `lock 1`, `settle 1`.
- Step 4 is `deliver B 1`.
- Step 5 (EARLY) is `deliver A 1`, placed before `lock 2`.
- Steps 6–8 are `lock 2`, `settle 2`.
- Step 9 (LATE) is `deliver A 1`, placed after `settle 2`.
- Step 10 is `deliver A 2`, `deliver B 2`.
- Step 11 is `collect`.

The two schedules differ **only** in where `deliver A 1` sits.

### 1.6 Configurations (machine state)

```
Config = { stock    : ℕ                 -- current unreserved inventory
         , req      : T → I → ℕ         -- locked requests (0 where not yet locked)
         , grant    : T → I → ℕ         -- grants (0 where not yet settled)
         , openS    : T → ℕ             -- opening stock per settled period
         , closeS   : T → ℕ             -- closing stock per settled period
         , hist     : I → List Obs      -- private histories
         , audit    : List AuditReceipt -- global audit log, in delivery order
         , stage    : ℕ                 -- number of events processed so far
         , collected: I → ℕ }
```

### 1.7 Relationships (derived)

- `open_t = stock` just before `settle t`. `close_t = stock` just after.
- `collected(i) = Σ_t grant_t(i)`. Duplicate reservations across periods
  simply add up.
- **Pre-lock history.** `h_i^{ω,S}(t)` is `hist i` in the configuration
  obtained by running `S` from `init ω` over the prefix strictly before
  `lock t`.
- **Indistinguishability.** `(ω,S) ~_{i,t} (ω',S')` iff
  `h_i^{ω,S}(t) = h_i^{ω',S'}(t)`.
- **Knowledge set.** `K_i^{ω,S}(t) = {ω' ∈ Ω : (ω,S) ~_{i,t} (ω',S)}`.

This epistemic layer is derived for analysis. The benchmark's fixed policies
do not use it, and it is not a primitive.

- **Private projection.** For a list of events `P`, `proj_i(P)` is the
  sublist of events that `i` observes: every `lock t`, and every
  `deliver i t` for this `i`.

---

## 2. Restrictions, assumptions, and conventions

### 2.1 Fundamental architectural restrictions

These hold for every instance of the architecture.

- **A1 Request-boundedness.** Any allocation map `α` satisfies
  `α(s,r) ≤ r`.
- **A2 Stock-feasibility.** `Σ α(s,r) ≤ s`.
- **A5 Conservation.** Stock changes only at `settle t`, by exactly the
  period-t grants:
  - `open_t = Σ_i grant_t(i) + close_t` for every `t ∈ T`;
  - `open_{t+1} = close_t` for `t < n`;
  - if `n ≥ 1`, then `open_1 = ω`. If `n = 0`, there is no period and no
    opening-stock clause; the stock stays `ω` and nothing is granted.

  The event language has no replenishment event. This is a scope
  restriction of the architecture (see L3).
- **A6 Immediate reservation.** Grants are deducted from `stock` within the
  `settle t` event that creates them. No later event can use reserved units.
- **A7 Privacy / no side channels.** `hist i` changes only in two ways:
  - `lock t` appends `ownReq t (req_t i)`;
  - `deliver i t` appends `rcpt t (grant_t i)`.

  `settle`, `collect`, and deliveries to other requesters never change
  `hist i`. Global ordinals and stages are written only to the audit log.
- **A8 Measurability of behavior.** At `lock t`,
  `req_t(i) = σ_{i,t}(hist i)`. The history is evaluated immediately before
  the `lock t` event. `σ_{i,t}` has codomain `Req_κ`, so no clamping is
  needed or applied. All requesters lock at the same event, so no one sees
  another's period-t request.
- **A9 Receipt truthfulness.** A receipt for `(i,t)` carries
  `qty = grant_t(i)`, both in `hist i` and in the audit log.
- **A10 Receipt causality and schedule order.** `WF_F` (F-a)–(F-f).

### 2.2 Benchmark-specific economic assumptions

These instantiate the architecture for this benchmark. They are not
required of other instances.

- **E1 Population and priority.** `I = {A, B}` and `π = [A, B]`.
- **E2 Stock.** `Ω = {0, 3}`, and there is no replenishment (consistent with
  the A5 scope).
- **E3 Horizon and cap.** `n = 2` and `κ = 1`.
- **E4 Allocation rule.** `α = serial π` (§3.2). It is characterized by A1
  plus two further restrictions:
  - **A3 Non-wastefulness.** `Σg = min(s, Σr)`.
  - **A4 Strict priority.** For `π = [… i … j …]`, if `g(j) > 0` then
    `g(i) = r(i)`.

  T5 shows that A1, A3, and A4 determine `serial π` uniquely. A3 and A4 are
  economic assumptions of this benchmark, not fundamental restrictions.
- **E5 Request policies (fixed, no optimization).**
  - **B1** `σ_{i,1}(h) = 1` for `i ∈ {A,B}`.
  - **B2** `σ_{B,2}(h) = 1`.
  - **B3** `σ_{A,2}(h) = 0` if `∃ q > 0, rcpt 1 q ∈ h`, and `= 1`
    otherwise.

  B3 conditions on a **positive** quantity, so a zero-grant receipt leaves
  the request at 1.
- **E6 Common knowledge.** `Ω`, `π`, and the schedule are commonly known.
  This is part of the model's description and needs no object of its own,
  because E5's policies compute no beliefs.

### 2.3 Event-scheduling conventions

These fix the representation where the brief leaves it open. Changing them
does not change any request or grant in §4.

- **U1 Receipt for every (i,t).** Every requester receives exactly one
  receipt per period, including zero-quantity receipts, even when the
  request was 0. Encoded as (C-a).
- **U2 Tie ordering.** Same-stage events follow the brief's listed order.
  The step-10 period-2 deliveries are taken in priority order, A then B.
  Swapping the two deliveries changes both the audit ordinals (3 ↔ 4) and
  the audit stages (7 ↔ 8) of the period-2 receipts.

  Private histories *can* differ between the two deliveries. At the stage
  right after the first one, only that recipient has its period-2 receipt.
  They agree again once both deliveries are done:
  - each delivery appends only to its own recipient's history;
  - the grants reported are fixed at `settle 2`.

  No decision happens between or after these deliveries, since no `lock`
  follows them. So no request, grant, or stock depends on the order, and
  neither do the final private histories.
- **U3 Atomic settlement.** The brief's steps 2, 3, and 8 (grant, deduct,
  record closing stock) are one `settle t` event. No requester event can be
  scheduled between them, so splitting them would add no observation.
- **U4 Single lock event per period.** All period-t locks are one event,
  which realizes the simultaneity part of A8.
- **U5 Collection is last and is a pure readout.** Encoded as (C-b).
- **U6 Indexing.** Stages and audit ordinals are 1-based.

---

## 3. Decision, allocation, information, and transition rules

### 3.1 Decision rule

At `lock t`, for every `i ∈ I` at once:

1. `req_t(i) := σ_{i,t}(hist i)`, using `hist i` as it is immediately
   before `lock t`. The value lies in `Req_κ` by typing.
2. Append `ownReq t req_t(i)` to `hist i`.

### 3.2 Allocation rule (serial priority rationing over remaining stock)

Let `π = [i_1, …, i_m]`, let `s` be the stock at `settle t`, and let
`r = req_t`. Service is sequential over **remaining** stock:

```
s_1     := s
g(i_k)  := min(r(i_k), s_k)
s_{k+1} := s_k − g(i_k)          (exact subtraction, since g(i_k) ≤ s_k)
closing stock := s_{m+1}
```

Each requester is served from what is left after all higher-priority
requesters have been served. The same rule as a recursion on the list:

```
serial : List I → ℕ → (I → ℕ) → (I → ℕ)
serial []        s r = 0
serial (i :: π') s r =
  let q := min (r i) s
  Function.update (serial π' (s - q) r) i q
```

`rem π s r := s − Σ_{i∈π} serial π s r i`, which equals `s_{m+1}`.
`π.Nodup` guarantees that the value for `i` is not affected by later list
entries.

### 3.3 Information rule

`hist i` grows only by A7. The information available to `i` for its period-t
choice is exactly `h_i^{ω,S}(t)`. By construction, `hist i` after any prefix
`P` depends only on `proj_i(P)` and on `i`'s own requests and grants (T13).

### 3.4 Transition rule

```
step : Config → Event → Config        (every case also increments stage)

step c (lock t)      = c with req t i := σ i t (c.hist i),
                              hist i  := c.hist i ++ [ownReq t (σ i t (c.hist i))]   ∀ i

step c (settle t)    = let g := serial π c.stock (c.req t)
                       c with grant t := g,
                              openS t := c.stock,
                              stock   := c.stock - Σ g,
                              closeS t:= c.stock - Σ g

step c (deliver i t) = let q := c.grant t i
                       c with hist i  := c.hist i ++ [rcpt t q],
                              audit   := c.audit ++ [(i, t, q, c.audit.length + 1, c.stage + 1)]

step c collect       = c with collected i := Σ_t c.grant t i   ∀ i
```

`run ω S := S.foldl step (init ω)`. The initial configuration `init ω` has
`stock = ω`, `stage = 0`, empty histories and audit log, and zero profiles.

### 3.5 Run record

```
Record = ( (req_t)_{t∈T}, (openS_t, closeS_t)_{t∈T}, (grant_t)_{t∈T},
           audit : List (recipient, source, qty, ord, stage), collected )
```

The audit log carries the **stage** as well as the ordinal. As T21 shows,
neither ordinal-only projection identifies the delivery timing.

---

## 4. Expected records for every specified case

(These are unchanged from revision 1 except for the private-history notation.)

Notation: profiles are written `(A, B)`. Audit receipts are written
`(recipient, source, qty, ord, stage)`, with stages as indices in §1.5.

### Case 1: `ω = 3`, schedule `S_LATE`

| Period | Open | Requests | Grants | Close |
|---|---|---|---|---|
| 1 | 3 | (1,1) | (1,1) | 1 |
| 2 | 1 | (1,1) | (1,0) | 0 |

Audit log:
1. `(B, 1, 1, 1, 3)`
2. `(A, 1, 1, 2, 6)`: after `lock 2` (stage 4), so it was not observed for
   A's period-2 choice
3. `(A, 2, 1, 3, 7)`
4. `(B, 2, 0, 4, 8)`

Collection: A = 2 (duplicate reservation), B = 1. Total 3 = ω − close₂.

Why A requests in period 2: `h_A(2) = [ownReq 1 1]`. It has no receipt, so
B3 gives 1.

### Case 2: `ω = 3`, schedule `S_EARLY`

| Period | Open | Requests | Grants | Close |
|---|---|---|---|---|
| 1 | 3 | (1,1) | (1,1) | 1 |
| 2 | 1 | (0,1) | (0,1) | 0 |

Audit log:
1. `(B, 1, 1, 1, 3)`
2. `(A, 1, 1, 2, 4)`: before `lock 2` (stage 5), so it was observed
3. `(A, 2, 0, 3, 7)`
4. `(B, 2, 1, 4, 8)`

Collection: A = 1, B = 2. Total 3.

Why A abstains: `h_A(2) = [ownReq 1 1, rcpt 1 1]`, which contains a
positive receipt, so B3 gives 0.

### Case 3a: `ω = 0`, schedule `S_LATE`

| Period | Open | Requests | Grants | Close |
|---|---|---|---|---|
| 1 | 0 | (1,1) | (0,0) | 0 |
| 2 | 0 | (1,1) | (0,0) | 0 |

Audit log: `(B,1,0,1,3)`, `(A,1,0,2,6)`, `(A,2,0,3,7)`, `(B,2,0,4,8)`.
Collection: A = 0, B = 0.

### Case 3b: `ω = 0`, schedule `S_EARLY`

| Period | Open | Requests | Grants | Close |
|---|---|---|---|---|
| 1 | 0 | (1,1) | (0,0) | 0 |
| 2 | 0 | (1,1) | (0,0) | 0 |

Audit log: `(B,1,0,1,3)`, `(A,1,0,2,4)`, `(A,2,0,3,7)`, `(B,2,0,4,8)`.
Collection: A = 0, B = 0.

Here `h_A(2) = [ownReq 1 1, rcpt 1 0]`. A observed a zero-grant receipt and
still requested, as B3 requires.

### Derived checks used by the property list

- **Stock-1 alternatives.** `serial π 1 (1,0) = (1,0)`,
  `serial π 1 (0,1) = (0,1)`, `serial π 1 (1,1) = (1,0)`.
- **Counterfactual replay.** Take Case 1's configuration just before
  `settle 2`: stock 1, requests (1,1). Replace only `req_2(A)` with 0. Then
  `serial π 1 (0,1) = (0,1)`: B receives the unit.
- **Observation.** The replay coincides with Case 2's period-2 outcome.

---

## 5. Properties to verify formally in Lean 4

Suggested encoding:

- `I` is an inductive type `| A | B` (or `Fin n` for generality), with
  `DecidableEq` and `Fintype`.
- `Req_κ` is `Fin (κ+1)`.
- Profiles are `I → ℕ`. Sums are taken over `π` via `List.sum ∘ List.map`.
- `Event` is an inductive type and `S` is a `List Event`. `WF` is a `Bool`
  check with a `Prop` reflection.
- `step` and `run` are total, computable functions. Concrete cases close by
  `decide` or `rfl`. General theorems go by induction on `π` and on `S`.

### 5.1 General allocation theorems

Standing hypotheses: `π.Nodup` and `∀ i, i ∈ π`, for any `s` and `r`.

- **T1 `serial_le_req`.** `∀ i, serial π s r i ≤ r i`. This holds even
  without `Nodup`.
- **T2 `serial_sum_eq_min`.** `Σ_{i∈π} serial π s r i = min s (Σ_{i∈π} r i)`.
  Needs `Nodup`.
- **T3 `serial_conservation`.** `s = Σ_{i∈π} serial π s r i + rem π s r`,
  hence `Σ ≤ s`.
- **T4 `serial_priority`.** If `i` precedes `j` in `π` and
  `serial π s r j > 0`, then `serial π s r i = r i`.
- **T5 `serial_unique`.** Let `π` be `Nodup`. Suppose `g : I → ℕ`
  satisfies, on `π`:
  - A1: `g j ≤ r j` for `j ∈ π`;
  - A3: `Σ_{j∈π} g j = min s (Σ_{j∈π} r j)`;
  - A4 for the order `π`.

  Then `g j = serial π s r j` for every `j ∈ π`. Under the standing
  covering hypothesis this gives `g = serial π s r`.

  *Proof, by induction on `π`, generalizing `s`.*
  - **Case `π = []`.** The claim is vacuous.
  - **Case `π = i :: π'`.** Let `R' := Σ_{j∈π'} r j` and
    `q := min (r i) s`.
    - **Step 1 (first grant is forced).**
      - Upper bound: A1 gives `g i ≤ r i`. Also
        `g i ≤ Σ_{j∈π} g j = min s (r i + R') ≤ s`. So `g i ≤ q`.
      - Lower bound: suppose `g i < q`. Then `g i < r i`. By A4, every
        `j ∈ π'` (all of which follow `i`) has `g j = 0`. So
        `Σ_{j∈π} g j = g i < q ≤ min s (r i + R')`, which contradicts A3.
      - Hence `g i = q = serial π s r i`. The last equality holds because
        the outer `Function.update` sets `i`.
    - **Step 2 (residual problem).** Here `Nodup` gives `i ∉ π'`.
      - For `j ∈ π'`, `j ≠ i`, so
        `serial π s r j = serial π' (s − q) r j`.
      - `g` satisfies A1 on `π'` trivially.
      - `g` satisfies A4 on `π'`, because precedence in `π'` implies
        precedence in `π`.
      - For A3 on `(π', s − q)`, note that
        `Σ_{j∈π'} g j = min s (r i + R') − q`. Then:
        - if `r i ≤ s`, then `q = r i`, and
          `min s (r i + R') − r i = min (s − r i) R'`;
        - if `r i > s`, then `q = s`, and the left side is `s − s = 0`,
          which equals `min 0 R'`.

        Either way, `Σ_{j∈π'} g j = min (s − q) R'`.
    - The induction hypothesis at stock `s − q` gives
      `g j = serial π' (s − q) r j = serial π s r j` for all `j ∈ π'`. ∎

  A2 is not needed as a separate hypothesis, because A3 implies it.
- **T6 `serial_monotone_stock`.** `s ≤ s'` implies
  `serial π s r ≤ serial π s' r` pointwise. The key step is that
  `s − min(r,s) = max(0, s−r)` is monotone in `s`.
- **T7 `stock_one_exclusive`.** If `κ = 1` and `s = 1`:
  - each singleton request is filled alone:
    `serial π 1 (𝟙_i) = 𝟙_i` for every `i ∈ π`;
  - for `A ≠ B` in `π`, no `g` satisfying A2 has `g A = 1 ∧ g B = 1`.

### 5.2 Dynamic / run theorems (any `ω`, any `S` with `WF S`)

- **T8 `run_conservation`.** In `run ω S`:
  - `openS t = Σ_i grant t i + closeS t` for every `t ∈ T`;
  - `openS (t+1) = closeS t` for every `t ∈ T` with `t < n`;
  - if `n ≥ 1`, then `openS 1 = ω`. If `n = 0`, period 1 does not exist
    and this clause is not asserted.
- **T9 `run_grant_le_req`, `run_total_eq_min`.** For every `t ∈ T`,
  `grant t ≤ req t` and `Σ grant t = min (openS t) (Σ req t)`.
- **T10 `collection_backed`.** If `n ≥ 1`, then
  `Σ_i collected i = ω − closeS n ≤ ω`. The proof telescopes T8, using
  `openS 1 = ω` and the guarded carryover for `t < n`. If `n = 0`, the
  only claim is `Σ_i collected i = 0`, which holds because no `settle`
  event exists.
- **T11 `audit_complete_truthful`.** The audit log has exactly one entry per
  `(i,t) ∈ I × T`, with `qty = grant t i`. Its ordinals are `1,…,|I|·n` in
  schedule order, and each stage is that delivery's index in `S`.
- **T12 `receipt_causal`.** If `rcpt t q ∈ hist i` after a prefix `P`, then
  `settle t ∈ P` and `q = grant t i`.
- **T13 `privacy_noninterference`.** Defined over actual observations. Take
  two runs `(ω,S)` and `(ω',S')`, both `WF`, with prefixes `P` of `S` and
  `P'` of `S'`. Suppose:
  1. `proj_i(P) = proj_i(P')`, and
  2. `grant^{ω,S}_t i = grant^{ω',S'}_t i` for every `deliver i t` in
     `proj_i(P)`.

  Then `hist i` after `P` equals `hist i` after `P'`.

  Corollary: requester `i`'s history is invariant to the global positions
  of other requesters' deliveries, and to all other agents' requests and
  grants, *provided `i`'s own grants are unchanged*.

  The proviso cannot be dropped. Allocation couples requesters through the
  shared stock, so others' behavior can legitimately change `i`'s own grant,
  and through it the quantity on `i`'s receipt. See C8.
- **T14 `requests_measurable`.** For any `(ω,S)`, `(ω',S')` with `WF`, and
  any `t ∈ T`: if `h_i^{ω,S}(t) = h_i^{ω',S'}(t)` for every `i`, then
  `req_t^{ω,S} = req_t^{ω',S'}`. The histories are compared immediately
  before `lock t`.
- **T15 `hidden_stock_changes_grants`.** This is a benchmark-specific
  theorem, not a general one. Its hypotheses are:
  - E1: `I = {A,B}` and `π = [A,B]`;
  - E2: `Ω = {0,3}`, which supplies two distinct opening stocks
    `0 ≠ 3`, both in `Ω`;
  - E3: `n ≥ 1` (here `n = 2`) and `κ = 1`;
  - E4: `α = serial π`;
  - E5/B1: `σ_{i,1}` returns 1 on the empty history;
  - `S ∈ {S_LATE, S_EARLY}`, both `WF`.

  Under these hypotheses there exist `ω ≠ ω'` in `Ω` and `t ∈ T` such that
  `h_i^{ω,S}(t) = h_i^{ω',S}(t)` for every `i` (so, by T14,
  `req_t^{ω,S} = req_t^{ω',S}`), yet `grant_t^{ω,S} ≠ grant_t^{ω',S}`.
  - Witness: `t = 1`, `ω = 3`, `ω' = 0`, on either schedule. Both pre-lock
    histories are `[]`, B1 gives requests `(1,1)`, and `serial` gives
    `(1,1)` versus `(0,0)`.
  - Without E2's two distinct stocks, the existential can fail. If `Ω` is a
    singleton, no `ω ≠ ω'` exists.
  - The `t = 1` case is the only witness of T15. At `t = 2`, B's pre-lock
    histories differ across states, so `t = 2` is not an equal-history
    witness.
  - **Separate remark (not a T15 witness): equal requests, different
    grants.** Additionally assume B2 and B3. At `t = 2` under `S_LATE`,
    with `ω = 3` versus `ω' = 0`:
    - `h_A(2) = [ownReq 1 1]` in both states, so B3 gives A's request 1;
    - B2 gives B's request 1 regardless of B's history;
    - period-2 requests are therefore `(1,1)` in both states;
    - grants differ: `(1,0)` versus `(0,0)`.

### 5.3 Benchmark-specific theorems (closed by computation)

- **T16 `case1_record`, `case2_record`, `case3a_record`, `case3b_record`.**
  `record (run ω S) =` the corresponding table and audit log in §4.
- **T17 `timing_changes_requests_and_grants`.** With `ω = 3`, `S_LATE` and
  `S_EARLY` give different period-2 requests (`(1,1) ≠ (0,1)`) and different
  period-2 grants (`(1,0) ≠ (0,1)`).
- **T18 `schedules_differ_by_one_move`.** Deleting `deliver A 1` from stage
  6 of `S_LATE` and reinserting it at stage 4 yields `S_EARLY`. Both
  schedules satisfy `WF`.
- **T19 `zero_receipt_no_suppression`.** With `ω = 0` and `S_EARLY`,
  `h_A(2) = [ownReq 1 1, rcpt 1 0]` and `req_2 A = 1`.
- **T20 `late_counterfactual_replay`.** Let `c` be the configuration of
  `run 3 S_LATE` after its first four events, i.e. just before `settle 2`.
  Then `c.stock = 1` and `c.req 2 = (1,1)`. With
  `c' := c with req 2 A := 0`, `(step c' (settle 2)).grant 2 = (0,1)`.
- **T21 `ordinal_projection_insufficient`.** Corrected in revision 2.
  Let `πQ` project an audit entry to `(recipient, source, qty, ord)`, and
  `πO` project it to `(recipient, source, ord)`.
  - (a) **Stock zero: timing differs while every ordinal-level record
    agrees.** For `ω = 0`:
    - `map πQ (audit (run 0 S_LATE)) = map πQ (audit (run 0 S_EARLY))
      = [(B,1,0,1), (A,1,0,2), (A,2,0,3), (B,2,0,4)]`;
    - requests and grants also coincide;
    - the stage of `(A,1)` differs: 6 versus 4;
    - `h_A(2)` differs: `[ownReq 1 1]` versus `[ownReq 1 1, rcpt 1 0]`.

    So a record of quantities and ordinals cannot detect that the schedules
    differ. Only stage, or position relative to `lock 2`, records it.
  - (b) **Stock three: ordinals agree while outcomes differ.** For `ω = 3`:
    - `map πO` agrees across the two schedules:
      `[(B,1,1), (A,1,2), (A,2,3), (B,2,4)]`;
    - `map πQ` differs, because the period-2 quantities are `(A,2,1)`,
      `(B,2,0)` versus `(A,2,0)`, `(B,2,1)`;
    - the period-2 requests also differ.

    So delivery order without stage does not determine behavior.

---

## 6. Assumptions, limitations, and counterexamples

### 6.1 Assumptions

Assumptions are classified in §2:

- fundamental restrictions: A1, A2, A5–A10;
- benchmark economic assumptions: E1–E6, including A3, A4, and B1–B3;
- scheduling conventions: U1–U6.

### 6.2 Limitations

- **L1 No preferences, welfare, or optimization.** Behavior is exogenous
  (E5). The architecture can host rules that take `K_i` as input, but that
  would bring in priors and utilities, which are deliberately absent.
- **L2 Priority is fixed and strict.** Other allocation maps can replace
  `serial`. A1 and A2 are still required, while T2, T4, T5, and the
  tie-breaking in T7 are specific to `serial`.
- **L3 Scope.** Deterministic, single allocator, single good, no
  replenishment event, no stochastic or lost receipts.
- **L4 Duplicate reservations are allowed, not evaluated.** In Case 1, A
  holds 2 units and B only 1, purely because of information timing.
- **L5 No inference by requesters.** In `S_EARLY`, A's period-1 receipt
  reveals `ω`. B's period-1 receipt reveals `ω` to B in both schedules. The
  knowledge sets capture this, but E5 ignores it.

### 6.3 Counterexamples and fragility points

- **C1 Delivery order alone is insufficient.** See T21. Receipts must be
  interleaved with decision events, whether in the audit log (stage) or in
  the private history (position relative to `ownReq 2`).
- **C2 Conditioning on "any receipt" breaks Case 3b.** If B3 suppressed A's
  request on any period-1 receipt, `ω = 0`, `S_EARLY` would give period-2
  requests `(0,1)` instead of the expected `(1,1)`.
- **C3 The period-2 invariance depends on B's policy values.** Suppose a
  variant policy `σ_{B,2}` satisfies
  `σ_{B,2}([ownReq 1 1, rcpt 1 1]) ≠ σ_{B,2}([ownReq 1 1, rcpt 1 0])`.
  Then period-2 requests under `S_LATE` differ across `ω ∈ {0,3}`, and the
  T15 equal-requests remark fails. The policy merely reading the receipt is
  not enough: a policy that reads the receipt but returns equal values on
  these two histories preserves the remark. T15's `t = 1` witness does not
  depend on `σ_{B,2}`.
- **C4 Acausal schedules.** `deliver A 1` before `settle 1` would report the
  default `grant 1 A = 0` even when `ω = 3`. (F-e) excludes this.
- **C5 Simultaneity matters.** Sequential locks with cross-observation would
  violate A7. Splitting `lock t` per requester is admissible only if the
  locks stay mutually unobserved.
- **C6 Non-wastefulness is essential to the total-grant property.** Take the
  rule "grant `r` if `Σr ≤ s`, else grant nothing". It satisfies A1, A2, and
  A4, and fills each request alone at stock 1. But it gives `(0,0)` for
  `(1,1)`, which violates A3.
- **C7 Global ordinals in private observations would break privacy.** This
  counterexample motivated the revision-2 change. Suppose `rcpt` carried the
  global ordinal, as in revision 1. Take `I = {A, B}` and
  `S = [lock 1, settle 1, deliver A 1, deliver B 1, collect]` versus
  `S' = [lock 1, settle 1, deliver B 1, deliver A 1, collect]`. B's own
  events, requests, and grants are identical in both, but B's observation
  would carry ordinal 2 versus 1. Revision 1's global-ordinal observations
  therefore made B's information depend on A's delivery timing.
- **C8 Unconditional non-interference is false.** Compare Case 1 and Case 2.
  `proj_B` is identical, `[lock 1, deliver B 1, lock 2, deliver B 2]`, yet
  B's period-2 receipt quantity is 0 versus 1. A's information changed A's
  request, which changed B's grant through the shared stock. That is
  economic interaction, not an information leak, which is why T13 assumes
  that B's own grants are unchanged.

---

## 7. Revision log (revision 1 → revision 2)

The economic model and the four expected results (§4 tables) are unchanged.

Changed statements:

1. **T21** was replaced. Revision 1 claimed that the `ω = 3` runs share the
   same `(recipient, source, qty, ord)` list. That is false, because the
   period-2 quantities differ. It now has part (a), the stock-zero example
   with the `πQ` projection, and part (b), the stock-three example with the
   corrected `πO` projection. C1 was updated to refer to it.
2. **Observations and privacy.**
   - `Obs.rcpt` lost its global-ordinal field (`rcpt t q k` → `rcpt t q`).
   - Global ordinals and stages moved to a separate audit log
     (`AuditReceipt`, `Config.audit`, `Config.stage`).
   - A7 now says that ordinals and stages go only to the audit log.
   - T13 is now stated over `proj_i` and own grants. Its revision-1
     corollary, "changing `j`'s grants or deliveries never changes
     `hist i`", was false and is removed (C7, C8).
   - T11 and T12 were rephrased accordingly.
3. **T14 and T15.** Both now compare `h_i(t)`, the history immediately
   before `lock t` (§1.7). Revision 1 said "at the stage of `lock t`", which
   was ambiguous. The case-text histories in §4 now use the new notation.
4. **Policy domain.**
   - `σ_{i,t} : H_i → Req_κ = {0,…,κ}`, where revision 1 had `→ ℕ`.
   - The `min κ` clamp was removed from §3.1 and `step (lock t)`, which
     makes them consistent with A8.
5. **Allocation (§3.2).** It now states the remaining-stock service
   explicitly (`s_k`, `g(i_k) = min(r(i_k), s_k)`). A6 was reworded to
   describe reservation only, with sequencing moved into §3.2.
6. **T8.** The carryover `openS (t+1) = closeS t` is now restricted to
   `t < n`. T9 now states the min-equation with `openS t`.
7. **Classification (§2).** Axioms are regrouped into three classes:
   - fundamental: A1, A2, A5–A10;
   - benchmark-specific: E1–E6, with A3, A4, and B1–B3 moved under E4 and
     E5;
   - scheduling conventions: U1–U6, where U1–U5 moved here from former §6.1
     and U6 is new.

   `WF` is split into `WF_F` and `WF_C`. A5 drops "without replenishment"
   from its name; that is now a scope restriction plus E2.
8. **WF (F-a) added.** Events may mention only periods in `T`. Without it,
   T11's "exactly one entry per `(i,t)`" could fail for a schedule
   containing `deliver i 7`.
9. **Minor.**
   - `Config.period` was removed (unused).
   - T1 notes that it does not need `Nodup`.
   - T2 notes that it does.
   - T7's second clause cites only A2, which suffices.
   - T18 states the move explicitly by stage.

No new economic mechanism was introduced.

### 7.1 Counterexample check performed on revision 2

Every theorem was re-checked by hand against the definitions above:

- **T1–T4 and T6.** Each was re-derived by one-step induction on `π`.
- **T2** fails without `Nodup`. Counterexample: `π = [A, A]`, `s = 1`,
  `r A = 1`. The outer update sets `g A = 1`, so the list sum
  `g A + g A = 2`, but `min 1 (1+1) = 1`. `Nodup` is therefore kept as a
  hypothesis.
- **T7** needs `A ≠ B`.
- **T8** fails without the `t < n` restriction: at `t = n`, `openS (n+1)`
  is meaningless or the default 0.
- **T13** fails without the own-grant proviso (C8) and fails with global
  ordinals in observations (C7).
- **T16–T21** were recomputed step by step for all four runs.

No other counterexample was found.

### 7.2 Remaining unproved claims

Nothing in this document is machine-checked. In particular:

- T1–T15 have only proof sketches or informal inductions.
- **T5 (uniqueness)** now has a complete paper proof by induction (§5.1).
  It still needs a Lean formalization. The main obligations are:
  - splitting the list sum with `Nodup`;
  - the truncated-subtraction case split for `min s (r i + R') − q`.
- **T13** needs a simultaneous induction over two schedules aligned by
  `proj_i`. Requests inside `proj_i` agree only through the induction
  hypothesis.
- T10's telescoping relies on T8, on `n ≥ 1`, and on all periods being
  settled in a completed `WF` run. The last follows from (F-b).
- T16–T21 are hand-computed and should close by `decide`/`rfl` once
  implemented.

### 7.3 Revision 2 → revision 3 (targeted)

The economic model and the four §4 traces are unchanged.

Statements corrected:

1. **T5.** The revision-2 "prefix" argument was removed.
   - T5 now has explicit hypotheses: `Nodup` π, A1, A3, and A4 on π, with
     the conclusion pointwise on π.
   - Its proof is an induction on `π` that generalizes `s`. A1, A3, and A4
     force `g i = min (r i) s` for the head. The residual problem
     `(π', s − q)` satisfies the same hypotheses.
   - §7.2 was updated to match.
2. **T8 and T10.**
   - T8's clause `openS 1 = ω` now requires `n ≥ 1`.
   - T10's equation `Σ collected = ω − closeS n` now requires `n ≥ 1`. The
     `n = 0` case is stated separately.
   - T8's successor guard `t < n` is unchanged.
3. **T15.**
   - It now names the benchmark-specific hypotheses (E1, E2, E3, E4, B1, and
     `WF` benchmark schedules) that guarantee two distinct opening stocks
     and differing period-1 grants.
   - The secondary-witness sentence "only because `σ_{B,2}` is constant"
     became "because `σ_{B,2}` returns 1 on both histories".
4. **U2.** "Only audit ordinals 3 and 4 depend on this" became a statement
   that both ordinals (3 ↔ 4) and stages (7 ↔ 8) swap, while no private
   history, request, grant, or stock changes.
5. **C3.** It is now conditional on `σ_{B,2}` returning different values on
   B's two period-2 histories, not merely on reading the receipt.
6. **Cross-reference fix.** T13's proviso now cites C8; revision 2
   incorrectly cited C7.

No new economic assumptions were introduced. T15's hypotheses are existing
E-labels.

Counterexample re-check for the corrected statements:

- **T5.** I tested the induction against `r i = 0`, `s = 0`, and
  `r i > s`. No counterexample was found.
- **T8 and T10.** No counterexample remains with `n ≥ 1`.
- **T15.** It holds for both benchmark schedules.
- **U2.** I checked the swapped order
  `[…, settle 2, deliver A 1, deliver B 2, deliver A 2, collect]` under
  `S_LATE`. Only the audit entries' ord and stage change. (This check was
  superseded in revision 4: the intermediate private histories also
  differ.)
- **C3.** Its conditional form is exact. It is necessary and sufficient for
  the period-2 requests to differ, given that A's history coincides.

### 7.4 Revision 3 → revision 4 (targeted; proposal frozen after this)

The economic model, the economic assumptions, and the four §4 traces are
unchanged. No proof-sketch detail was added.

1. **U2.** "No private history … depends on this choice" became: private
   histories can differ between the two final deliveries; they agree after
   both; no decision occurs between or after them; requests, grants, stock,
   and the final histories are order-independent.
2. **T15.**
   - The `t = 1` equal-history witness is kept, and it is now the sole
     witness.
   - The `t = 2` "secondary witness" was removed as an equal-history
     witness. It is retained as a separate remark about equal requests
     with different grants, with B2 and B3 stated as the assumptions it
     uses.
   - C3's wording was changed from "secondary T15 witness" to "T15
     equal-requests remark", and the §7.3 U2 check was annotated as
     superseded.
3. **A5.** `open_1 = ω` now applies only when `n ≥ 1`. The `n = 0` case is
   stated (no periods, no grants, stock `ω`), consistent with T8 and T10.
