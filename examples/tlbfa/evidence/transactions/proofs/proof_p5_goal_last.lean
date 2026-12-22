import Verification
namespace RTL2LeanProofs
def p5_goal_last_witness : Verification.Trace := { inputs := [
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with wr := 1, alt := 1, mode := 2, way := 47 },
    { (default : Model.Inputs) with req := 1, mode := 2 },
    default] }
end RTL2LeanProofs
