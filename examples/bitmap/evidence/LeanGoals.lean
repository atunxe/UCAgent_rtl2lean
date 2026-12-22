import Verification
open Model
namespace BitmapChecks
def trace (us : List Inputs) := (runPrefix (initialState 0) us).map Frame.outputs
def check_cfg_bma_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_mem_req_mask_0 := 1, io_mem_req_mask_1 := 1, io_mem_req_mask_2 := 1, io_mem_req_mask_3 := 1, io_mem_req_mask_4 := 1, io_mem_req_mask_5 := 1, io_mem_req_mask_6 := 1, io_mem_req_mask_7 := 1, io_csr_mbmc_BMA := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 1 }]
  os[3]!.io_pmp_req_bits_addr == 80 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 1 &&
  os[7]!.io_mem_req_bits_addr == 80
def check_cfg_bma_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_mem_req_mask_0 := 1, io_mem_req_mask_1 := 1, io_mem_req_mask_2 := 1, io_mem_req_mask_3 := 1, io_mem_req_mask_4 := 1, io_mem_req_mask_5 := 1, io_mem_req_mask_6 := 1, io_mem_req_mask_7 := 1, io_csr_mbmc_BMA := 83 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 83 }]
  os[3]!.io_pmp_req_bits_addr == 5328 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 1 &&
  os[7]!.io_mem_req_bits_addr == 5328
def check_cfg_bma_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    default,
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 5 }]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_addr == 16 &&
  os[7]!.io_mem_req_valid == 1 &&
  os[7]!.io_mem_req_bits_addr == 336
def cases_cfg_bma := [check_cfg_bma_0, check_cfg_bma_1, check_cfg_bma_2]
def check_pmp_fault_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_pmp_resp_ld := 1, io_pmp_resp_mmio := 0 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[3]!.io_pmp_req_bits_addr == 16 &&
  os[4]!.io_resp_valid == 1 &&
  os[4]!.io_resp_bits_id == 2 &&
  os[4]!.io_resp_bits_cf == 1 &&
  os[4]!.io_refill_valid == 1 &&
  os[4]!.io_resp_bits_cfs_0 == 1 &&
  os[4]!.io_resp_bits_cfs_1 == 1 &&
  os[4]!.io_resp_bits_cfs_2 == 1 &&
  os[4]!.io_resp_bits_cfs_3 == 1 &&
  os[4]!.io_resp_bits_cfs_4 == 1 &&
  os[4]!.io_resp_bits_cfs_5 == 1 &&
  os[4]!.io_resp_bits_cfs_6 == 1 &&
  os[4]!.io_resp_bits_cfs_7 == 1 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_mem_req_valid == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0
def check_pmp_fault_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_pmp_resp_ld := 0, io_pmp_resp_mmio := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[3]!.io_pmp_req_bits_addr == 16 &&
  os[4]!.io_resp_valid == 1 &&
  os[4]!.io_resp_bits_id == 2 &&
  os[4]!.io_resp_bits_cf == 1 &&
  os[4]!.io_refill_valid == 1 &&
  os[4]!.io_resp_bits_cfs_0 == 1 &&
  os[4]!.io_resp_bits_cfs_1 == 1 &&
  os[4]!.io_resp_bits_cfs_2 == 1 &&
  os[4]!.io_resp_bits_cfs_3 == 1 &&
  os[4]!.io_resp_bits_cfs_4 == 1 &&
  os[4]!.io_resp_bits_cfs_5 == 1 &&
  os[4]!.io_resp_bits_cfs_6 == 1 &&
  os[4]!.io_resp_bits_cfs_7 == 1 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_mem_req_valid == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0
def check_pmp_fault_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_pmp_resp_ld := 1, io_pmp_resp_mmio := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[3]!.io_pmp_req_bits_addr == 16 &&
  os[4]!.io_resp_valid == 1 &&
  os[4]!.io_resp_bits_id == 2 &&
  os[4]!.io_resp_bits_cf == 1 &&
  os[4]!.io_refill_valid == 1 &&
  os[4]!.io_resp_bits_cfs_0 == 1 &&
  os[4]!.io_resp_bits_cfs_1 == 1 &&
  os[4]!.io_resp_bits_cfs_2 == 1 &&
  os[4]!.io_resp_bits_cfs_3 == 1 &&
  os[4]!.io_resp_bits_cfs_4 == 1 &&
  os[4]!.io_resp_bits_cfs_5 == 1 &&
  os[4]!.io_resp_bits_cfs_6 == 1 &&
  os[4]!.io_resp_bits_cfs_7 == 1 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_mem_req_valid == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0
def check_pmp_fault_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 66, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_pmp_resp_ld := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_cache_resp_ready == 1 &&
  os[7]!.io_resp_valid == 1 &&
  os[7]!.io_resp_bits_id == 3 &&
  os[7]!.io_resp_bits_cf == 1 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_resp_bits_cfs_0 == 0 &&
  os[7]!.io_resp_bits_cfs_1 == 0 &&
  os[7]!.io_resp_bits_cfs_2 == 0 &&
  os[7]!.io_resp_bits_cfs_3 == 0 &&
  os[7]!.io_resp_bits_cfs_4 == 0 &&
  os[7]!.io_resp_bits_cfs_5 == 1 &&
  os[7]!.io_resp_bits_cfs_6 == 0 &&
  os[7]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 6 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 1 &&
  os[8]!.io_resp_bits_cfs_1 == 1 &&
  os[8]!.io_resp_bits_cfs_2 == 1 &&
  os[8]!.io_resp_bits_cfs_3 == 1 &&
  os[8]!.io_resp_bits_cfs_4 == 1 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 1 &&
  os[8]!.io_resp_bits_cfs_7 == 1 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def cases_pmp_fault := [check_pmp_fault_0, check_pmp_fault_1, check_pmp_fault_2, check_pmp_fault_3]
def check_req_ready_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 320, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 384, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 448, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 512, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 }]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_req_ready == 1 &&
  os[4]!.io_req_ready == 1 &&
  os[5]!.io_req_ready == 1 &&
  os[6]!.io_req_ready == 1 &&
  os[7]!.io_req_ready == 1 &&
  os[8]!.io_req_ready == 1 &&
  os[9]!.io_req_ready == 1 &&
  os[10]!.io_req_ready == 0
