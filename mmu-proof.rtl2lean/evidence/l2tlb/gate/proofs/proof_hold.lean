import support_frames
namespace RTL2LeanProofs
def p1_goal_hold_counterexample : Verification.Trace := { inputs := GateFrames.frames.take 4 }
example : p1_goal_hold_counterexample.verifies 1 3 .failed = true := by native_decide
end RTL2LeanProofs
