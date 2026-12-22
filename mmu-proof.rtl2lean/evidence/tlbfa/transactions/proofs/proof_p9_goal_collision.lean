import Verification
namespace RTL2LeanProofs
def p9_goal_collision_witness : Verification.Trace := { inputs := [
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with wr := 1 },
    { (default : Model.Inputs) with req := 1 },
    { (default : Model.Inputs) with wr := 1, alt := 1, flush := 1 },
    { (default : Model.Inputs) with req := 1 },
    default] }
end RTL2LeanProofs
