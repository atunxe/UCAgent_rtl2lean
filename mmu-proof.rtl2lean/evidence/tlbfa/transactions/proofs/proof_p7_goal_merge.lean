import Verification
namespace RTL2LeanProofs
def p7_goal_merge_witness : Verification.Trace := { inputs := [
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with wr := 1 },
    { (default : Model.Inputs) with wr := 1, alt := 1, way := 47 },
    { (default : Model.Inputs) with req := 1 },
    default] }
end RTL2LeanProofs
