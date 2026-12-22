import Verification
open Model
namespace Cases
def idle : Inputs := { (default : Inputs) with io_ptw_req_0_ready := 1, io_csr_priv_imode := 1 }
def host : Inputs := { idle with io_csr_satp_mode := 8 }
def guest (m h : BitVec 4) : Inputs := { idle with io_csr_priv_virt := 1, io_csr_vsatp_mode := m, io_csr_hgatp_mode := h }
def req (i : Inputs) (a : BitVec 64 := 0x805a) : Inputs :=
  { i with io_requestor_0_req_valid := 1, io_requestor_0_req_bits_fullva := a, io_requestor_0_req_bits_vaddr := a.setWidth 50 }
def answer (i : Inputs) (s : BitVec 2 := 0) : Inputs :=
  { i with
    io_ptw_resp_valid := 1, io_ptw_resp_bits_s2xlate := s,
    io_ptw_resp_bits_s1_entry_tag := 1, io_ptw_resp_bits_s1_pteidx_0 := 1,
    io_ptw_resp_bits_s1_valididx_0 := 1, io_ptw_resp_bits_s1_entry_ppn := 6,
    io_ptw_resp_bits_s1_ppn_low_0 := 3, io_ptw_resp_bits_s1_entry_perm_x := 1,
    io_ptw_resp_bits_s1_entry_perm_a := 1, io_ptw_resp_bits_s1_entry_v := 1,
    io_ptw_resp_bits_s1_entry_pbmt := 1, io_ptw_resp_bits_s2_entry_perm_a := 1,
    io_ptw_resp_bits_s2_entry_perm_x := 1, io_ptw_resp_bits_s2_entry_ppn := 0x88,
    io_ptw_resp_bits_s2_entry_tag := if s == 2 then 8 else 0x33, io_ptw_resp_bits_s2_entry_pbmt := 2 }
def run (i : Inputs) (xs : List Inputs) : List Outputs :=
  ((runPrefix (initialState 0) ({i with reset := 1} :: i :: i :: xs)).drop 3).map Frame.outputs
def miss (o : Outputs) := o.io_requestor_0_resp_bits_miss == 1
def walk (o : Outputs) := o.io_ptw_req_0_valid == 1
def pa (o : Outputs) := o.io_requestor_0_resp_bits_paddr_0
def gp (o : Outputs) := o.io_requestor_0_resp_bits_gpaddr_0
def pb (o : Outputs) := o.io_requestor_0_resp_bits_pbmt_0
def faults (o : Outputs) := o.io_requestor_0_resp_bits_excp_0_af_instr ++ o.io_requestor_0_resp_bits_excp_0_gpf_instr ++ o.io_requestor_0_resp_bits_excp_0_pf_instr
def hit (o : Outputs) := !miss o && pa o == 0x3305a && pb o == 1 && !walk o
def cold (o : Outputs) := miss o && walk o && o.io_ptw_req_0_bits_vpn == 8
def r := req host
def a := answer r
def cancel := { r with io_flushPipe_0 := 1 }
def fence := { host with io_sfence_valid := 1, io_sfence_bits_rs1 := 1, io_sfence_bits_rs2 := 1 }
def conflict (f : Inputs) :=
  let t := run host [req f, host, a, r, r, host]
  cold t[1]! && hit t[3]! && cold t[4]! && cold t[5]!
def normal (n : Nat) :=
  let t := run host ([r] ++ List.replicate n r ++ [a,r,host])
  ((t.drop 1).take n).all cold && miss t[n+1]! && !walk t[n+1]! && hit t[n+2]! && hit t[n+3]!
def pre (i : Inputs) (x : BitVec 64) (e : BitVec 3) :=
  let o := (run i [req i x, i])[1]!
  faults o == e && !miss o && o.io_requestor_0_resp_bits_isForVSnonLeafPTE == 0 && gp o == (x.setWidth 51).setWidth 64
