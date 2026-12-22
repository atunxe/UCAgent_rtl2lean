import LeanGoals
open Model RTL2Lean
namespace RTL2LeanProofs
set_option maxRecDepth 65536
set_option maxHeartbeats 8000000
private def modelName (n : String) : Lean.Name :=
  .str (.str (.num (.str (.mkSimple "_private") "PTWFilter") 0) "Model") n
open Lean Elab Term in
elab "modelFn%" n:str : term => return mkConst (modelName n.getString)
abbrev W := modelFn% "evalWires"
open Lean Elab Tactic in
elab "expandW" : tactic => liftMetaTactic1 fun g => do
  g.deltaTarget fun n => n == modelName "evalWires"
abbrev G := Gate GateOp
private def push (w : Array Bool) (g : G) := w.push (evaluateGate g.op w[g.a]! w[g.b]! w[g.c]!)
private theorem keep (gs : List G) (w : Array Bool) (i : Nat) (hi : i < w.size) :
    (gs.foldl push w)[i]! = w[i]! := by
  induction gs generalizing w with
  | nil => rfl
  | cons g gs ih =>
    rw [List.foldl_cons, ih _ (by simp [push]; omega)]
    simp [push, getElem!_pos, hi, Nat.lt_succ_of_lt hi, Array.getElem_push_lt]
private theorem project (gs : List G) (w : Array Bool) (k : Nat) (g : G)
    (hg : gs[k]? = some g) (ha : g.a < w.size+k) (hb : g.b < w.size+k) (hc : g.c < w.size+k) :
    let f := gs.foldl push w
    f[w.size+k]! = evaluateGate g.op f[g.a]! f[g.b]! f[g.c]! := by
  induction gs generalizing w k with
  | nil => simp at hg
  | cons x xs ih =>
    cases k with
    | succ k =>
      simp only [List.getElem?_cons_succ] at hg
      simpa [push,Nat.add_assoc,Nat.add_comm,Nat.add_left_comm] using ih (push w x) k hg
        (by simp [push]; omega) (by simp [push]; omega) (by simp [push]; omega)
    | zero =>
      simp at hg; subst x
      simp only [Nat.add_zero,List.foldl_cons] at *
      rw [keep _ _ _ (by simp [push]),keep _ _ _ (by simp [push]; omega),keep _ _ _ (by simp [push]; omega),keep _ _ _ (by simp [push]; omega)]
      simp [push, getElem!_pos, ha,hb,hc,Nat.lt_succ_of_lt,Array.getElem_push_lt]
deriving instance DecidableEq for GateOp
deriving instance DecidableEq for Gate

private def gates : Array G := RTL2LeanGates_0.gateBlock_0 ++ RTL2LeanGates_0.gateBlock_1 ++ RTL2LeanGates_0.gateBlock_2 ++ RTL2LeanGates_0.gateBlock_3 ++ RTL2LeanGates_0.gateBlock_4 ++ RTL2LeanGates_0.gateBlock_5 ++ RTL2LeanGates_0.gateBlock_6 ++ RTL2LeanGates_0.gateBlock_7 ++ RTL2LeanGates_0.gateBlock_8 ++ RTL2LeanGates_0.gateBlock_9 ++ RTL2LeanGates_0.gateBlock_10 ++ RTL2LeanGates_0.gateBlock_11 ++ RTL2LeanGates_0.gateBlock_12 ++ RTL2LeanGates_0.gateBlock_13 ++ RTL2LeanGates_0.gateBlock_14 ++ RTL2LeanGates_0.gateBlock_15 ++ RTL2LeanGates_1.gateBlock_16 ++ RTL2LeanGates_1.gateBlock_17 ++ RTL2LeanGates_1.gateBlock_18 ++ RTL2LeanGates_1.gateBlock_19 ++ RTL2LeanGates_1.gateBlock_20 ++ RTL2LeanGates_1.gateBlock_21 ++ RTL2LeanGates_1.gateBlock_22 ++ RTL2LeanGates_1.gateBlock_23 ++ RTL2LeanGates_1.gateBlock_24
private def seed (state : State) (input : Inputs) := (modelFn% "wireInit_0") input state ++ (modelFn% "wireInit_1") input state ++ (modelFn% "wireInit_2") input state ++ (modelFn% "wireInit_3") input state ++ (modelFn% "wireInit_4") input state
private theorem link (s : State) (u : Inputs) : W s u = gates.toList.foldl push (seed s u) := by
  unfold W
  expandW
  simp only [gates,Array.foldl_toList,Array.foldl_append,evalGates,seed]
  unfold push
  rfl