def cases_req_ready := [check_req_ready_0]
def check_req_accept_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471857112 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774856949 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 1 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 1, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471857112 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774856955 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 1, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471857104 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774856875 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 1, io_req_bits_n := 1, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471857104 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774856875 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 2, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471825488 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774603947 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 2, io_req_bits_n := 1, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7471825488 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59774603947 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 3, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7465861712 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59726893739 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_req_accept_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 59774856949, io_req_bits_vpn := 4779, io_req_bits_level := 3, io_req_bits_n := 1, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[2]!.io_req_ready == 1 &&
  os[3]!.io_pmp_req_bits_addr == 7465861712 &&
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_order == 0 &&
  os[4]!.io_cache_req_bits_tag == 59726893739 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 4 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def cases_req_accept := [check_req_accept_0, check_req_accept_1, check_req_accept_2, check_req_accept_3, check_req_accept_4, check_req_accept_5, check_req_accept_6, check_req_accept_7]
def check_cache_hit_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 65, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 130, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 195, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 260, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 390, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 455, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 7, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 6, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 5, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 4, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 3, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 2, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 1, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[10]!.io_cache_req_valid == 1 &&
  os[10]!.io_cache_req_bits_order == 0 &&
  os[10]!.io_cache_req_bits_tag == 0 &&
  os[11]!.io_cache_req_valid == 1 &&
  os[11]!.io_cache_req_bits_order == 1 &&
  os[11]!.io_cache_req_bits_tag == 65 &&
  os[12]!.io_cache_req_valid == 1 &&
  os[12]!.io_cache_req_bits_order == 2 &&
  os[12]!.io_cache_req_bits_tag == 130 &&
  os[13]!.io_cache_req_valid == 1 &&
  os[13]!.io_cache_req_bits_order == 3 &&
  os[13]!.io_cache_req_bits_tag == 195 &&
  os[14]!.io_cache_req_valid == 1 &&
  os[14]!.io_cache_req_bits_order == 4 &&
  os[14]!.io_cache_req_bits_tag == 260 &&
  os[15]!.io_cache_req_valid == 1 &&
  os[15]!.io_cache_req_bits_order == 5 &&
  os[15]!.io_cache_req_bits_tag == 325 &&
  os[16]!.io_cache_req_valid == 1 &&
  os[16]!.io_cache_req_bits_order == 6 &&
  os[16]!.io_cache_req_bits_tag == 390 &&
  os[17]!.io_cache_req_valid == 1 &&
  os[17]!.io_cache_req_bits_order == 7 &&
  os[17]!.io_cache_req_bits_tag == 455 &&
  os[18]!.io_cache_resp_ready == 1 &&
  os[19]!.io_cache_resp_ready == 1 &&
  os[20]!.io_cache_resp_ready == 1 &&
  os[21]!.io_cache_resp_ready == 1 &&
  os[22]!.io_cache_resp_ready == 1 &&
  os[23]!.io_cache_resp_ready == 1 &&
  os[24]!.io_cache_resp_ready == 1 &&
  os[25]!.io_cache_resp_ready == 1 &&
  os[26]!.io_resp_valid == 1 &&
  os[26]!.io_resp_bits_id == 0 &&
  os[26]!.io_resp_bits_cf == 0 &&
  os[26]!.io_refill_valid == 0 &&
  os[26]!.io_resp_bits_cfs_0 == 0 &&
  os[26]!.io_resp_bits_cfs_1 == 0 &&
  os[26]!.io_resp_bits_cfs_2 == 0 &&
  os[26]!.io_resp_bits_cfs_3 == 0 &&
  os[26]!.io_resp_bits_cfs_4 == 0 &&
  os[26]!.io_resp_bits_cfs_5 == 1 &&
  os[26]!.io_resp_bits_cfs_6 == 0 &&
  os[26]!.io_resp_bits_cfs_7 == 0 &&
  os[27]!.io_resp_valid == 1 &&
  os[27]!.io_resp_bits_id == 1 &&
  os[27]!.io_resp_bits_cf == 0 &&
  os[27]!.io_refill_valid == 0 &&
  os[27]!.io_resp_bits_cfs_0 == 0 &&
  os[27]!.io_resp_bits_cfs_1 == 0 &&
  os[27]!.io_resp_bits_cfs_2 == 0 &&
  os[27]!.io_resp_bits_cfs_3 == 0 &&
  os[27]!.io_resp_bits_cfs_4 == 0 &&
  os[27]!.io_resp_bits_cfs_5 == 1 &&
  os[27]!.io_resp_bits_cfs_6 == 0 &&
  os[27]!.io_resp_bits_cfs_7 == 0 &&
  os[28]!.io_resp_valid == 1 &&
  os[28]!.io_resp_bits_id == 2 &&
  os[28]!.io_resp_bits_cf == 0 &&
  os[28]!.io_refill_valid == 0 &&
  os[28]!.io_resp_bits_cfs_0 == 0 &&
  os[28]!.io_resp_bits_cfs_1 == 0 &&
  os[28]!.io_resp_bits_cfs_2 == 0 &&
  os[28]!.io_resp_bits_cfs_3 == 0 &&
  os[28]!.io_resp_bits_cfs_4 == 0 &&
  os[28]!.io_resp_bits_cfs_5 == 1 &&
  os[28]!.io_resp_bits_cfs_6 == 0 &&
  os[28]!.io_resp_bits_cfs_7 == 0 &&
  os[29]!.io_resp_valid == 1 &&
  os[29]!.io_resp_bits_id == 3 &&
  os[29]!.io_resp_bits_cf == 0 &&
  os[29]!.io_refill_valid == 0 &&
  os[29]!.io_resp_bits_cfs_0 == 0 &&
  os[29]!.io_resp_bits_cfs_1 == 0 &&
  os[29]!.io_resp_bits_cfs_2 == 0 &&
  os[29]!.io_resp_bits_cfs_3 == 0 &&
  os[29]!.io_resp_bits_cfs_4 == 0 &&
  os[29]!.io_resp_bits_cfs_5 == 1 &&
  os[29]!.io_resp_bits_cfs_6 == 0 &&
  os[29]!.io_resp_bits_cfs_7 == 0 &&
  os[30]!.io_resp_valid == 1 &&
  os[30]!.io_resp_bits_id == 4 &&
  os[30]!.io_resp_bits_cf == 0 &&
  os[30]!.io_refill_valid == 0 &&
  os[30]!.io_resp_bits_cfs_0 == 0 &&
  os[30]!.io_resp_bits_cfs_1 == 0 &&
  os[30]!.io_resp_bits_cfs_2 == 0 &&
  os[30]!.io_resp_bits_cfs_3 == 0 &&
  os[30]!.io_resp_bits_cfs_4 == 0 &&
  os[30]!.io_resp_bits_cfs_5 == 1 &&
  os[30]!.io_resp_bits_cfs_6 == 0 &&
  os[30]!.io_resp_bits_cfs_7 == 0 &&
  os[31]!.io_resp_valid == 1 &&
  os[31]!.io_resp_bits_id == 5 &&
  os[31]!.io_resp_bits_cf == 1 &&
  os[31]!.io_refill_valid == 0 &&
  os[31]!.io_resp_bits_cfs_0 == 0 &&
  os[31]!.io_resp_bits_cfs_1 == 0 &&
  os[31]!.io_resp_bits_cfs_2 == 0 &&
  os[31]!.io_resp_bits_cfs_3 == 0 &&
  os[31]!.io_resp_bits_cfs_4 == 0 &&
  os[31]!.io_resp_bits_cfs_5 == 1 &&
  os[31]!.io_resp_bits_cfs_6 == 0 &&
  os[31]!.io_resp_bits_cfs_7 == 0 &&
  os[32]!.io_resp_valid == 1 &&
  os[32]!.io_resp_bits_id == 6 &&
  os[32]!.io_resp_bits_cf == 0 &&
  os[32]!.io_refill_valid == 0 &&
  os[32]!.io_resp_bits_cfs_0 == 0 &&
  os[32]!.io_resp_bits_cfs_1 == 0 &&
  os[32]!.io_resp_bits_cfs_2 == 0 &&
  os[32]!.io_resp_bits_cfs_3 == 0 &&
  os[32]!.io_resp_bits_cfs_4 == 0 &&
  os[32]!.io_resp_bits_cfs_5 == 1 &&
  os[32]!.io_resp_bits_cfs_6 == 0 &&
  os[32]!.io_resp_bits_cfs_7 == 0 &&
  os[33]!.io_resp_valid == 1 &&
  os[33]!.io_resp_bits_id == 7 &&
  os[33]!.io_resp_bits_cf == 0 &&
  os[33]!.io_refill_valid == 0 &&
  os[33]!.io_resp_bits_cfs_0 == 0 &&
  os[33]!.io_resp_bits_cfs_1 == 0 &&
  os[33]!.io_resp_bits_cfs_2 == 0 &&
  os[33]!.io_resp_bits_cfs_3 == 0 &&
  os[33]!.io_resp_bits_cfs_4 == 0 &&
  os[33]!.io_resp_bits_cfs_5 == 1 &&
  os[33]!.io_resp_bits_cfs_6 == 0 &&
  os[33]!.io_resp_bits_cfs_7 == 0 &&
  os[34]!.io_req_ready == 1 &&
  os[34]!.io_cache_req_valid == 0 &&
  os[34]!.io_mem_req_valid == 0 &&
  os[34]!.io_resp_valid == 0 &&
  os[34]!.io_refill_valid == 0 &&
  os[34]!.io_wakeup_valid == 0 &&
  os[34]!.io_cache_resp_ready == 0
