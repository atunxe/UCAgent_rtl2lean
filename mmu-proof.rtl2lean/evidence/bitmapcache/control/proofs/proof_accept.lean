import LeanGoals
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
private theorem one (b : Bool) : BitVec.ofNat 1 (RTL2Lean.pack [b]) = (if b then 1 else 0) := by cases b <;> rfl
private theorem two (a b : Bool) : BitVec.ofNat 2 (RTL2Lean.pack [a,b]) = (if a then 1 else 0) + (if b then 2 else 0) := by cases a <;> cases b <;> rfl
set_option maxHeartbeats 2000000 in
theorem lean_goal_accept : RTL2LeanGoals.goal_accept := by
  intro s u
  cases u
  simp only [Model.step, one, two]
  bv_decide
end RTL2LeanProofs