def mode (i : Inputs) (s : BitVec 2) :=
  let o := (run i [req i,i])[1]!
  cold o && o.io_ptw_req_0_bits_s2xlate == s
def perm (x : Inputs) (e : BitVec 3) (flag : BitVec 1) :=
  let t := run host [r,host,x,r,host]
  [t[3]!,t[4]!].all fun o => faults o == e && o.io_requestor_0_resp_bits_isForVSnonLeafPTE == flag && !miss o
def page (k : Nat) := req host (BitVec.ofNat 64 ((k+1)*32768+90))
def fill (k : Nat) := [page k, host, {answer (page k) with io_ptw_resp_bits_s1_entry_tag := BitVec.ofNat 35 (k+1), io_ptw_resp_bits_s1_entry_ppn := BitVec.ofNat 41 (k+6)}, host]
def capacity :=
  let keys := List.range 64
  let t := run host (keys.flatMap fill ++ keys.map page ++ [host])
  let results := t.drop 257
  (keys.all fun k => miss t[4*k+1]! && walk t[4*k+1]! && !miss t[4*k+3]!) &&
    (results.filter fun o => !miss o).length == 48 &&
    keys.all fun k => if miss results[k]! then walk results[k]! else pa results[k]! == BitVec.ofNat 48 ((k+6)*32768+0x305a)
def virtualFence (hg rs2 : BitVec 1) (id : BitVec 16) (evict : Bool) :=
  let g := guest 8 8
  let q := req g
  let f := {g with io_sfence_valid := 1, io_sfence_bits_hg := hg, io_sfence_bits_hv := ~~~hg, io_sfence_bits_rs1 := 1, io_sfence_bits_rs2 := rs2, io_sfence_bits_id := id}
  let t := run g [q,g,answer q 3,q,f,g,g,q,g]
  cold t[1]! && !miss t[4]! && pa t[4]! == 0x8805a &&
    (if evict then cold t[8]! else !miss t[8]! && pa t[8]! == 0x8805a)
end Cases
open Cases
namespace RTL2LeanGoals
/-- [FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT] Directed host 4K cold, refill, indexed hit, invalid sibling and tag miss. -/
def goal_lookup : Prop :=
  (let t := run host [r,host,a,r,req host 0x905a,req host 0x1005a,host]
   cold t[1]! && hit t[4]! && miss t[5]! && miss t[6]!) = true
/-- [FG-CORE/FC-LOOKUP/CK-PREFAULT] Directed next-cycle PF, GPF, AF priority and legal boundary. -/
def goal_priority : Prop :=
  (pre host 0x4000000000 1 && pre {host with io_csr_satp_mode := 9} 0x800000000000 1 &&
   pre (guest 8 9) 0x4000000000 1 && pre (guest 0 8) 0x20000000000 2 &&
   pre (guest 0 9) 0x4000000000000 2 && pre idle 0x1000000000000 4 &&
   miss (run host [req host 0x3fffffffff,host])[1]!) = true
/-- [FG-CORE/FC-LOOKUP/CK-RESP-STEER] Directed bare back-to-back addresses, guest-only translation, page offset and PBMT. -/
def goal_steer : Prop :=
  (let b := run idle [req idle 0xf123456789ab,req idle 0xa12,idle]
   let g := guest 0 8
   let t := run g [req g,g,answer (req g) 2,req g,g]
   pa b[1]! == 0xf123456789ab && pa b[2]! == 0xa12 && !miss b[1]! && pb b[1]! == 0 &&
   cold t[1]! && [t[3]!,t[4]!].all fun o => !miss o && pa o == 0x8805a && gp o == 0x805a && pb o == 2) = true