def cases_cache_hit := [check_cache_hit_0]
def check_cache_miss_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 135, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    default,
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    default]
  os[4]!.io_cache_req_valid == 1 &&
  os[4]!.io_cache_req_bits_tag == 135 &&
  os[5]!.io_cache_resp_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[6]!.io_mem_req_bits_addr == 16 &&
  os[7]!.io_mem_req_valid == 1 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0
def cases_cache_miss := [check_cache_miss_0]
def check_dup_merge_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 6, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[9]!.io_resp_valid == 1 &&
  os[9]!.io_resp_bits_id == 5 &&
  os[9]!.io_resp_bits_cf == 0 &&
  os[9]!.io_refill_valid == 1 &&
  os[9]!.io_resp_bits_cfs_0 == 1 &&
  os[9]!.io_resp_bits_cfs_1 == 1 &&
  os[9]!.io_resp_bits_cfs_2 == 0 &&
  os[9]!.io_resp_bits_cfs_3 == 0 &&
  os[9]!.io_resp_bits_cfs_4 == 1 &&
  os[9]!.io_resp_bits_cfs_5 == 0 &&
  os[9]!.io_resp_bits_cfs_6 == 0 &&
  os[9]!.io_resp_bits_cfs_7 == 0 &&
  os[10]!.io_resp_valid == 1 &&
  os[10]!.io_resp_bits_id == 6 &&
  os[10]!.io_resp_bits_cf == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_resp_bits_cfs_0 == 1 &&
  os[10]!.io_resp_bits_cfs_1 == 1 &&
  os[10]!.io_resp_bits_cfs_2 == 0 &&
  os[10]!.io_resp_bits_cfs_3 == 0 &&
  os[10]!.io_resp_bits_cfs_4 == 1 &&
  os[10]!.io_resp_bits_cfs_5 == 0 &&
  os[10]!.io_resp_bits_cfs_6 == 0 &&
  os[10]!.io_resp_bits_cfs_7 == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0
def check_dup_merge_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 6, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[7]!.io_req_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[9]!.io_resp_valid == 1 &&
  os[9]!.io_resp_bits_id == 5 &&
  os[9]!.io_resp_bits_cf == 0 &&
  os[9]!.io_refill_valid == 1 &&
  os[9]!.io_resp_bits_cfs_0 == 1 &&
  os[9]!.io_resp_bits_cfs_1 == 1 &&
  os[9]!.io_resp_bits_cfs_2 == 0 &&
  os[9]!.io_resp_bits_cfs_3 == 0 &&
  os[9]!.io_resp_bits_cfs_4 == 1 &&
  os[9]!.io_resp_bits_cfs_5 == 0 &&
  os[9]!.io_resp_bits_cfs_6 == 0 &&
  os[9]!.io_resp_bits_cfs_7 == 0 &&
  os[10]!.io_resp_valid == 1 &&
  os[10]!.io_resp_bits_id == 6 &&
  os[10]!.io_resp_bits_cf == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_resp_bits_cfs_0 == 1 &&
  os[10]!.io_resp_bits_cfs_1 == 1 &&
  os[10]!.io_resp_bits_cfs_2 == 0 &&
  os[10]!.io_resp_bits_cfs_3 == 0 &&
  os[10]!.io_resp_bits_cfs_4 == 1 &&
  os[10]!.io_resp_bits_cfs_5 == 0 &&
  os[10]!.io_resp_bits_cfs_6 == 0 &&
  os[10]!.io_resp_bits_cfs_7 == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0