private theorem sizeSeed (s : State) (u : Inputs) : (seed s u).size = 1038 := by
  simp only [seed,Array.size_append]
  rfl
open Lean Elab Tactic in
elab "expandEval" : tactic => liftMetaTactic1 fun g => do
  g.deltaTarget fun n => n == modelName "evaluate"
private theorem out (s : State) (u : Inputs) :
    (Model.step s u).2.outputs.io_tlb_req_0_ready = BitVec.ofNat 1 (pack [(W s u)[6386]!]) := by
  unfold Model.step W
  expandEval
  rfl
private theorem atSeed (s : State) (u : Inputs) (i : Nat) (hi : i < 1038) :
    (W s u)[i]! = (seed s u)[i]! := by
  rw [link,keep _ _ i (by rw [sizeSeed]; exact hi)]
private theorem atGate (s : State) (u : Inputs) (i k : Nat) (g : G) (hi : 1038+k=i)
    (hg : gates.toList[k]? = some g) (ha : g.a < i) (hb : g.b < i) (hc : g.c < i) :
    (W s u)[i]! = evaluateGate g.op (W s u)[g.a]! (W s u)[g.b]! (W s u)[g.c]! := by
  have p := project gates.toList (seed s u) k g hg (by rw [sizeSeed,hi]; exact ha) (by rw [sizeSeed,hi]; exact hb) (by rw [sizeSeed,hi]; exact hc)
  simp only [sizeSeed, hi] at p
  simp only [link]; exact p
