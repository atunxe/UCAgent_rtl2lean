import Verification
namespace RTL2LeanProofs
def p8_goal_cross_witness : Verification.Trace := { inputs := [
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with wr := 1 },
    { (default : Model.Inputs) with req := 1, mode := 2 },
    default] }
end RTL2LeanProofs