def check_dup_merge_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    default,
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 6, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_req_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[9]!.io_resp_valid == 1 &&
  os[9]!.io_resp_bits_id == 5 &&
  os[9]!.io_resp_bits_cf == 0 &&
  os[9]!.io_refill_valid == 1 &&
  os[9]!.io_resp_bits_cfs_0 == 1 &&
  os[9]!.io_resp_bits_cfs_1 == 1 &&
  os[9]!.io_resp_bits_cfs_2 == 0 &&
  os[9]!.io_resp_bits_cfs_3 == 0 &&
  os[9]!.io_resp_bits_cfs_4 == 1 &&
  os[9]!.io_resp_bits_cfs_5 == 0 &&
  os[9]!.io_resp_bits_cfs_6 == 0 &&
  os[9]!.io_resp_bits_cfs_7 == 0 &&
  os[10]!.io_resp_valid == 1 &&
  os[10]!.io_resp_bits_id == 6 &&
  os[10]!.io_resp_bits_cf == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_resp_bits_cfs_0 == 1 &&
  os[10]!.io_resp_bits_cfs_1 == 1 &&
  os[10]!.io_resp_bits_cfs_2 == 0 &&
  os[10]!.io_resp_bits_cfs_3 == 0 &&
  os[10]!.io_resp_bits_cfs_4 == 1 &&
  os[10]!.io_resp_bits_cfs_5 == 0 &&
  os[10]!.io_resp_bits_cfs_6 == 0 &&
  os[10]!.io_resp_bits_cfs_7 == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0
def cases_dup_merge := [check_dup_merge_0, check_dup_merge_1, check_dup_merge_2]
def check_mem_addr_id_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 0, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[5]!.io_cache_resp_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[6]!.io_mem_req_bits_addr == 0
def check_mem_addr_id_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 0, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[5]!.io_cache_resp_ready == 1 &&
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[6]!.io_mem_req_bits_addr == 281474976710592
def check_mem_addr_id_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[7]!.io_cache_resp_ready == 1 &&
  os[8]!.io_mem_req_valid == 1 &&
  os[8]!.io_mem_req_bits_id == 9 &&
  os[8]!.io_mem_req_bits_addr == 8
def check_mem_addr_id_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[7]!.io_cache_resp_ready == 1 &&
  os[8]!.io_mem_req_valid == 1 &&
  os[8]!.io_mem_req_bits_id == 9 &&
  os[8]!.io_mem_req_bits_addr == 281474976710600
def check_mem_addr_id_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[9]!.io_cache_resp_ready == 1 &&
  os[10]!.io_mem_req_valid == 1 &&
  os[10]!.io_mem_req_bits_id == 10 &&
  os[10]!.io_mem_req_bits_addr == 16
def check_mem_addr_id_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[9]!.io_cache_resp_ready == 1 &&
  os[10]!.io_mem_req_valid == 1 &&
  os[10]!.io_mem_req_bits_id == 10 &&
  os[10]!.io_mem_req_bits_addr == 281474976710608
def check_mem_addr_id_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 3, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[11]!.io_cache_resp_ready == 1 &&
  os[12]!.io_mem_req_valid == 1 &&
  os[12]!.io_mem_req_bits_id == 11 &&
  os[12]!.io_mem_req_bits_addr == 24
def check_mem_addr_id_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 3, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[11]!.io_cache_resp_ready == 1 &&
  os[12]!.io_mem_req_valid == 1 &&
  os[12]!.io_mem_req_bits_id == 11 &&
  os[12]!.io_mem_req_bits_addr == 281474976710616
def check_mem_addr_id_8 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 4, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[13]!.io_cache_resp_ready == 1 &&
  os[14]!.io_mem_req_valid == 1 &&
  os[14]!.io_mem_req_bits_id == 12 &&
  os[14]!.io_mem_req_bits_addr == 32
def check_mem_addr_id_9 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 4, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[13]!.io_cache_resp_ready == 1 &&
  os[14]!.io_mem_req_valid == 1 &&
  os[14]!.io_mem_req_bits_id == 12 &&
  os[14]!.io_mem_req_bits_addr == 281474976710624
def check_mem_addr_id_10 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 5, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[15]!.io_cache_resp_ready == 1 &&
  os[16]!.io_mem_req_valid == 1 &&
  os[16]!.io_mem_req_bits_id == 13 &&
  os[16]!.io_mem_req_bits_addr == 40
def check_mem_addr_id_11 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 5, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[15]!.io_cache_resp_ready == 1 &&
  os[16]!.io_mem_req_valid == 1 &&
  os[16]!.io_mem_req_bits_id == 13 &&
  os[16]!.io_mem_req_bits_addr == 281474976710632
def check_mem_addr_id_12 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 389, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 6, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[17]!.io_cache_resp_ready == 1 &&
  os[18]!.io_mem_req_valid == 1 &&
  os[18]!.io_mem_req_bits_id == 14 &&
  os[18]!.io_mem_req_bits_addr == 48
def check_mem_addr_id_13 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 389, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 6, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[17]!.io_cache_resp_ready == 1 &&
  os[18]!.io_mem_req_valid == 1 &&
  os[18]!.io_mem_req_bits_id == 14 &&
  os[18]!.io_mem_req_bits_addr == 281474976710640
def check_mem_addr_id_14 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 389, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 453, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 7, io_csr_mbmc_BMA := 0 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 0 }]
  os[19]!.io_cache_resp_ready == 1 &&
  os[20]!.io_mem_req_valid == 1 &&
  os[20]!.io_mem_req_bits_id == 15 &&
  os[20]!.io_mem_req_bits_addr == 56
def check_mem_addr_id_15 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 69, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 133, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 197, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 261, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 325, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 389, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 453, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_order := 7, io_csr_mbmc_BMA := 4398046511103 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_mbmc_BMA := 4398046511103 }]
  os[19]!.io_cache_resp_ready == 1 &&
  os[20]!.io_mem_req_valid == 1 &&
  os[20]!.io_mem_req_bits_id == 15 &&
  os[20]!.io_mem_req_bits_addr == 281474976710648
