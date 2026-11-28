module

public import Quint

/-! `labelsNeverReused` of `requests.qnt`, for any set of requests. On its own it is not
inductive: nothing in it says the next label is new. `labelsBelowNext` says so, and
`holds_by_invariants` proves `labelsNeverReused` from the two of them. -/

set_option veil.smt.trust false

quint_module "requests.qnt" (main := requests) (smt := true) (invariants := [labelsNeverReused, labelsBelowNext, labelKeys, statusKeys])

#gen_theorems

theorem labelsNeverReused_holds : holds% labelsNeverReused := by holds_by_invariants

end requests