private theorem sz0 (s : State) (u : Inputs) : ((modelFn% "wireInit_0") u s).size = 256 := by rfl
private theorem sz1 (s : State) (u : Inputs) : ((modelFn% "wireInit_1") u s).size = 256 := by rfl
private theorem sz2 (s : State) (u : Inputs) : ((modelFn% "wireInit_2") u s).size = 256 := by rfl
private theorem sz3 (s : State) (u : Inputs) : ((modelFn% "wireInit_3") u s).size = 256 := by rfl
private theorem sz4 (s : State) (u : Inputs) : ((modelFn% "wireInit_4") u s).size = 14 := by rfl
private theorem w367 (state : State) (input : Inputs) : (W state input)[367]! = input.«reset».getLsbD 0 := by
  rw [atSeed state input 367 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w0 (state : State) (input : Inputs) : (W state input)[0]! = false := by
  rw [atSeed state input 0 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rfl
private theorem w1018 (state : State) (input : Inputs) : (W state input)[1018]! = state.regs.getLsbD 650 := by
  rw [atSeed state input 1018 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w1048 (s : State) (u : Inputs) : (W s u)[1048]! = evaluateGate .muxGate (W s u)[367]! (W s u)[0]! (W s u)[1018]! := by
  have h : gates.toList[10]? = some (⟨.muxGate,367,0,1018⟩ : G) := by native_decide
  exact atGate s u 1048 10 ⟨.muxGate,367,0,1018⟩ rfl h (by decide) (by decide) (by decide)
private theorem w1017 (state : State) (input : Inputs) : (W state input)[1017]! = state.regs.getLsbD 649 := by
  rw [atSeed state input 1017 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w1047 (s : State) (u : Inputs) : (W s u)[1047]! = evaluateGate .muxGate (W s u)[367]! (W s u)[0]! (W s u)[1017]! := by
  have h : gates.toList[9]? = some (⟨.muxGate,367,0,1017⟩ : G) := by native_decide
  exact atGate s u 1047 9 ⟨.muxGate,367,0,1017⟩ rfl h (by decide) (by decide) (by decide)
private theorem w2794 (s : State) (u : Inputs) : (W s u)[2794]! = evaluateGate .andGate (W s u)[1048]! (W s u)[1047]! (W s u)[0]! := by
  have h : gates.toList[1756]? = some (⟨.andGate,1048,1047,0⟩ : G) := by native_decide
  exact atGate s u 2794 1756 ⟨.andGate,1048,1047,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w1016 (state : State) (input : Inputs) : (W state input)[1016]! = state.regs.getLsbD 648 := by
  rw [atSeed state input 1016 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w1046 (s : State) (u : Inputs) : (W s u)[1046]! = evaluateGate .muxGate (W s u)[367]! (W s u)[0]! (W s u)[1016]! := by
  have h : gates.toList[8]? = some (⟨.muxGate,367,0,1016⟩ : G) := by native_decide
  exact atGate s u 1046 8 ⟨.muxGate,367,0,1016⟩ rfl h (by decide) (by decide) (by decide)
private theorem w1015 (state : State) (input : Inputs) : (W state input)[1015]! = state.regs.getLsbD 647 := by
  rw [atSeed state input 1015 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w1045 (s : State) (u : Inputs) : (W s u)[1045]! = evaluateGate .muxGate (W s u)[367]! (W s u)[0]! (W s u)[1015]! := by
  have h : gates.toList[7]? = some (⟨.muxGate,367,0,1015⟩ : G) := by native_decide
  exact atGate s u 1045 7 ⟨.muxGate,367,0,1015⟩ rfl h (by decide) (by decide) (by decide)
private theorem w366 (state : State) (input : Inputs) : (W state input)[366]! = input.«io_tlb_req_0_valid».getLsbD 0 := by
  rw [atSeed state input 366 (by decide),getElem!_pos _ _ (by rw [sizeSeed]; decide)]
  unfold seed
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_left (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)] 
  rw [Array.getElem_append_right (by simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4]; decide)]
  simp only [Array.size_append,sz0,sz1,sz2,sz3,sz4,Nat.reduceAdd,Nat.reduceSub]
  rfl
private theorem w2789 (s : State) (u : Inputs) : (W s u)[2789]! = evaluateGate .andGate (W s u)[1045]! (W s u)[366]! (W s u)[0]! := by
  have h : gates.toList[1751]? = some (⟨.andGate,1045,366,0⟩ : G) := by native_decide
  exact atGate s u 2789 1751 ⟨.andGate,1045,366,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w3853 (s : State) (u : Inputs) : (W s u)[3853]! = evaluateGate .andGate (W s u)[1046]! (W s u)[2789]! (W s u)[0]! := by
  have h : gates.toList[2815]? = some (⟨.andGate,1046,2789,0⟩ : G) := by native_decide
  exact atGate s u 3853 2815 ⟨.andGate,1046,2789,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w4551 (s : State) (u : Inputs) : (W s u)[4551]! = evaluateGate .andGate (W s u)[2794]! (W s u)[3853]! (W s u)[0]! := by
  have h : gates.toList[3513]? = some (⟨.andGate,2794,3853,0⟩ : G) := by native_decide
  exact atGate s u 4551 3513 ⟨.andGate,2794,3853,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5094 (s : State) (u : Inputs) : (W s u)[5094]! = evaluateGate .notGate (W s u)[4551]! (W s u)[0]! (W s u)[0]! := by
  have h : gates.toList[4056]? = some (⟨.notGate,4551,0,0⟩ : G) := by native_decide
  exact atGate s u 5094 4056 ⟨.notGate,4551,0,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w4552 (s : State) (u : Inputs) : (W s u)[4552]! = evaluateGate .andGate (W s u)[1047]! (W s u)[3853]! (W s u)[0]! := by
  have h : gates.toList[3514]? = some (⟨.andGate,1047,3853,0⟩ : G) := by native_decide
  exact atGate s u 4552 3514 ⟨.andGate,1047,3853,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5095 (s : State) (u : Inputs) : (W s u)[5095]! = evaluateGate .xorGate (W s u)[1048]! (W s u)[4552]! (W s u)[0]! := by
  have h : gates.toList[4057]? = some (⟨.xorGate,1048,4552,0⟩ : G) := by native_decide
  exact atGate s u 5095 4057 ⟨.xorGate,1048,4552,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w4550 (s : State) (u : Inputs) : (W s u)[4550]! = evaluateGate .xorGate (W s u)[1047]! (W s u)[3853]! (W s u)[0]! := by
  have h : gates.toList[3512]? = some (⟨.xorGate,1047,3853,0⟩ : G) := by native_decide
  exact atGate s u 4550 3512 ⟨.xorGate,1047,3853,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5573 (s : State) (u : Inputs) : (W s u)[5573]! = evaluateGate .andGate (W s u)[5095]! (W s u)[4550]! (W s u)[0]! := by
  have h : gates.toList[4535]? = some (⟨.andGate,5095,4550,0⟩ : G) := by native_decide
  exact atGate s u 5573 4535 ⟨.andGate,5095,4550,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5093 (s : State) (u : Inputs) : (W s u)[5093]! = evaluateGate .notGate (W s u)[4550]! (W s u)[0]! (W s u)[0]! := by
  have h : gates.toList[4055]? = some (⟨.notGate,4550,0,0⟩ : G) := by native_decide
  exact atGate s u 5093 4055 ⟨.notGate,4550,0,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5574 (s : State) (u : Inputs) : (W s u)[5574]! = evaluateGate .andGate (W s u)[5095]! (W s u)[5093]! (W s u)[0]! := by
  have h : gates.toList[4536]? = some (⟨.andGate,5095,5093,0⟩ : G) := by native_decide
  exact atGate s u 5574 4536 ⟨.andGate,5095,5093,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w3852 (s : State) (u : Inputs) : (W s u)[3852]! = evaluateGate .xorGate (W s u)[1046]! (W s u)[2789]! (W s u)[0]! := by
  have h : gates.toList[2814]? = some (⟨.xorGate,1046,2789,0⟩ : G) := by native_decide
  exact atGate s u 3852 2814 ⟨.xorGate,1046,2789,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w4549 (s : State) (u : Inputs) : (W s u)[4549]! = evaluateGate .notGate (W s u)[3852]! (W s u)[0]! (W s u)[0]! := by
  have h : gates.toList[3511]? = some (⟨.notGate,3852,0,0⟩ : G) := by native_decide
  exact atGate s u 4549 3511 ⟨.notGate,3852,0,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w2790 (s : State) (u : Inputs) : (W s u)[2790]! = evaluateGate .xorGate (W s u)[1045]! (W s u)[366]! (W s u)[0]! := by
  have h : gates.toList[1752]? = some (⟨.xorGate,1045,366,0⟩ : G) := by native_decide
  exact atGate s u 2790 1752 ⟨.xorGate,1045,366,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5092 (s : State) (u : Inputs) : (W s u)[5092]! = evaluateGate .andGate (W s u)[4549]! (W s u)[2790]! (W s u)[0]! := by
  have h : gates.toList[4054]? = some (⟨.andGate,4549,2790,0⟩ : G) := by native_decide
  exact atGate s u 5092 4054 ⟨.andGate,4549,2790,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5572 (s : State) (u : Inputs) : (W s u)[5572]! = evaluateGate .orGate (W s u)[3852]! (W s u)[5092]! (W s u)[0]! := by
  have h : gates.toList[4534]? = some (⟨.orGate,3852,5092,0⟩ : G) := by native_decide
  exact atGate s u 5572 4534 ⟨.orGate,3852,5092,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5700 (s : State) (u : Inputs) : (W s u)[5700]! = evaluateGate .andGate (W s u)[5574]! (W s u)[5572]! (W s u)[0]! := by
  have h : gates.toList[4662]? = some (⟨.andGate,5574,5572,0⟩ : G) := by native_decide
  exact atGate s u 5700 4662 ⟨.andGate,5574,5572,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w5978 (s : State) (u : Inputs) : (W s u)[5978]! = evaluateGate .orGate (W s u)[5573]! (W s u)[5700]! (W s u)[0]! := by
  have h : gates.toList[4940]? = some (⟨.orGate,5573,5700,0⟩ : G) := by native_decide
  exact atGate s u 5978 4940 ⟨.orGate,5573,5700,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w6155 (s : State) (u : Inputs) : (W s u)[6155]! = evaluateGate .andGate (W s u)[5094]! (W s u)[5978]! (W s u)[0]! := by
  have h : gates.toList[5117]? = some (⟨.andGate,5094,5978,0⟩ : G) := by native_decide
  exact atGate s u 6155 5117 ⟨.andGate,5094,5978,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w6307 (s : State) (u : Inputs) : (W s u)[6307]! = evaluateGate .orGate (W s u)[4551]! (W s u)[6155]! (W s u)[0]! := by
  have h : gates.toList[5269]? = some (⟨.orGate,4551,6155,0⟩ : G) := by native_decide
  exact atGate s u 6307 5269 ⟨.orGate,4551,6155,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem w6386 (s : State) (u : Inputs) : (W s u)[6386]! = evaluateGate .notGate (W s u)[6307]! (W s u)[0]! (W s u)[0]! := by
  have h : gates.toList[5348]? = some (⟨.notGate,6307,0,0⟩ : G) := by native_decide
  exact atGate s u 6386 5348 ⟨.notGate,6307,0,0⟩ rfl h (by decide) (by decide) (by decide)
private theorem single (b : Bool) : (BitVec.ofNat 1 (pack [b]) = 1) ↔ b = true := by cases b <;> decide
theorem lean_goal_ready : RTL2LeanGoals.goal_ready := by
  intro s u hr
  simp only [out,w367,w0,w1018,w1048,w1017,w1047,w2794,w1016,w1046,w1015,w1045,w366,w2789,w3853,w4551,w5094,w4552,w5095,w4550,w5573,w5093,w5574,w3852,w4549,w2790,w5092,w5572,w5700,w5978,w6155,w6307,w6386,evaluateGate,hr,single]
  bv_decide
end RTL2LeanProofs
