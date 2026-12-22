import Verification
namespace RTL2LeanProofs
def p1_goal_roundtrip_witness : Verification.Trace where
  inputs := [⟨0,0,0,0,1⟩,⟨0,0,1,0,0⟩] ++
    ((List.range 40).map fun n => ⟨0,BitVec.ofNat 43 n,0,1,0⟩) ++
    [⟨0,40,0,1,0⟩,⟨0,40,1,1,0⟩,⟨0,40,1,1,0⟩] ++ List.replicate 40 ⟨0,0,1,0,0⟩
example : p1_goal_roundtrip_witness.verifies 1 84 .hit = true := by native_decide
end RTL2LeanProofs
