import Verification
namespace RTL2LeanProofs
def p0_goal_reset_counterexample : Verification.Trace := { inputs := [
    { (default : Model.Inputs) with reset := 1 },
    { (default : Model.Inputs) with wr := 1 },
    { (default : Model.Inputs) with req := 1 },
    default,
    { (default : Model.Inputs) with reset := 1 }] }
end RTL2LeanProofs