def cases_mem_addr_id := [check_mem_addr_id_0, check_mem_addr_id_1, check_mem_addr_id_2, check_mem_addr_id_3, check_mem_addr_id_4, check_mem_addr_id_5, check_mem_addr_id_6, check_mem_addr_id_7, check_mem_addr_id_8, check_mem_addr_id_9, check_mem_addr_id_10, check_mem_addr_id_11, check_mem_addr_id_12, check_mem_addr_id_13, check_mem_addr_id_14, check_mem_addr_id_15]
def check_mem_resp_data_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 1 &&
  os[8]!.io_resp_bits_cfs_1 == 1 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 1 &&
  os[8]!.io_resp_bits_cfs_5 == 0 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_refill_bits_data == 6642245193144812051 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 73, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 1 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 1 &&
  os[8]!.io_resp_bits_cfs_4 == 1 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 1 &&
  os[8]!.io_refill_bits_data == 15322783354930707083 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 146, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 0 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 1 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 1 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_refill_bits_data == 5484802427735585283 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 219, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 1 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 0 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_refill_bits_data == 14165340589521480315 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 292, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 0 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 1 &&
  os[8]!.io_resp_bits_cfs_1 == 1 &&
  os[8]!.io_resp_bits_cfs_2 == 1 &&
  os[8]!.io_resp_bits_cfs_3 == 1 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 1 &&
  os[8]!.io_refill_bits_data == 4327359662326358771 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 365, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 0 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 1 &&
  os[8]!.io_resp_bits_cfs_2 == 1 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 1 &&
  os[8]!.io_resp_bits_cfs_5 == 0 &&
  os[8]!.io_resp_bits_cfs_6 == 1 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_refill_bits_data == 13007897828407220843 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 438, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 1 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 1 &&
  os[8]!.io_resp_bits_cfs_3 == 1 &&
  os[8]!.io_resp_bits_cfs_4 == 1 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 1 &&
  os[8]!.io_resp_bits_cfs_7 == 1 &&
  os[8]!.io_refill_bits_data == 3241974490955059939 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_mem_resp_data_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 511, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_mem_req_valid == 1 &&
  os[6]!.io_mem_req_bits_id == 8 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 5 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 1 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 1 &&
  os[8]!.io_refill_bits_data == 11850455062997994075 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def cases_mem_resp_data := [check_mem_resp_data_0, check_mem_resp_data_1, check_mem_resp_data_2, check_mem_resp_data_3, check_mem_resp_data_4, check_mem_resp_data_5, check_mem_resp_data_6, check_mem_resp_data_7]
def check_resp_order_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 66, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 1, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    default,
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[7]!.io_resp_valid == 1 &&
  os[7]!.io_resp_bits_id == 6 &&
  os[7]!.io_resp_bits_cf == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_resp_bits_cfs_0 == 0 &&
  os[7]!.io_resp_bits_cfs_1 == 0 &&
  os[7]!.io_resp_bits_cfs_2 == 0 &&
  os[7]!.io_resp_bits_cfs_3 == 0 &&
  os[7]!.io_resp_bits_cfs_4 == 0 &&
  os[7]!.io_resp_bits_cfs_5 == 1 &&
  os[7]!.io_resp_bits_cfs_6 == 0 &&
  os[7]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 3 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[9]!.io_resp_valid == 1 &&
  os[9]!.io_resp_bits_id == 3 &&
  os[9]!.io_resp_bits_cf == 1 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_resp_bits_cfs_0 == 0 &&
  os[9]!.io_resp_bits_cfs_1 == 0 &&
  os[9]!.io_resp_bits_cfs_2 == 0 &&
  os[9]!.io_resp_bits_cfs_3 == 0 &&
  os[9]!.io_resp_bits_cfs_4 == 0 &&
  os[9]!.io_resp_bits_cfs_5 == 1 &&
  os[9]!.io_resp_bits_cfs_6 == 0 &&
  os[9]!.io_resp_bits_cfs_7 == 0 &&
  os[10]!.io_resp_valid == 1 &&
  os[10]!.io_resp_bits_id == 6 &&
  os[10]!.io_resp_bits_cf == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_resp_bits_cfs_0 == 0 &&
  os[10]!.io_resp_bits_cfs_1 == 0 &&
  os[10]!.io_resp_bits_cfs_2 == 0 &&
  os[10]!.io_resp_bits_cfs_3 == 0 &&
  os[10]!.io_resp_bits_cfs_4 == 0 &&
  os[10]!.io_resp_bits_cfs_5 == 1 &&
  os[10]!.io_resp_bits_cfs_6 == 0 &&
  os[10]!.io_resp_bits_cfs_7 == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0
def cases_resp_order := [check_resp_order_0]
def check_resp_payload_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    default,
    default,
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 3 &&
  os[6]!.io_resp_bits_cf == 1 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_resp_bits_cfs_0 == 0 &&
  os[6]!.io_resp_bits_cfs_1 == 0 &&
  os[6]!.io_resp_bits_cfs_2 == 0 &&
  os[6]!.io_resp_bits_cfs_3 == 0 &&
  os[6]!.io_resp_bits_cfs_4 == 0 &&
  os[6]!.io_resp_bits_cfs_5 == 1 &&
  os[6]!.io_resp_bits_cfs_6 == 0 &&
  os[6]!.io_resp_bits_cfs_7 == 0 &&
  os[7]!.io_resp_valid == 1 &&
  os[7]!.io_resp_bits_id == 3 &&
  os[7]!.io_resp_bits_cf == 1 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_resp_bits_cfs_0 == 0 &&
  os[7]!.io_resp_bits_cfs_1 == 0 &&
  os[7]!.io_resp_bits_cfs_2 == 0 &&
  os[7]!.io_resp_bits_cfs_3 == 0 &&
  os[7]!.io_resp_bits_cfs_4 == 0 &&
  os[7]!.io_resp_bits_cfs_5 == 1 &&
  os[7]!.io_resp_bits_cfs_6 == 0 &&
  os[7]!.io_resp_bits_cfs_7 == 0 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_resp_bits_id == 3 &&
  os[8]!.io_resp_bits_cf == 1 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_resp_bits_cfs_0 == 0 &&
  os[8]!.io_resp_bits_cfs_1 == 0 &&
  os[8]!.io_resp_bits_cfs_2 == 0 &&
  os[8]!.io_resp_bits_cfs_3 == 0 &&
  os[8]!.io_resp_bits_cfs_4 == 0 &&
  os[8]!.io_resp_bits_cfs_5 == 1 &&
  os[8]!.io_resp_bits_cfs_6 == 0 &&
  os[8]!.io_resp_bits_cfs_7 == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def cases_resp_payload := [check_resp_payload_0]
def check_refill_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 0 &&
  os[8]!.io_refill_bits_data == 6642245193144812051 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 73, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 73 &&
  os[8]!.io_refill_bits_data == 15322783354930707083 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 146, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 146 &&
  os[8]!.io_refill_bits_data == 5484802427735585283 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 219, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 219 &&
  os[8]!.io_refill_bits_data == 14165340589521480315 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 292, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 292 &&
  os[8]!.io_refill_bits_data == 4327359662326358771 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 365, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 365 &&
  os[8]!.io_refill_bits_data == 13007897828407220843 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 438, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 438 &&
  os[8]!.io_refill_bits_data == 3241974490955059939 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 511, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[8]!.io_refill_valid == 1 &&
  os[8]!.io_resp_valid == 1 &&
  os[8]!.io_refill_bits_tag == 511 &&
  os[8]!.io_refill_bits_data == 11850455062997994075 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_refill_8 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 }]
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 3 &&
  os[6]!.io_resp_bits_cf == 1 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_resp_bits_cfs_0 == 0 &&
  os[6]!.io_resp_bits_cfs_1 == 0 &&
  os[6]!.io_resp_bits_cfs_2 == 0 &&
  os[6]!.io_resp_bits_cfs_3 == 0 &&
  os[6]!.io_resp_bits_cfs_4 == 0 &&
  os[6]!.io_resp_bits_cfs_5 == 1 &&
  os[6]!.io_resp_bits_cfs_6 == 0 &&
  os[6]!.io_resp_bits_cfs_7 == 0
