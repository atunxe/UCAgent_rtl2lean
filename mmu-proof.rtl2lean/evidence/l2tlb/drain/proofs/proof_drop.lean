import Verification
import Std.Tactic.BVDecide
namespace RTL2LeanProofs
set_option maxHeartbeats 4000000
private theorem drop (s : Model.State) (i : Model.Inputs) : Model.p0_goal_drop_holds (Model.step s i).2 := by
  cases h3 : i.auto_out_d_bits_source.getLsbD 3 <;>
    cases h2 : i.auto_out_d_bits_source.getLsbD 2 <;>
    cases h1 : i.auto_out_d_bits_source.getLsbD 1 <;>
    cases h0 : i.auto_out_d_bits_source.getLsbD 0 <;>
    simp only [Model.p0_goal_drop_holds, Model.step, h3,h2,h1,h0] <;> simp <;> bv_decide
theorem p0_goal_drop : Model.p0_goal_drop_safe := by
  intro s u n _ _
  exact drop _ _
end RTL2LeanProofs
