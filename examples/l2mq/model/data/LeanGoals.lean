import Verification
namespace Score
open Model
abbrev Item := BitVec 38 × BitVec 2 × BitVec 2 × BitVec 1
def item (i : Inputs) : Item := (i.io_in_bits_req_info_vpn,i.io_in_bits_req_info_s2xlate,i.io_in_bits_req_info_source,i.io_in_bits_isLLptw)
def matchesHead (o : Outputs) (q : List Item) : Bool :=
  match q with
  | [] => o.io_out_valid == 0
  | x::_ => o.io_out_valid == 1 && o.io_out_bits_hptwId == 0 && o.io_out_bits_isHptwReq == 0 &&
    (o.io_out_bits_req_info_vpn,o.io_out_bits_req_info_s2xlate,o.io_out_bits_req_info_source,o.io_out_bits_isLLptw) == x
def flushed (i : Inputs) : Bool := i.io_sfence_valid == 1 || i.io_csr_satp_changed == 1 ||
  i.io_csr_vsatp_changed == 1 || i.io_csr_hgatp_changed == 1 || i.io_csr_priv_virt_changed == 1
def check (s : State) (q : List Item) : List Inputs → Bool
  | [] => true
  | i::xs =>
    let (t,f) := step s i
    let before := if i.reset == 1 then [] else q
    let space := decide (before.length < 40)
    let rest := if i.io_out_ready == 1 then before.drop 1 else before
    let after := if i.reset == 1 || flushed i then [] else
      if space && i.io_in_valid == 1 then rest ++ [item i] else rest
    (f.outputs.io_in_ready == 1) == space && matchesHead f.outputs before && check t after xs
def drive (n : Nat) (push pop : BitVec 1) (mask : Nat := 0) (rst : BitVec 1 := 0) : Inputs :=
  ⟨BitVec.ofNat 1 (mask/8), BitVec.ofNat 1 (mask/16), BitVec.ofNat 1 (mask/2), BitVec.ofNat 1 (mask/4),
   BitVec.ofNat 1 n, BitVec.ofNat 2 (n/2), BitVec.ofNat 2 (n/8),
   BitVec.ofNat 38 (if n < 32 then 0 else if n < 64 then 2^38-1 else n*3571),
   push,pop,BitVec.ofNat 1 mask,BitVec.ofNat 47 (n*101),rst⟩
def start := drive 0 0 0 0 1
def drain := drive 0 0 1
def fill (k : Nat) := (List.range k).map fun j => drive (j+64) 1 0
def run (xs : List Inputs) := check (initialState 0) [] (start :: xs ++ List.replicate 41 drain) &&
  check (initialState (-1)) [] (start :: xs ++ List.replicate 41 drain)
def corners := (List.range 64).map fun n => drive n 1 1
def mixed := (List.range 400).map fun n =>
  let r := (1103515245*(n+71)+12345) % 2147483648
  drive (n+100) (BitVec.ofNat 1 (r/32768)) (BitVec.ofNat 1 (r/65536))
def recover (mask k : Nat) := fill k ++ [drive 501 1 1 mask, drive 501 1 0, drain, drain,
  drive 502 1 0, drive 503 1 1 mask 1, drive 504 1 0, drain, drain]
end Score
namespace RTL2LeanGoals
/-- [FG-CORE/FC-PAYLOAD/CK-EGRESS-PAYLOAD] CASE-PAYLOAD: all 64 field corners at both initial patterns, with drain. -/
def goal_corners : Prop := Score.run Score.corners = true
/-- [FG-CORE/FC-BEHAVIOR/CK-ENQ-STORE] Directed fill lengths 1 through 40 and complete ordered drain at both initial patterns. -/
def goal_fills : Prop := (List.range 40).all (fun j => Score.run (Score.fill (j+1))) = true
/-- [FG-CORE/FC-BEHAVIOR/CK-FIFO-ORDER] Fixed mixed stream plus continued full stall and wrap with independent data scoreboard. -/
def goal_mixed : Prop := Score.run (Score.fill 40 ++ [Score.drive 104 1 0, Score.drive 104 1 1, Score.drive 104 1 1] ++ List.replicate 10 Score.drain ++ Score.mixed) = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH] Directed recovery for 31 masks including simultaneous traffic and reset overlaps at four occupancies. -/
def goal_masks : Prop := (List.range 31).all (fun j => [0,1,39,40].all (fun k => Score.run (Score.recover (j+1) k))) = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-RESET] Directed nonempty reset and first new transaction at every fill depth. -/
def goal_restart : Prop := (List.range 40).all (fun j => Score.run (Score.fill (j+1) ++ [Score.start,Score.drive 700 1 0,Score.drain])) = true
/-- [FG-CORE/FC-PAYLOAD/CK-EGRESS-PAYLOAD] Arbitrary reset-started finite histories: exact queue presentation, data, cancellation and capacity. -/
def goal_all_histories : Prop := ∀ s i xs, Model.init s → i.reset = 1 → Score.check s [] (i::xs) = true
end RTL2LeanGoals
