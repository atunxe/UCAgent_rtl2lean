import Verification
open Model
namespace RTL2LeanGoals
/-- [FG-CORE/FC-LOOKUP/CK-PREFAULT] Classify full virtual address by signed canonicality or unsigned guest/physical range. -/
def goal_range : Prop := ∀ i : Inputs,
  let o := (step (initialState 0) i).2.outputs
  let a := i.io_req_bits_fullva
  let v := i.io_csr_priv_virt == 1
  let m := if v then i.io_csr_vsatp_mode else i.io_csr_satp_mode
  let h := if v then i.io_csr_hgatp_mode else 0
  let en := i.io_csr_priv_imode != 3 && (m == 8 || m == 9 || h == 8 || h == 9)
  let valid := i.io_req_valid == 1
  let pf := valid && en && ((m == 8 && (a.setWidth 39).signExtend 64 != a) || (m == 9 && (a.setWidth 48).signExtend 64 != a))
  let gp := valid && en && m == 0 && ((h == 8 && a >= 0x20000000000) || (h == 9 && a >= 0x4000000000000))
  let af := valid && !en && a >= 0x1000000000000
  o.io_resp_preFault_pf = BitVec.ofBool pf ∧ o.io_resp_preFault_gpf = BitVec.ofBool gp ∧ o.io_resp_preFault_af = BitVec.ofBool af
end RTL2LeanGoals