def cases_refill := [check_refill_0, check_refill_1, check_refill_2, check_refill_3, check_refill_4, check_refill_5, check_refill_6, check_refill_7, check_refill_8]
def check_wakeup_qualify_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_wakeup_valid == 1 &&
  os[6]!.io_wakeup_bits_tag == 4779 &&
  os[6]!.io_wakeup_bits_setIndex == 21 &&
  os[6]!.io_wakeup_bits_pte_index == 3 &&
  os[6]!.io_wakeup_bits_way_info == 9 &&
  os[6]!.io_wakeup_bits_check_success == 0 &&
  os[6]!.io_wakeup_bits_s2xlate == 2 &&
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_resp_bits_id == 3 &&
  os[6]!.io_resp_bits_cf == 1 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_resp_bits_cfs_0 == 0 &&
  os[6]!.io_resp_bits_cfs_1 == 0 &&
  os[6]!.io_resp_bits_cfs_2 == 0 &&
  os[6]!.io_resp_bits_cfs_3 == 0 &&
  os[6]!.io_resp_bits_cfs_4 == 0 &&
  os[6]!.io_resp_bits_cfs_5 == 1 &&
  os[6]!.io_resp_bits_cfs_6 == 0 &&
  os[6]!.io_resp_bits_cfs_7 == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_wakeup_qualify_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 }]
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_wakeup_valid == 0
def check_wakeup_qualify_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 1, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 }]
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_wakeup_valid == 0
def check_wakeup_qualify_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 1, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 }]
  os[6]!.io_resp_valid == 1 &&
  os[6]!.io_wakeup_valid == 0
def cases_wakeup_qualify := [check_wakeup_qualify_0, check_wakeup_qualify_1, check_wakeup_qualify_2, check_wakeup_qualify_3]
def check_wakeup_hold_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    default,
    default,
    { (default : Model.Inputs) with io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[6]!.io_wakeup_valid == 1 &&
  os[6]!.io_wakeup_bits_tag == 4779 &&
  os[6]!.io_wakeup_bits_setIndex == 21 &&
  os[6]!.io_wakeup_bits_pte_index == 3 &&
  os[6]!.io_wakeup_bits_way_info == 9 &&
  os[6]!.io_wakeup_bits_check_success == 0 &&
  os[6]!.io_wakeup_bits_s2xlate == 2 &&
  os[7]!.io_wakeup_valid == 1 &&
  os[7]!.io_wakeup_bits_tag == 4779 &&
  os[7]!.io_wakeup_bits_setIndex == 21 &&
  os[7]!.io_wakeup_bits_pte_index == 3 &&
  os[7]!.io_wakeup_bits_way_info == 9 &&
  os[7]!.io_wakeup_bits_check_success == 0 &&
  os[7]!.io_wakeup_bits_s2xlate == 2 &&
  os[8]!.io_wakeup_valid == 1 &&
  os[8]!.io_wakeup_bits_tag == 4779 &&
  os[8]!.io_wakeup_bits_setIndex == 21 &&
  os[8]!.io_wakeup_bits_pte_index == 3 &&
  os[8]!.io_wakeup_bits_way_info == 9 &&
  os[8]!.io_wakeup_bits_check_success == 0 &&
  os[8]!.io_wakeup_bits_s2xlate == 2 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[9]!.io_resp_valid == 1 &&
  os[9]!.io_resp_bits_id == 3 &&
  os[9]!.io_resp_bits_cf == 1 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_resp_bits_cfs_0 == 0 &&
  os[9]!.io_resp_bits_cfs_1 == 0 &&
  os[9]!.io_resp_bits_cfs_2 == 0 &&
  os[9]!.io_resp_bits_cfs_3 == 0 &&
  os[9]!.io_resp_bits_cfs_4 == 0 &&
  os[9]!.io_resp_bits_cfs_5 == 1 &&
  os[9]!.io_resp_bits_cfs_6 == 0 &&
  os[9]!.io_resp_bits_cfs_7 == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_wakeup_hold_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_pmp_resp_ld := 1 },
    default,
    default,
    { (default : Model.Inputs) with io_wakeup_ready := 1 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[4]!.io_resp_valid == 1 &&
  os[4]!.io_wakeup_valid == 1 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_wakeup_valid == 1 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_wakeup_valid == 1 &&
  os[7]!.io_resp_valid == 1 &&
  os[7]!.io_resp_bits_id == 3 &&
  os[7]!.io_resp_bits_cf == 1 &&
  os[7]!.io_refill_valid == 1 &&
  os[7]!.io_resp_bits_cfs_0 == 1 &&
  os[7]!.io_resp_bits_cfs_1 == 1 &&
  os[7]!.io_resp_bits_cfs_2 == 1 &&
  os[7]!.io_resp_bits_cfs_3 == 1 &&
  os[7]!.io_resp_bits_cfs_4 == 1 &&
  os[7]!.io_resp_bits_cfs_5 == 1 &&
  os[7]!.io_resp_bits_cfs_6 == 1 &&
  os[7]!.io_resp_bits_cfs_7 == 1 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def cases_wakeup_hold := [check_wakeup_hold_0, check_wakeup_hold_1]
def check_flush_clear_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_sfence_valid := 1 },
    default,
    default]
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0
def check_flush_clear_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_sfence_valid := 1 },
    default,
    default]
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_flush_clear_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_sfence_valid := 1 },
    default,
    default]
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def check_flush_clear_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_sfence_valid := 1 },
    default,
    default]
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_flush_clear_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1, io_sfence_valid := 1 },
    default,
    default]
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_satp_changed := 1 },
    default,
    default]
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0
def check_flush_clear_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_csr_satp_changed := 1 },
    default,
    default]
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_flush_clear_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_satp_changed := 1 },
    default,
    default]
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def check_flush_clear_8 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_csr_satp_changed := 1 },
    default,
    default]
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_flush_clear_9 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1, io_csr_satp_changed := 1 },
    default,
    default]
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_10 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_vsatp_changed := 1 },
    default,
    default]
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0
def check_flush_clear_11 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_csr_vsatp_changed := 1 },
    default,
    default]
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_flush_clear_12 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_vsatp_changed := 1 },
    default,
    default]
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def check_flush_clear_13 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_csr_vsatp_changed := 1 },
    default,
    default]
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_flush_clear_14 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1, io_csr_vsatp_changed := 1 },
    default,
    default]
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_15 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_hgatp_changed := 1 },
    default,
    default]
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0
def check_flush_clear_16 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_csr_hgatp_changed := 1 },
    default,
    default]
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_flush_clear_17 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_hgatp_changed := 1 },
    default,
    default]
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def check_flush_clear_18 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_csr_hgatp_changed := 1 },
    default,
    default]
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_flush_clear_19 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1, io_csr_hgatp_changed := 1 },
    default,
    default]
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_20 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1, io_csr_priv_virt_changed := 1 },
    default,
    default]
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0
def check_flush_clear_21 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1, io_csr_priv_virt_changed := 1 },
    default,
    default]
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0
def check_flush_clear_22 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1, io_csr_priv_virt_changed := 1 },
    default,
    default]
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0
def check_flush_clear_23 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115, io_csr_priv_virt_changed := 1 },
    default,
    default]
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0
def check_flush_clear_24 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1, io_csr_priv_virt_changed := 1 },
    default,
    default]
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_25 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    default,
    { (default : Model.Inputs) with io_sfence_valid := 1 },
    default,
    { (default : Model.Inputs) with io_resp_ready := 1, io_wakeup_ready := 1 },
    default]
  os[7]!.io_wakeup_valid == 1 &&
  os[7]!.io_wakeup_bits_tag == 4779 &&
  os[7]!.io_wakeup_bits_setIndex == 21 &&
  os[7]!.io_wakeup_bits_pte_index == 3 &&
  os[7]!.io_wakeup_bits_way_info == 9 &&
  os[7]!.io_wakeup_bits_check_success == 0 &&
  os[7]!.io_wakeup_bits_s2xlate == 2 &&
  os[8]!.io_wakeup_valid == 1 &&
  os[8]!.io_wakeup_bits_tag == 4779 &&
  os[8]!.io_wakeup_bits_setIndex == 21 &&
  os[8]!.io_wakeup_bits_pte_index == 3 &&
  os[8]!.io_wakeup_bits_way_info == 9 &&
  os[8]!.io_wakeup_bits_check_success == 0 &&
  os[8]!.io_wakeup_bits_s2xlate == 2 &&
  os[9]!.io_wakeup_valid == 1 &&
  os[9]!.io_wakeup_bits_tag == 4779 &&
  os[9]!.io_wakeup_bits_setIndex == 21 &&
  os[9]!.io_wakeup_bits_pte_index == 3 &&
  os[9]!.io_wakeup_bits_way_info == 9 &&
  os[9]!.io_wakeup_bits_check_success == 0 &&
  os[9]!.io_wakeup_bits_s2xlate == 2 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0
