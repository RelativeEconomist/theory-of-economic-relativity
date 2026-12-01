import TERFlagship1.Traces

/- Guard the transitive dependencies of every public theorem under the pinned toolchain. -/

/-- info: 'TER.selection_mem' does not depend on any axioms -/
#guard_msgs in
#print axioms TER.selection_mem

/-- info: 'TER.replay_factual' does not depend on any axioms -/
#guard_msgs in
#print axioms TER.replay_factual

/-- info: 'TER.mem_reportsBefore' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms TER.mem_reportsBefore

/-- info: 'TER.Flagship1.joint_realization_satisfies_K' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.joint_realization_satisfies_K

/-- info: 'TER.Flagship1.request_bound' does not depend on any axioms -/
#guard_msgs in
#print axioms TER.Flagship1.request_bound

/-- info: 'TER.Flagship1.stock_conservation' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.stock_conservation

/-- info: 'TER.Flagship1.persistence_requires_feasible_continuation' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.persistence_requires_feasible_continuation

/-- info: 'TER.Flagship1.selection_precedes_realization' does not depend on any axioms -/
#guard_msgs in
#print axioms TER.Flagship1.selection_precedes_realization

/-- info: 'TER.Flagship1.selected_from_Fhat' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.selected_from_Fhat

/-- info: 'TER.Flagship1.run_allocation_constraints' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.run_allocation_constraints

/-- info: 'TER.Flagship1.stock_carries_over' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.stock_carries_over

/-- info: 'TER.Flagship1.run_stock_conservation' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.run_stock_conservation

/-- info: 'TER.Flagship1.deliveries_causal_and_truthful' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.deliveries_causal_and_truthful

/-- info: 'TER.Flagship1.preselection_reports_match_delivery_prefix' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.preselection_reports_match_delivery_prefix

/-- info: 'TER.Flagship1.preselection_private_inputs' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.preselection_private_inputs

/-- info: 'TER.Flagship1.selection_consistent_at_fixed_agent_inputs' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.selection_consistent_at_fixed_agent_inputs

/-- info: 'TER.Flagship1.late_receipt_cannot_change_A_second_selection' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.late_receipt_cannot_change_A_second_selection

/-- info: 'TER.Flagship1.trace_three_late' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.trace_three_late

/-- info: 'TER.Flagship1.trace_three_early' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.trace_three_early

/-- info: 'TER.Flagship1.trace_zero_late' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.trace_zero_late

/-- info: 'TER.Flagship1.trace_zero_early' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.trace_zero_early

/-- info: 'TER.Flagship1.trace_late_reversed' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.trace_late_reversed

/-- info: 'TER.Flagship1.one_unit_individually_fillable' does not depend on any axioms -/
#guard_msgs in
#print axioms TER.Flagship1.one_unit_individually_fillable

/-- info: 'TER.Flagship1.one_unit_cannot_fill_both' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms TER.Flagship1.one_unit_cannot_fill_both

/-- info: 'TER.Flagship1.late_second_settlement_replay' depends on axioms: [propext, Classical.choice] -/
#guard_msgs in
#print axioms TER.Flagship1.late_second_settlement_replay
