/-
Axiom audit: run with `lake env lean AxiomAudit.lean`.
Expected: only Lean's standard axioms (propext, Classical.choice, Quot.sound)
or none; in particular no `sorryAx` and no custom axioms.
-/
import IndependentArch

open IndependentArch.Allocation IndependentArch.Benchmark

#print axioms serial_le_req
#print axioms serial_sum_eq_min
#print axioms serial_conservation
#print axioms serial_feasible
#print axioms serial_priority
#print axioms serial_satisfies_axioms
#print axioms serial_unique
#print axioms serial_unique_fun
#print axioms stock_one_A_alone
#print axioms stock_one_B_alone
#print axioms stock_one_both

-- Milestone 2
open IndependentArch.Schedule

#print axioms run_open_eq
#print axioms run_carryover
#print axioms run_open_one
#print axioms run_grant_bounds
#print axioms collection_backed
#print axioms audit_truthful
#print axioms audit_ord
#print axioms audit_stages
#print axioms audit_complete
#print axioms receipt_causal
#print axioms wf_S_LATE
#print axioms wf_S_EARLY
#print axioms case1_record
#print axioms case2_record
#print axioms case3a_record
#print axioms case3b_record
#print axioms case1_hA2
#print axioms case2_hA2
#print axioms case3a_hA2
#print axioms case3b_hA2
#print axioms policy_B1
#print axioms policy_B2
#print axioms policy_B3

-- Milestone 3
#print axioms privacy_noninterference
#print axioms hist_eq_replay
#print axioms run_req_eq_policy
#print axioms requests_measurable
#print axioms hidden_stock_changes_grants
#print axioms hidden_stock_witness_values
#print axioms period2_equal_requests_remark
#print axioms timing_changes_requests_and_grants
#print axioms schedules_differ_by_one_move
#print axioms zero_receipt_no_suppression
#print axioms late_counterfactual_replay
#print axioms ordinal_projection_insufficient_zero
#print axioms ordinal_projection_insufficient_three
#print axioms C7_global_ordinals_break_privacy
#print axioms C7_hist_by_T13
#print axioms C8_unconditional_noninterference_false

-- Remaining allocation obligations (T6, T7)
#print axioms serial_monotone_stock
#print axioms serial_stock_one_singleton
#print axioms add_le_listSum
#print axioms stock_one_not_both
#print axioms serial_stock_one_not_both
