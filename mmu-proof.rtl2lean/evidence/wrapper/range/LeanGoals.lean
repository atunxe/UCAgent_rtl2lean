import Verification
namespace RTL2LeanGoals
/-- [FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] All PLRU states produce legal write indices. -/
def goal_range : Prop := ∀ tree : BitVec 47,
  (Model.step (Model.initialState 0) ⟨tree⟩).2.outputs.victim.toNat < 48
end RTL2LeanGoals