def check_flush_clear_26 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    default,
    { (default : Model.Inputs) with io_sfence_valid := 1 },
    { (default : Model.Inputs) with io_mem_resp_valid := 1, io_mem_resp_bits_id := 8, io_mem_resp_bits_value := 8613369640311877800927628804142081627983963726976494351371665450598592284936773407364159698583440181340677662717984428367780528751534703520440831431492115 },
    default,
    default]
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0
def cases_flush_clear := [check_flush_clear_0, check_flush_clear_1, check_flush_clear_2, check_flush_clear_3, check_flush_clear_4, check_flush_clear_5, check_flush_clear_6, check_flush_clear_7, check_flush_clear_8, check_flush_clear_9, check_flush_clear_10, check_flush_clear_11, check_flush_clear_12, check_flush_clear_13, check_flush_clear_14, check_flush_clear_15, check_flush_clear_16, check_flush_clear_17, check_flush_clear_18, check_flush_clear_19, check_flush_clear_20, check_flush_clear_21, check_flush_clear_22, check_flush_clear_23, check_flush_clear_24, check_flush_clear_25, check_flush_clear_26]
def check_reset_clear_0 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[3]!.io_req_ready == 1 &&
  os[3]!.io_cache_req_valid == 0 &&
  os[3]!.io_mem_req_valid == 0 &&
  os[3]!.io_resp_valid == 0 &&
  os[3]!.io_refill_valid == 0 &&
  os[3]!.io_wakeup_valid == 0 &&
  os[3]!.io_cache_resp_ready == 0 &&
  os[4]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 1 &&
  os[6]!.io_cache_req_bits_order == 0
def check_reset_clear_1 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[4]!.io_req_ready == 1 &&
  os[4]!.io_cache_req_valid == 0 &&
  os[4]!.io_mem_req_valid == 0 &&
  os[4]!.io_resp_valid == 0 &&
  os[4]!.io_refill_valid == 0 &&
  os[4]!.io_wakeup_valid == 0 &&
  os[4]!.io_cache_resp_ready == 0 &&
  os[5]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 1 &&
  os[7]!.io_cache_req_bits_order == 0
def check_reset_clear_2 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[5]!.io_req_ready == 1 &&
  os[5]!.io_cache_req_valid == 0 &&
  os[5]!.io_mem_req_valid == 0 &&
  os[5]!.io_resp_valid == 0 &&
  os[5]!.io_refill_valid == 0 &&
  os[5]!.io_wakeup_valid == 0 &&
  os[5]!.io_cache_resp_ready == 0 &&
  os[6]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 1 &&
  os[8]!.io_cache_req_bits_order == 0
def check_reset_clear_3 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[6]!.io_req_ready == 1 &&
  os[6]!.io_cache_req_valid == 0 &&
  os[6]!.io_mem_req_valid == 0 &&
  os[6]!.io_resp_valid == 0 &&
  os[6]!.io_refill_valid == 0 &&
  os[6]!.io_wakeup_valid == 0 &&
  os[6]!.io_cache_resp_ready == 0 &&
  os[7]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 1 &&
  os[9]!.io_cache_req_bits_order == 0
def check_reset_clear_4 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[7]!.io_req_ready == 1 &&
  os[7]!.io_cache_req_valid == 0 &&
  os[7]!.io_mem_req_valid == 0 &&
  os[7]!.io_resp_valid == 0 &&
  os[7]!.io_refill_valid == 0 &&
  os[7]!.io_wakeup_valid == 0 &&
  os[7]!.io_cache_resp_ready == 0 &&
  os[8]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 1 &&
  os[10]!.io_cache_req_bits_order == 0
def check_reset_clear_5 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 1 &&
  os[11]!.io_cache_req_bits_order == 0
def check_reset_clear_6 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 320, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[9]!.io_req_ready == 1 &&
  os[9]!.io_cache_req_valid == 0 &&
  os[9]!.io_mem_req_valid == 0 &&
  os[9]!.io_resp_valid == 0 &&
  os[9]!.io_refill_valid == 0 &&
  os[9]!.io_wakeup_valid == 0 &&
  os[9]!.io_cache_resp_ready == 0 &&
  os[10]!.io_req_ready == 1 &&
  os[12]!.io_cache_req_valid == 1 &&
  os[12]!.io_cache_req_bits_order == 0
