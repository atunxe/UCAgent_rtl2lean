import support_frames
namespace RTL2LeanProofs
def p4_goal_idle_witness : Verification.Trace := { inputs := GateFrames.frames }
example : p4_goal_idle_witness.verifies 4 4 .hit = true := by native_decide
end RTL2LeanProofs
