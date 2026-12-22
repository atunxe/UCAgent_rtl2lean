import Verification
namespace Cases
open Model
def idle : Inputs := default
def rst := { idle with reset := 1 }
def wr := { idle with
  io_w_valid := 1, io_w_bits_data_s1_valididx_0 := 1,
  io_w_bits_data_s1_entry_v := 1, io_w_bits_data_s1_entry_perm_r := 1,
  io_w_bits_data_s1_entry_ppn := 0x2468, io_w_bits_data_s1_ppn_low_0 := 5,
  io_w_bits_data_s1_entry_pbmt := 2, io_w_bits_data_s1_pteidx_0 := 1 }
def rd := { idle with io_r_req_0_valid := 1 }
def other := { wr with io_w_bits_data_s1_entry_tag := 1 }
def alt := { rd with io_r_req_0_bits_vpn := 8 }
def flush := { idle with io_sfence_valid := 1, io_sfence_bits_rs1 := 1 }
def hv := { flush with io_sfence_bits_hv := 1, io_sfence_bits_rs2 := 1 }
def hg := { flush with io_sfence_bits_hg := 1, io_sfence_bits_rs2 := 1 }
def resp (xs : List Inputs) : Outputs :=
  let s := xs.foldl (fun s i => (step s i).1) (initialState 0)
  (settle s idle).2
def hit (xs : List Inputs) := (resp (rst :: idle :: xs)).io_r_resp_0_bits_hit
def virt (f : Inputs) := hit [{ wr with io_w_bits_data_s2xlate := 1 }, f,
  { rd with io_r_req_0_bits_s2xlate := 1 }]
end Cases
open Cases
namespace RTL2LeanGoals
/-- [FG-API/FC-INPUT-CONTRACT/CK-API-INPUT] Duplicate refills outside single-hit contract merge page bits. -/
def goal_duplicate : Prop :=
  (resp [rst,idle,wr,idle,{wr with io_w_bits_data_s1_ppn_low_0 := 2},rd]).io_r_resp_0_bits_ppn_0 = 0x12347
/-- [FG-CORE/FC-LOOKUP/CK-LOOKUP-HIT] Ordinary page positive and negative keys. -/
def goal_lookup : Prop := hit [wr,rd] = 1 ∧ hit [wr,alt] = 0
/-- [FG-CORE/FC-LOOKUP/CK-RESP-PAYLOAD] Selected translation attributes and page number. -/
def goal_payload : Prop :=
  let o := resp [rst,idle,wr,rd]
  o.io_r_resp_0_bits_ppn_0 = 0x12345 ∧ o.io_r_resp_0_bits_perm_0_r = 1 ∧
  o.io_r_resp_0_bits_perm_0_v = 1 ∧ o.io_r_resp_0_bits_pbmt_0 = 2 ∧ o.io_r_resp_0_bits_s2xlate_0 = 0
/-- [FG-CORE/FC-CORE/CK-REFILL-WRITE] Next request sees second key. -/
def goal_write : Prop := hit [other,alt] = 1
/-- [FG-CORE/FC-CORE/CK-REPLACE-PLRU] Delayed touch observable via first key. -/
def goal_delay : Prop := hit [wr,other,rd] = 0 ∧ hit [wr,idle,other,rd] = 1
/-- [FG-CORE/FC-CORE/CK-COVER-BOUNDARY] Same-way read masked, new key visible. -/
def goal_collision : Prop := hit [wr,{other with io_r_req_0_valid := 1}] = 0 ∧
  hit [wr,{other with io_r_req_0_valid := 1},alt] = 1
/-- [FG-RECOVERY/FC-RECOVERY/CK-SFENCE] Selective ASID invalidation. -/
def goal_sfence : Prop := hit [wr,flush,rd] = 0 ∧ hit [wr,{flush with io_sfence_bits_id := 1},rd] = 1
/-- [FG-RECOVERY/FC-RECOVERY/CK-HFENCE] Virtual entry flush and ordinary entry retention. -/
def goal_hfence : Prop := virt idle = 1 ∧ virt hv = 0 ∧ virt hg = 0 ∧
  hit [wr,hv,rd] = 1 ∧ hit [wr,hg,rd] = 1
/-- [FG-RECOVERY/FC-RESET/CK-RESET] First query after reset cannot hit stale translation. -/
def goal_reset : Prop := hit [wr,rd,rst,rst,rd] = 0 ∧ hit [wr,rd,rst,idle,rd] = 0
/-- [FG-RECOVERY/FC-RESET/CK-RESET] Idle reset retains prior response; reset with active query misses. -/
def goal_idle : Prop := hit [wr,rd,rst,rst] = 1 ∧ hit [wr,rd,{rst with io_r_req_0_valid := 1}] = 0
/-- [FG-RECOVERY/FC-RECOVERY/CK-SFENCE] Concurrent read and fence, next read, delayed flush and reset priority. -/
def goal_overlap : Prop :=
  hit [wr,{flush with io_r_req_0_valid := 1}] = 1 ∧
  hit [wr,{flush with io_r_req_0_valid := 1},rd] = 0 ∧
  hit [wr,rd,idle,flush,rd] = 0 ∧ hit [{wr with reset := 1, io_sfence_valid := 1},rd] = 0
end RTL2LeanGoals
