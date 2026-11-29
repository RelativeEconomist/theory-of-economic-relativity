/-
Milestone 1 — Serial priority allocation (definitions).

Source: independent-architecture-proposal.md, Revision 4
(SHA-256 1cfed746e453e83dfa8575274c9e383af6c7efbcc524d1024ed4af9bd88a45f9),
§1.1, §1.3, §2.1 (A1, A2), §2.2 E4 (A3, A4), §3.2.

General: `I` is any type with decidable equality. The finite requester
population is carried by the priority list `π : List I`; hypotheses such as
`π.Nodup` and covering (`∀ i, i ∈ π`) are stated explicitly on each theorem
that needs them. Stock and requests are natural numbers.

No benchmark-specific data appears in this file.
-/
import Mathlib

namespace IndependentArch.Allocation

/-- Sum of `f` over the priority list `π` (proposal notation `Σ_{i∈π} f i`). -/
def listSum {I : Type*} (π : List I) (f : I → ℕ) : ℕ := (π.map f).sum

variable {I : Type*} [DecidableEq I]

/-- Serial priority allocation over remaining stock (proposal §3.2).

The head of the list receives `q = min (r i) s`; the tail is served from the
remaining stock `s - q`. The head's value is written last, which is
`Function.update (serial π' (s - q) r) i q` written as an explicit `if`. -/
def serial : List I → ℕ → (I → ℕ) → (I → ℕ)
  | [], _, _ => fun _ => 0
  | i :: π', s, r => fun j =>
      if j = i then min (r i) s else serial π' (s - min (r i) s) r j

/-- Closing (remaining) stock after serial allocation (proposal §3.2). -/
def rem (π : List I) (s : ℕ) (r : I → ℕ) : ℕ := s - listSum π (serial π s r)

/-! ### Axioms on a candidate grant profile `g` (proposal §2.1, §2.2), stated on `π`. -/

/-- A1 Request-boundedness, on the members of `π`. -/
def RequestBounded (π : List I) (r g : I → ℕ) : Prop :=
  ∀ j ∈ π, g j ≤ r j

/-- A2 Stock-feasibility. -/
def StockFeasible (π : List I) (s : ℕ) (g : I → ℕ) : Prop :=
  listSum π g ≤ s

/-- A3 Non-wastefulness. -/
def NonWasteful (π : List I) (s : ℕ) (r g : I → ℕ) : Prop :=
  listSum π g = min s (listSum π r)

/-- A4 Strict priority. "`i` precedes `j` in `π`" is encoded as `[i, j] <+ π`
(`List.Sublist`); under `π.Nodup` this forces `i ≠ j`. -/
def StrictPriority (π : List I) (r g : I → ℕ) : Prop :=
  ∀ i j, [i, j].Sublist π → 0 < g j → g i = r i

end IndependentArch.Allocation
