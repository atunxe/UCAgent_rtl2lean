import LeanGoals
namespace RTL2LeanProofs
theorem lean_goal_modes : RTL2LeanGoals.goal_modes := by
  unfold RTL2LeanGoals.goal_modes
  native_decide
end RTL2LeanProofs

-- Diagnostic continuation of the failing trace; not a safety theorem.
open Cases in
example : (observe [rst,fill 0 0,readAt 0,idle,rst,idle,readAt 0,idle]).map
    (fun o => (o.io_r_resp_0_bits_hit.toNat, o.io_r_resp_0_bits_ppn_0.toNat)) =
    [(0,0),(0,0),(0,0),(1,9),(1,9),(1,9),(1,9),(0,0)] := by native_decide
