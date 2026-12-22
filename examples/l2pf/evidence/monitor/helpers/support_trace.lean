import Verification
open Model
def drive (vpn : BitVec 38 := 0) (valid ready rst flush : BitVec 1 := 0) : Inputs :=
  { (default : Inputs) with io_in_bits_vpn := vpn, io_in_valid := valid, io_out_ready := ready, reset := rst, io_sfence_valid := flush }
def scenario : Verification.Trace := { inputs := [
  drive 0 0 0 1, drive 274877906943 1, drive 0, drive 0,
  drive 0 1 1, drive 8 1 1, drive 16 1 1, drive 0 0 1,
  drive 274877906943 1, drive 24 1, drive 0 0 1 0 1, drive 0] }
