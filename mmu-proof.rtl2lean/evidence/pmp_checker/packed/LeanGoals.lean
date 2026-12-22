import Verification
namespace RTL2LeanGoals
/-- [FG-RECOVERY/FC-RECOVERY/CK-STATELESS] Any two prior states yield identical outputs for the same current inputs. -/
def goal_history : Prop := ∀ (a b : Model.State) (i : Model.Inputs),
  (Model.step a i).2.outputs = (Model.step b i).2.outputs
end RTL2LeanGoals