def check_reset_clear_7 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 320, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 384, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[10]!.io_req_ready == 1 &&
  os[10]!.io_cache_req_valid == 0 &&
  os[10]!.io_mem_req_valid == 0 &&
  os[10]!.io_resp_valid == 0 &&
  os[10]!.io_refill_valid == 0 &&
  os[10]!.io_wakeup_valid == 0 &&
  os[10]!.io_cache_resp_ready == 0 &&
  os[11]!.io_req_ready == 1 &&
  os[13]!.io_cache_req_valid == 1 &&
  os[13]!.io_cache_req_bits_order == 0
def check_reset_clear_8 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 0, io_req_bits_bmppn := 0, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 1, io_req_bits_bmppn := 64, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 2, io_req_bits_bmppn := 128, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 192, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 4, io_req_bits_bmppn := 256, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 320, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 6, io_req_bits_bmppn := 384, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 7, io_req_bits_bmppn := 448, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[11]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 0 &&
  os[11]!.io_mem_req_valid == 0 &&
  os[11]!.io_resp_valid == 0 &&
  os[11]!.io_refill_valid == 0 &&
  os[11]!.io_wakeup_valid == 0 &&
  os[11]!.io_cache_resp_ready == 0 &&
  os[12]!.io_req_ready == 1 &&
  os[14]!.io_cache_req_valid == 1 &&
  os[14]!.io_cache_req_bits_order == 0
def check_reset_clear_9 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 0, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1, io_cache_resp_bits_hit := 1, io_cache_resp_bits_order := 0, io_cache_resp_bits_cfs_5 := 1 },
    default,
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 1 &&
  os[11]!.io_cache_req_bits_order == 0
def check_reset_clear_10 : Bool :=
  let os := trace [
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 5, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 },
    { (default : Model.Inputs) with io_cache_resp_valid := 1 },
    { (default : Model.Inputs) with io_mem_req_ready := 1 },
    { (default : Model.Inputs) with reset := 1 },
    default,
    { (default : Model.Inputs) with io_req_valid := 1, io_req_bits_id := 3, io_req_bits_bmppn := 5, io_req_bits_vpn := 4779, io_req_bits_level := 0, io_req_bits_n := 0, io_req_bits_hptw_bypassed := 1, io_req_bits_way_info := 9, io_req_bits_s2xlate := 2 },
    default,
    { (default : Model.Inputs) with io_cache_req_ready := 1 }]
  os[8]!.io_req_ready == 1 &&
  os[8]!.io_cache_req_valid == 0 &&
  os[8]!.io_mem_req_valid == 0 &&
  os[8]!.io_resp_valid == 0 &&
  os[8]!.io_refill_valid == 0 &&
  os[8]!.io_wakeup_valid == 0 &&
  os[8]!.io_cache_resp_ready == 0 &&
  os[9]!.io_req_ready == 1 &&
  os[11]!.io_cache_req_valid == 1 &&
  os[11]!.io_cache_req_bits_order == 0
def cases_reset_clear := [check_reset_clear_0, check_reset_clear_1, check_reset_clear_2, check_reset_clear_3, check_reset_clear_4, check_reset_clear_5, check_reset_clear_6, check_reset_clear_7, check_reset_clear_8, check_reset_clear_9, check_reset_clear_10]
end BitmapChecks
open BitmapChecks
namespace RTL2LeanGoals
/-- [FG-API/FC-CONFIG/CK-CFG-BMA] 有限场景 3 组：配置实时性 -/
def goal_cfg_bma : Prop := cases_cfg_bma.all id = true
/-- [FG-API/FC-PMP/CK-PMP-FAULT] 有限场景 4 组：访问错误写回 -/
def goal_pmp_fault : Prop := cases_pmp_fault.all id = true
/-- [FG-API/FC-REQ-CONTRACT/CK-REQ-READY] 有限场景 1 组：ready 与空闲槽一致 -/
def goal_req_ready : Prop := cases_req_ready.all id = true
/-- [FG-API/FC-REQ-CONTRACT/CK-REQ-ACCEPT] 有限场景 8 组：接受字段正确 -/
def goal_req_accept : Prop := cases_req_accept.all id = true
/-- [FG-CORE/FC-CACHE/CK-CACHE-HIT] 有限场景 1 组：命中形成结果 -/
def goal_cache_hit : Prop := cases_cache_hit.all id = true
/-- [FG-CORE/FC-CACHE/CK-CACHE-MISS] 有限场景 1 组：未命中转入内存读 -/
def goal_cache_miss : Prop := cases_cache_miss.all id = true
/-- [FG-CORE/FC-DUP/CK-DUP-MERGE] 有限场景 3 组：合并共享一次读 -/
def goal_dup_merge : Prop := cases_dup_merge.all id = true
/-- [FG-CORE/FC-MEM/CK-MEM-ADDR-ID] 有限场景 16 组：地址与编号正确 -/
def goal_mem_addr_id : Prop := cases_mem_addr_id.all id = true
/-- [FG-CORE/FC-MEM/CK-MEM-RESP-DATA] 有限场景 8 组：数据提取正确 -/
def goal_mem_resp_data : Prop := cases_mem_resp_data.all id = true
/-- [FG-CORE/FC-RESP/CK-RESP-ORDER] 有限场景 1 组：输出顺序 -/
def goal_resp_order : Prop := cases_resp_order.all id = true
/-- [FG-CORE/FC-RESP/CK-RESP-PAYLOAD] 有限场景 1 组：背压保持 -/
def goal_resp_payload : Prop := cases_resp_payload.all id = true
/-- [FG-CORE/FC-RESP/CK-REFILL] 有限场景 9 组：refill 与未命中一致 -/
def goal_refill : Prop := cases_refill.all id = true
/-- [FG-CORE/FC-WAKEUP/CK-WAKEUP-QUALIFY] 有限场景 4 组：唤醒资格 -/
def goal_wakeup_qualify : Prop := cases_wakeup_qualify.all id = true
/-- [FG-CORE/FC-WAKEUP/CK-WAKEUP-HOLD] 有限场景 2 组：唤醒保持与结果抑制 -/
def goal_wakeup_hold : Prop := cases_wakeup_hold.all id = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-FLUSH-CLEAR] 有限场景 27 组：flush 清理 -/
def goal_flush_clear : Prop := cases_flush_clear.all id = true
/-- [FG-RECOVERY/FC-RECOVERY/CK-RESET-CLEAR] 有限场景 11 组：复位清理 -/
def goal_reset_clear : Prop := cases_reset_clear.all id = true
end RTL2LeanGoals
