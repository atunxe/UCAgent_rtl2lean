import support_frames
namespace RTL2LeanProofs
def p2_goal_resume_witness : Verification.Trace := { inputs := GateFrames.frames }
example : p2_goal_resume_witness.verifies 2 4 .hit = true := by native_decide
end RTL2LeanProofs
