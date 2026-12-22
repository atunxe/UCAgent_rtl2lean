import support_bridge
import Std.Tactic.BVDecide

open Model RTL2Lean
namespace PTWProjection
set_option maxRecDepth 32768
set_option maxHeartbeats 20000000

private def modelName (n : String) : Lean.Name :=
  .str (.str (.num `_private.EntryCheck 0) "Model") n
open Lean Elab Term in
elab "ptwModel%" n:str : term => return mkConst (modelName n.getString)
open Lean Elab Tactic in
elab "expandPTWEval" : tactic => liftMetaTactic1 fun g => do
  g.deltaTarget fun n => n == modelName "evaluate"

def ws := ptwModel% "evalWires"
deriving instance DecidableEq for RTL2Lean.GateOp
deriving instance DecidableEq for RTL2Lean.Gate
abbrev G := Gate GateOp
def add (w : Array Bool) (g : G) := w.push (evaluateGate g.op w[g.a]! w[g.b]! w[g.c]!)
def ok (n : Nat) : List G → Bool
  | [] => true
  | g::gs => decide (g.a < n ∧ g.b < n ∧ g.c < n) && ok (n+1) gs


-- Shared, model-independent lemmas for the generated gate and state projections.
theorem keep (w : Array Bool) (gs : List G) (i : Nat) (h : i < w.size) :
    (gs.foldl add w)[i]! = w[i]! := by
  induction gs generalizing w with
  | nil => rfl
  | cons g gs ih =>
    rw [List.foldl_cons, ih _ (by simp [add]; omega)]
    unfold add
    rw [getElem!_pos _ _ (by simp; omega), Array.getElem_push_lt h, getElem!_pos w i h]

theorem atGate (w : Array Bool) (gs : List G) (h : ok w.size gs = true)
    (i : Nat) (g : G) (e : gs[i]? = some g) :
    let v := gs.foldl add w
    v[w.size+i]! = evaluateGate g.op v[g.a]! v[g.b]! v[g.c]! := by
  induction gs generalizing w i with
  | nil => simp at e
  | cons x xs ih =>
    simp only [ok, Bool.and_eq_true, decide_eq_true_eq] at h
    cases i with
    | succ i =>
      have t := ih (add w x) (by simpa [add] using h.2) i (by simpa using e)
      simpa only [List.foldl_cons, show (add w x).size = w.size + 1 by simp [add],
        Nat.add_right_comm w.size 1 i, Nat.add_assoc] using t
    | zero =>
      simp at e
      subst x
      dsimp only
      rw [keep _ _ _ h.1.1, keep _ _ _ h.1.2.1, keep _ _ _ h.1.2.2, Nat.add_zero,
        List.foldl_cons, keep _ _ _ (by simp [add])]
      unfold add
      rw [getElem!_pos _ _ (by simp), Array.getElem_push_eq]
def seed (s : State) (u : Inputs) := (ptwModel% "wireInit_0") u s ++ (ptwModel% "wireInit_1") u s ++ (ptwModel% "wireInit_2") u s ++ (ptwModel% "wireInit_3") u s ++ (ptwModel% "wireInit_4") u s
def gs := RTL2LeanGates_0.gateBlock_0.toList ++ RTL2LeanGates_0.gateBlock_1.toList ++ RTL2LeanGates_0.gateBlock_2.toList ++ RTL2LeanGates_0.gateBlock_3.toList ++ RTL2LeanGates_0.gateBlock_4.toList ++ RTL2LeanGates_0.gateBlock_5.toList ++ RTL2LeanGates_0.gateBlock_6.toList ++ RTL2LeanGates_0.gateBlock_7.toList ++ RTL2LeanGates_0.gateBlock_8.toList ++ RTL2LeanGates_0.gateBlock_9.toList ++ RTL2LeanGates_0.gateBlock_10.toList ++ RTL2LeanGates_0.gateBlock_11.toList ++ RTL2LeanGates_0.gateBlock_12.toList ++ RTL2LeanGates_0.gateBlock_13.toList ++ RTL2LeanGates_0.gateBlock_14.toList ++ RTL2LeanGates_0.gateBlock_15.toList ++ RTL2LeanGates_1.gateBlock_16.toList ++ RTL2LeanGates_1.gateBlock_17.toList ++ RTL2LeanGates_1.gateBlock_18.toList ++ RTL2LeanGates_1.gateBlock_19.toList ++ RTL2LeanGates_1.gateBlock_20.toList ++ RTL2LeanGates_1.gateBlock_21.toList ++ RTL2LeanGates_1.gateBlock_22.toList ++ RTL2LeanGates_1.gateBlock_23.toList ++ RTL2LeanGates_1.gateBlock_24.toList ++ RTL2LeanGates_1.gateBlock_25.toList ++ RTL2LeanGates_1.gateBlock_26.toList ++ RTL2LeanGates_1.gateBlock_27.toList ++ RTL2LeanGates_1.gateBlock_28.toList ++ RTL2LeanGates_1.gateBlock_29.toList ++ RTL2LeanGates_1.gateBlock_30.toList ++ RTL2LeanGates_1.gateBlock_31.toList ++ RTL2LeanGates_2.gateBlock_32.toList ++ RTL2LeanGates_2.gateBlock_33.toList ++ RTL2LeanGates_2.gateBlock_34.toList ++ RTL2LeanGates_2.gateBlock_35.toList ++ RTL2LeanGates_2.gateBlock_36.toList ++ RTL2LeanGates_2.gateBlock_37.toList ++ RTL2LeanGates_2.gateBlock_38.toList ++ RTL2LeanGates_2.gateBlock_39.toList ++ RTL2LeanGates_2.gateBlock_40.toList ++ RTL2LeanGates_2.gateBlock_41.toList ++ RTL2LeanGates_2.gateBlock_42.toList ++ RTL2LeanGates_2.gateBlock_43.toList ++ RTL2LeanGates_2.gateBlock_44.toList ++ RTL2LeanGates_2.gateBlock_45.toList ++ RTL2LeanGates_2.gateBlock_46.toList ++ RTL2LeanGates_2.gateBlock_47.toList ++ RTL2LeanGates_3.gateBlock_48.toList ++ RTL2LeanGates_3.gateBlock_49.toList ++ RTL2LeanGates_3.gateBlock_50.toList ++ RTL2LeanGates_3.gateBlock_51.toList ++ RTL2LeanGates_3.gateBlock_52.toList ++ RTL2LeanGates_3.gateBlock_53.toList ++ RTL2LeanGates_3.gateBlock_54.toList ++ RTL2LeanGates_3.gateBlock_55.toList ++ RTL2LeanGates_3.gateBlock_56.toList ++ RTL2LeanGates_3.gateBlock_57.toList ++ RTL2LeanGates_3.gateBlock_58.toList ++ RTL2LeanGates_3.gateBlock_59.toList ++ RTL2LeanGates_3.gateBlock_60.toList ++ RTL2LeanGates_3.gateBlock_61.toList ++ RTL2LeanGates_3.gateBlock_62.toList ++ RTL2LeanGates_3.gateBlock_63.toList ++ RTL2LeanGates_4.gateBlock_64.toList ++ RTL2LeanGates_4.gateBlock_65.toList ++ RTL2LeanGates_4.gateBlock_66.toList ++ RTL2LeanGates_4.gateBlock_67.toList ++ RTL2LeanGates_4.gateBlock_68.toList ++ RTL2LeanGates_4.gateBlock_69.toList ++ RTL2LeanGates_4.gateBlock_70.toList ++ RTL2LeanGates_4.gateBlock_71.toList ++ RTL2LeanGates_4.gateBlock_72.toList ++ RTL2LeanGates_4.gateBlock_73.toList ++ RTL2LeanGates_4.gateBlock_74.toList
theorem good : ok 1190 gs = true := by native_decide
theorem sizeSeed (s : State) (u : Inputs) : (seed s u).size = 1190 := by
  simp only [seed, Array.size_append]; rfl
theorem fold (s : State) (u : Inputs) : ws s u = gs.foldl add (seed s u) := by
  simp only [gs, List.foldl_append, Array.foldl_toList]; rfl
attribute [irreducible] ws
theorem eqn (s : State) (u : Inputs) (i : Nat) (g : G) (e : gs[i]? = some g) :
    (ws s u)[1190+i]! = evaluateGate g.op (ws s u)[g.a]! (ws s u)[g.b]! (ws s u)[g.c]! := by
  rw [fold, ← sizeSeed s u]
  exact atGate _ _ (by rw [sizeSeed]; exact good) i g e
theorem atSeed (s : State) (u : Inputs) (i : Nat) (h : i < 1190) :
    (ws s u)[i]! = (seed s u)[i]! := by
  rw [fold, keep _ _ _ (by rw [sizeSeed]; exact h)]
theorem same (s : State) (u : Inputs) : RTL2LeanRegisterBridge.wires s u = ws s u := by
  with_unfolding_all rfl
theorem leftRead (a b : Array Bool) (i : Nat) (h : i < a.size) : (a ++ b)[i]! = a[i]! := by
  rw [getElem!_pos _ _ (by simp; omega), Array.getElem_append_left h, getElem!_pos a i h]
theorem rightRead (a b : Array Bool) (i n : Nat) (h : a.size = n) (lo : n ≤ i) (hi : i - n < b.size) : (a ++ b)[i]! = b[i-n]! := by
  subst n
  rw [getElem!_pos _ _ (by simp; omega), Array.getElem_append_right lo, getElem!_pos b _ hi]
theorem seed0 (s : State) (u : Inputs) : (ws s u)[0]! = false := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 0 < 1024; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 0 < 768; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 0 < 512; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 0 < 256; decide)]
  rfl
theorem seed1 (s : State) (u : Inputs) : (ws s u)[1]! = true := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 1 < 1024; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 1 < 768; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 1 < 512; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 1 < 256; decide)]
  rfl
theorem seed457 (s : State) (u : Inputs) : (ws s u)[457]! = s.regs.getLsbD 19 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 457 < 1024; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 457 < 768; decide)]
  rw [leftRead _ _ _ (by (try simp only [Array.size_append]); change 457 < 512; decide)]
  rw [rightRead _ _ _ 256 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 457-256 < 256; decide)]
  rfl
theorem seed1174 (s : State) (u : Inputs) : (ws s u)[1174]! = s.regs.getLsbD 736 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1174-1024 < 166; decide)]
  rfl
theorem seed1175 (s : State) (u : Inputs) : (ws s u)[1175]! = s.regs.getLsbD 737 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1175-1024 < 166; decide)]
  rfl
theorem seed1176 (s : State) (u : Inputs) : (ws s u)[1176]! = s.regs.getLsbD 738 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1176-1024 < 166; decide)]
  rfl
theorem seed1177 (s : State) (u : Inputs) : (ws s u)[1177]! = s.regs.getLsbD 739 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1177-1024 < 166; decide)]
  rfl
theorem seed1178 (s : State) (u : Inputs) : (ws s u)[1178]! = s.regs.getLsbD 740 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1178-1024 < 166; decide)]
  rfl
theorem seed1179 (s : State) (u : Inputs) : (ws s u)[1179]! = s.regs.getLsbD 741 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1179-1024 < 166; decide)]
  rfl
theorem seed1180 (s : State) (u : Inputs) : (ws s u)[1180]! = s.regs.getLsbD 742 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1180-1024 < 166; decide)]
  rfl
theorem seed1181 (s : State) (u : Inputs) : (ws s u)[1181]! = s.regs.getLsbD 743 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1181-1024 < 166; decide)]
  rfl
theorem seed1182 (s : State) (u : Inputs) : (ws s u)[1182]! = s.regs.getLsbD 744 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1182-1024 < 166; decide)]
  rfl
theorem seed1183 (s : State) (u : Inputs) : (ws s u)[1183]! = s.regs.getLsbD 745 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1183-1024 < 166; decide)]
  rfl
theorem seed1184 (s : State) (u : Inputs) : (ws s u)[1184]! = s.regs.getLsbD 746 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1184-1024 < 166; decide)]
  rfl
theorem seed1185 (s : State) (u : Inputs) : (ws s u)[1185]! = s.regs.getLsbD 747 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1185-1024 < 166; decide)]
  rfl
theorem seed1186 (s : State) (u : Inputs) : (ws s u)[1186]! = s.regs.getLsbD 748 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1186-1024 < 166; decide)]
  rfl
theorem seed1187 (s : State) (u : Inputs) : (ws s u)[1187]! = s.regs.getLsbD 749 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1187-1024 < 166; decide)]
  rfl
theorem seed1188 (s : State) (u : Inputs) : (ws s u)[1188]! = s.regs.getLsbD 750 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1188-1024 < 166; decide)]
  rfl
theorem seed1189 (s : State) (u : Inputs) : (ws s u)[1189]! = s.regs.getLsbD 751 := by
  rw [atSeed s u _ (by decide)]
  unfold seed
  rw [rightRead _ _ _ 1024 (by (try simp only [Array.size_append]); rfl) (by decide) (by change 1189-1024 < 166; decide)]
  rfl
end PTWProjection
