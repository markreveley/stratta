/-!
A twin for the probe. A thread's n-th permission request is given the number n as its
label, counting from zero. The claim: among the labels given to the first n requests,
none appears twice.
-/
namespace Labels

/-- The labels given to the first `n` requests of a thread, in order. -/
def given (n : Nat) : List Nat := List.range n

/-- No label is given twice. -/
theorem label_never_reused (n : Nat) : (given n).Nodup := by
  unfold given
  exact List.nodup_range

/-- A different request gets a different label. -/
theorem label_injective (i j n : Nat) (hi : i < n) (hj : j < n)
    (h : (given n)[i]'(by simp [given]; exact hi) = (given n)[j]'(by simp [given]; exact hj)) : i = j := by
  simpa [given] using h

end Labels