/-- [FG-CORE/FC-FAULT/CK-FAULT] Directed leaf, U page, no accessed bit, AF, fake and nonleaf at bypass and storage. -/
def goal_permissions : Prop :=
  (perm a 0 0 && perm {a with io_ptw_resp_bits_s1_entry_perm_u := 1} 1 0 &&
   perm {a with io_ptw_resp_bits_s1_entry_perm_a := 0} 1 0 && perm {a with io_ptw_resp_bits_s1_af := 1} 4 0 &&
   perm {a with io_ptw_resp_bits_s1_entry_v := 0} 0 1 && perm {a with io_ptw_resp_bits_s1_entry_perm_x := 0} 0 1) = true
/-- [FG-CORE/FC-PTW/CK-PTW-BYPASS] Directed registered bypass, stored address and suppressed-write expiry. -/
def goal_bypass : Prop := (normal 1 && conflict fence) = true
/-- [FG-CORE/FC-REFILL/CK-REFILL-SFENCE] Directed host global invalidate after hit and two-cycle delayed CSR/fence write collisions. -/
def goal_invalidate : Prop :=
  (let t := run host [r,host,a,r,fence,host,host,r,host]
   hit t[4]! && cold t[8]! && conflict fence && conflict {host with io_csr_satp_changed := 1} &&
   conflict {host with io_csr_vsatp_changed := 1} && conflict {host with io_csr_hgatp_changed := 1} &&
   conflict {host with io_csr_priv_virt_changed := 1}) = true
/-- [FG-CORE/FC-REFILL/CK-GPA] Directed two-stage leaf GPF, stored hit requesting GPA and matching getGpa return. -/
def goal_gpa : Prop :=
  (let g := guest 8 8
   let q := req g
   let x := {answer q 3 with io_ptw_resp_bits_s2_gpf := 1}
   let t := run g [q,g,x,g,q,g,g,{x with io_ptw_resp_bits_getGpa := 1},q,g]
   cold t[1]! && faults t[3]! == 2 && gp t[3]! == 0x3305a && walk t[5]! && t[5]!.io_ptw_req_0_bits_getGpa == 1 &&
   !miss t[9]! && faults t[9]! == 2 && gp t[9]! == 0x3305a) = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-RECOVERY] Directed idle, simultaneous cancellation, preserved entry, reset interruption and first fresh walk. -/
def goal_recover : Prop :=
  (let t := run host [cancel,host,r,host,a,cancel,r,r,{host with reset := 1},host,r,host]
   !walk t[0]! && !walk t[1]! && cold t[3]! && !walk t[6]! && hit t[7]! && !walk t[9]! && cold t[11]!) = true
/-- [FG-CORE/FC-LOOKUP/CK-COVER-CONFIG] Concrete accepted requests for 2 host, 2 VS, 2 G and 4 combined modes. -/
def goal_modes : Prop :=
  ([8,9].all fun m => mode {host with io_csr_satp_mode := m} 0 && mode (guest m 0) 1 && mode (guest 0 m) 2 &&
    [8,9].all fun h => mode (guest m h) 3) = true
/-- [FG-CORE/FC-PTW/CK-COVER-BOUNDARY] Directed repeated misses with 1, 2, 5 cycle PTW delays and simultaneous flush. -/
def goal_wait : Prop :=
  (normal 1 && normal 2 && normal 5 && !walk (run host [cancel,host])[1]!) = true
/-- [FG-CORE/FC-PTW/CK-COVER-BOUNDARY] Directed 64 distinct cold refills, then 48 distinct resident translations with individual PPN comparison. -/
def goal_capacity : Prop := capacity = true
/-- [FG-CORE/FC-REFILL/CK-REFILL-SFENCE] Directed non-global combined translation: VMID and ASID match, mismatch and wildcard. -/
def goal_virtual : Prop :=
  (virtualFence 1 1 0 true && virtualFence 1 0 0 true && virtualFence 1 0 1 false &&
   virtualFence 0 1 0 true && virtualFence 0 0 0 true && virtualFence 0 0 1 false) = true
end RTL2LeanGoals
