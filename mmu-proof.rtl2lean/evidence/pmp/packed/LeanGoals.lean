import Verification

namespace Ref
open Model
structure Entry where
  cfg : Nat
  addr : Nat
  mask : Nat
  deriving Inhabited

def defaults : Array Entry := Id.run do
  let words := #[0, 0, 0x0B0B0B0F0B000000, 0x186F0B080B0B0B0F]
  let upper := #[0x4000000,0x8000000,0xC004000,0xC014000,0xE008000,0xE008400,
    0xE008800,0xE400000,0xE400800,0xE800000,0x20000000,0x20000000000,0x1FFFFFFFFFFF]
  let mut a : Array Entry := Array.replicate 32 ⟨0,0,0⟩
  for i in [:32] do
    a := a.push ⟨(words[i/8]! >>> (8*(i%8))) % 256, if i < 19 then 0 else upper[i-19]!,
      if i == 31 then 0xFFFFFFFFFFFF else 0xFFF⟩
  return a

def norm (b : Nat) : Nat :=
  let x := if b / 8 % 4 == 2 then b + 8 else b
  if x % 4 == 2 then x - 2 else x

def rangeMask (a : Nat) : Nat :=
  -- A[0] is overwritten by the forced ten low ones. Count trailing ones.
  let base := (a % 2^45 * 2) ||| 1023
  4 * (base &&& (2^46 - 1 - ((base+1) % 2^46))) + 3

def commit (s : Array Entry) (w : Inputs) : Array Entry := Id.run do
  if w.io_distribute_csr_w_valid == 0 then return s
  let csr := w.io_distribute_csr_w_bits_addr.toNat
  let data := w.io_distribute_csr_w_bits_data.toNat
  let mut next := s
  for k in [:64] do
    let i := k%32
    let old := s[k]!
    if old.cfg < 128 then
      if csr == (if k < 32 then 0x3A0 else 0x7C0) + 2*(i/8) then
        let b := norm ((data >>> (8*(i%8))) % 256)
        next := next.set! k ⟨b,old.addr,if b.testBit 4 then rangeMask old.addr else old.mask⟩
      if csr == (if k < 32 then 0x3B0 else 0x7C8) + i then
        let blocked := i != 31 && (s[k+1]!.cfg &&& 0x98) == 0x88
        if !blocked then
          let a := data % 2^46
          next := next.set! k ⟨old.cfg,a,rangeMask a⟩
  return next

def idle : Inputs := ⟨0,0,0,0⟩
def rst : Inputs := ⟨0x3A0,0xffffffffffffffff,1,1⟩
def wr (a d : Nat) : Inputs := ⟨BitVec.ofNat 12 a,BitVec.ofNat 64 d,1,0⟩

-- One observed byte (only visible bits), address and mask per entry.
def splitEntry (x : BitVec 102) : Entry := ⟨x.toNat >>> 94,(x.toNat >>> 48) % 2^46,x.toNat % 2^48⟩

def viewP (o : Outputs) : Array Entry := #[splitEntry o.entry0,splitEntry o.entry1,splitEntry o.entry2,splitEntry o.entry3,splitEntry o.entry4,splitEntry o.entry5,splitEntry o.entry6,splitEntry o.entry7,splitEntry o.entry8,splitEntry o.entry9,splitEntry o.entry10,splitEntry o.entry11,splitEntry o.entry12,splitEntry o.entry13,splitEntry o.entry14,splitEntry o.entry15,splitEntry o.entry16,splitEntry o.entry17,splitEntry o.entry18,splitEntry o.entry19,splitEntry o.entry20,splitEntry o.entry21,splitEntry o.entry22,splitEntry o.entry23,splitEntry o.entry24,splitEntry o.entry25,splitEntry o.entry26,splitEntry o.entry27,splitEntry o.entry28,splitEntry o.entry29,splitEntry o.entry30,splitEntry o.entry31]

def viewA (o : Outputs) : Array Entry := #[splitEntry o.entry32,splitEntry o.entry33,splitEntry o.entry34,splitEntry o.entry35,splitEntry o.entry36,splitEntry o.entry37,splitEntry o.entry38,splitEntry o.entry39,splitEntry o.entry40,splitEntry o.entry41,splitEntry o.entry42,splitEntry o.entry43,splitEntry o.entry44,splitEntry o.entry45,splitEntry o.entry46,splitEntry o.entry47,splitEntry o.entry48,splitEntry o.entry49,splitEntry o.entry50,splitEntry o.entry51,splitEntry o.entry52,splitEntry o.entry53,splitEntry o.entry54,splitEntry o.entry55,splitEntry o.entry56,splitEntry o.entry57,splitEntry o.entry58,splitEntry o.entry59,splitEntry o.entry60,splitEntry o.entry61,splitEntry o.entry62,splitEntry o.entry63]

def unpack (s : State) : Array Entry :=
  let bits := fun (n w : Nat) => (s.regs.toNat >>> n) % 2^w
  #[⟨bits 6552 5 + 128 * bits 6557 1,bits 6362 46,bits 4888 48⟩,
    ⟨bits 6558 5 + 128 * bits 6563 1,bits 6316 46,bits 4840 48⟩,
    ⟨bits 6564 5 + 128 * bits 6569 1,bits 6270 46,bits 4792 48⟩,
    ⟨bits 6570 5 + 128 * bits 6575 1,bits 6224 46,bits 4744 48⟩,
    ⟨bits 6576 5 + 128 * bits 6581 1,bits 6178 46,bits 4696 48⟩,
    ⟨bits 6582 5 + 128 * bits 6587 1,bits 6132 46,bits 4648 48⟩,
    ⟨bits 6588 5 + 128 * bits 6593 1,bits 6086 46,bits 4600 48⟩,
    ⟨bits 6594 5 + 128 * bits 6599 1,bits 6040 46,bits 4552 48⟩,
    ⟨bits 6504 5 + 128 * bits 6509 1,bits 5994 46,bits 4504 48⟩,
    ⟨bits 6510 5 + 128 * bits 6515 1,bits 5948 46,bits 4456 48⟩,
    ⟨bits 6516 5 + 128 * bits 6521 1,bits 5902 46,bits 4408 48⟩,
    ⟨bits 6522 5 + 128 * bits 6527 1,bits 5856 46,bits 4360 48⟩,
    ⟨bits 6528 5 + 128 * bits 6533 1,bits 5810 46,bits 4312 48⟩,
    ⟨bits 6534 5 + 128 * bits 6539 1,bits 5764 46,bits 4264 48⟩,
    ⟨bits 6540 5 + 128 * bits 6545 1,bits 5718 46,bits 4216 48⟩,
    ⟨bits 6546 5 + 128 * bits 6551 1,bits 5672 46,bits 4168 48⟩,
    ⟨bits 6456 5 + 128 * bits 6461 1,bits 5626 46,bits 4120 48⟩,
    ⟨bits 6462 5 + 128 * bits 6467 1,bits 5580 46,bits 4072 48⟩,
    ⟨bits 6468 5 + 128 * bits 6473 1,bits 5534 46,bits 4024 48⟩,
    ⟨bits 6474 5 + 128 * bits 6479 1,bits 5488 46,bits 3976 48⟩,
    ⟨bits 6480 5 + 128 * bits 6485 1,bits 5442 46,bits 3928 48⟩,
    ⟨bits 6486 5 + 128 * bits 6491 1,bits 5396 46,bits 3880 48⟩,
    ⟨bits 6492 5 + 128 * bits 6497 1,bits 5350 46,bits 3832 48⟩,
    ⟨bits 6498 5 + 128 * bits 6503 1,bits 5304 46,bits 3784 48⟩,
    ⟨bits 6408 5 + 128 * bits 6413 1,bits 5258 46,bits 3736 48⟩,
    ⟨bits 6414 5 + 128 * bits 6419 1,bits 5212 46,bits 3688 48⟩,
    ⟨bits 6420 5 + 128 * bits 6425 1,bits 5166 46,bits 3640 48⟩,
    ⟨bits 6426 5 + 128 * bits 6431 1,bits 5120 46,bits 3592 48⟩,
    ⟨bits 6432 5 + 128 * bits 6437 1,bits 5074 46,bits 3544 48⟩,
    ⟨bits 6438 5 + 128 * bits 6443 1,bits 5028 46,bits 3496 48⟩,
    ⟨bits 6444 5 + 128 * bits 6449 1,bits 4982 46,bits 3448 48⟩,
    ⟨bits 6450 5 + 128 * bits 6455 1,bits 4936 46,bits 3400 48⟩,
    ⟨bits 3336 8,bits 3098 46,bits 1624 48⟩,
    ⟨bits 3344 8,bits 3052 46,bits 1576 48⟩,
    ⟨bits 3352 8,bits 3006 46,bits 1528 48⟩,
    ⟨bits 3360 8,bits 2960 46,bits 1480 48⟩,
    ⟨bits 3368 8,bits 2914 46,bits 1432 48⟩,
    ⟨bits 3376 8,bits 2868 46,bits 1384 48⟩,
    ⟨bits 3384 8,bits 2822 46,bits 1336 48⟩,
    ⟨bits 3392 8,bits 2776 46,bits 1288 48⟩,
    ⟨bits 3272 8,bits 2730 46,bits 1240 48⟩,
    ⟨bits 3280 8,bits 2684 46,bits 1192 48⟩,
    ⟨bits 3288 8,bits 2638 46,bits 1144 48⟩,
    ⟨bits 3296 8,bits 2592 46,bits 1096 48⟩,
    ⟨bits 3304 8,bits 2546 46,bits 1048 48⟩,
    ⟨bits 3312 8,bits 2500 46,bits 1000 48⟩,
    ⟨bits 3320 8,bits 2454 46,bits 952 48⟩,
    ⟨bits 3328 8,bits 2408 46,bits 904 48⟩,
    ⟨bits 3208 8,bits 2362 46,bits 856 48⟩,
    ⟨bits 3216 8,bits 2316 46,bits 808 48⟩,
    ⟨bits 3224 8,bits 2270 46,bits 760 48⟩,
    ⟨bits 3232 8,bits 2224 46,bits 712 48⟩,
    ⟨bits 3240 8,bits 2178 46,bits 664 48⟩,
    ⟨bits 3248 8,bits 2132 46,bits 616 48⟩,
    ⟨bits 3256 8,bits 2086 46,bits 568 48⟩,
    ⟨bits 3264 8,bits 2040 46,bits 520 48⟩,
    ⟨bits 3144 8,bits 1994 46,bits 472 48⟩,
    ⟨bits 3152 8,bits 1948 46,bits 424 48⟩,
    ⟨bits 3160 8,bits 1902 46,bits 376 48⟩,
    ⟨bits 3168 8,bits 1856 46,bits 328 48⟩,
    ⟨bits 3176 8,bits 1810 46,bits 280 48⟩,
    ⟨bits 3184 8,bits 1764 46,bits 232 48⟩,
    ⟨bits 3192 8,bits 1718 46,bits 184 48⟩,
    ⟨bits 3200 8,bits 1672 46,bits 136 48⟩]

def agree (s : Array Entry) (o : Outputs) (which : Nat) : Bool := Id.run do
  let obs := viewP o ++ viewA o
  for k in [:64] do
    let e := s[k]!
    let v := obs[k]!
    let base := if k < 32 then 1 else 4
    if which == 0 || which == base then
      if v.cfg != (e.cfg &&& (if k < 32 then 159 else 127)) then return false
    if (which == 0 || which == base+1) && v.addr != e.addr then return false
    if (which == 0 || which == base+2) && v.mask != e.mask then return false
  return true

def check (which : Nat) (start : State) (xs : List Inputs) : Bool := Id.run do
  let mut s := start
  let mut ref := defaults
  let mut pending := idle
  for x in xs do
    let (s',f) := Model.step s x
    if x.reset == 1 then
      ref := defaults
      pending := idle
    if !agree ref f.outputs which then return false
    s := s'
    ref := commit ref pending
    pending := if x.reset == 1 then idle else x
  return true

def directed (xs : List Inputs) := check 0 ⟨0⟩ (rst :: xs ++ [idle,idle])
def histories (which : Nat) : Prop := ∀ (s : State) (x : Inputs) (xs : List Inputs),
  x.reset = 1 → check which s (x :: xs) = true

def vec_csr_capture : List Inputs := [
  wr 0x3a0 0x2d0a0a130c004174,
  wr 0x3a2 0x2e022674121e4f14,
  wr 0x3a4 0xf1c14137256522f,
  wr 0x3a6 0x3b65012011012923,
  wr 0x3b0 0x3c7aeac6f13c3217,
  wr 0x3b1 0xbff0c7a721b48eb1,
  wr 0x3b2 0xef8a32830ded4a27,
  wr 0x3b3 0x43cf1b4431cf77fc,
  wr 0x3b4 0xa86b1dfca4b2edf7,
  wr 0x3b5 0x858c5a8180db2102,
  wr 0x3b6 0x37a90081c508610d,
  wr 0x3b7 0x1b72f9f49da7a465,
  wr 0x3b8 0xd0a9f31f262ad5b2,
  wr 0x3b9 0x6f7886f882d4be9d,
  wr 0x3ba 0xfaeb557904c9b5c1,
  wr 0x3bb 0xe3a14f3fa02a8773,
  wr 0x3bc 0x827ba63e64639f69,
  wr 0x3bd 0x2feddb5a4612b18a,
  wr 0x3be 0xd8d9166faaecc23f,
  wr 0x3bf 0x2d6da85e129c3a55,
  wr 0x3c0 0x2fb799b26e0ac5b4,
  wr 0x3c1 0x949eed8cab704ec4,
  wr 0x3c2 0xf54294c7682cee90,
  wr 0x3c3 0xab7880d18632d11e,
  wr 0x3c4 0x87188dcc25a22c0e,
  wr 0x3c5 0x3a415eccb1854a97,
  wr 0x3c6 0xd437182a935d44c9,
  wr 0x3c7 0x3b9c6979bb12f2aa,
  wr 0x3c8 0x9179eea90018b5c0,
  wr 0x3c9 0x91d90a0feba17f7,
  wr 0x3ca 0xa8bed9e24f478d23,
  wr 0x3cb 0x2a767c4cb7cb0cb2,
  wr 0x3cc 0xa4554e11122143ad,
  wr 0x3cd 0xcd192de738c6a0d6,
  wr 0x3ce 0x500d0851cd2fb66a,
  wr 0x3cf 0xb90d4324cc4d9e6d,
  wr 0x7c0 0x264d325621555856,
  wr 0x7c2 0x2835216c194c0913,
  wr 0x7c4 0x7d6b65404e755503,
  wr 0x7c6 0x247872294b60745d,
  wr 0x7c8 0x14cb1cfd1a45c247,
  wr 0x7c9 0xfcf2a371e5adcd02,
  wr 0x7ca 0xe4f99fb57f4c109d,
  wr 0x7cb 0xd714d70270502f9f,
  wr 0x7cc 0x4352ff86bf9d90d0,
  wr 0x7cd 0x5fe673c4cf0490a9,
  wr 0x7ce 0xfce6039b46dcad34,
  wr 0x7cf 0xd12d3591a25ff5e6,
  wr 0x7d0 0x2d6e6a0248164272,
  wr 0x7d1 0xd116b08db606b338,
  wr 0x7d2 0xbd305dc99fc810f6,
  wr 0x7d3 0xde8238a94f5ff0ee,
  wr 0x7d4 0x62f361fbb2e10671,
  wr 0x7d5 0x6b031547e279dc5a,
  wr 0x7d6 0x91c853e98af9505a,
  wr 0x7d7 0x9a3f77847b4730eb,
  wr 0x7d8 0x2c777b91cff56b89,
  wr 0x7d9 0xdfd6942cae54996a,
  wr 0x7da 0x6ccd6b8b2c6f2ac7,
  wr 0x7db 0x8d9c8b1660296c50,
  wr 0x7dc 0x8f539646a33f8939,
  wr 0x7dd 0xc8bd3d21818f033,
  wr 0x7de 0xaa7c5181138a4110,
  wr 0x7df 0x698eae21a787f86e,
  wr 0x7e0 0x104361e14648e18b,
  wr 0x7e1 0x988cb680c99eece7,
  wr 0x7e2 0xe465e762899742b6,
  wr 0x7e3 0x100c995ca1bd5906,
  wr 0x7e4 0x9009c4e28dbe503f,
  wr 0x7e5 0xbb290ba4729b805f,
  wr 0x7e6 0xb80331d634284618,
  wr 0x7e7 0x2350a6bc6ef6d59a]

def vec_output_map : List Inputs := [
  wr 0x3a0 0xb81fe68627eaa829,
  wr 0x3a2 0x41c8a84009443324,
  wr 0x3a4 0xb0afcdab11e798ae,
  wr 0x3a6 0xe4de76a4b3bcf02a,
  wr 0x7c0 0x391a82e0df9ef9b5,
  wr 0x7c2 0xdedeffcda588f18,
  wr 0x7c4 0x7a774271bc1a9d56,
  wr 0x7c6 0x4f95c05b3d59efa6]

def vec_no_effect : List Inputs := [
  wr 0x3b0 0x7b,
  wr 0x3a1 0x1,
  wr 0x7c7 0x2,
  wr 0x7e8 0x3,
  wr 0x3d0 0x4,
  wr 0xde4 0xea38fdb8454594d3,
  wr 0x9c4 0xa3ef0afc8156b99b,
  wr 0xaed 0xd9ff62ba01482c0b,
  wr 0xae6 0x414bdbf01f489792,
  wr 0x9c0 0xdb2ca0fdbff5ead2,
  wr 0xa88 0x30d636bbff512f73,
  wr 0x8ea 0x6c4a14ac15ab65b2,
  wr 0xe0f 0x106d3d311920c03e,
  wr 0x903 0x364bb3915ab86a1c,
  wr 0x8e8 0x9205ea9c204adc79]

def vec_reset : List Inputs := [
  wr 0x3a0 0xff,
  wr 0x7c8 0x3039,
  rst,
  idle,
  wr 0x3b0 0x1c8,
  rst,
  rst,
  idle,
  wr 0x3b0 0xb]

def vec_pmp_lock : List Inputs := [
  wr 0x3a2 0x88,
  wr 0x3b7 0x7b,
  wr 0x3b8 0x6f,
  wr 0x3a2 0x3456,
  wr 0x3a6 0x8000000000000000,
  wr 0x3cf 0x309,
  wr 0x3a6 0x0,
  wr 0x7c2 0x88,
  wr 0x7cf 0x7b,
  wr 0x7d0 0x6f,
  wr 0x7c2 0x3456,
  wr 0x7c6 0x8000000000000000,
  wr 0x7e7 0x309,
  wr 0x7c6 0x0]

def vec_pmp_cfg : List Inputs := [
  wr 0x3a0 0x7f026118100807,
  wr 0x3a2 0x7f026118100807,
  wr 0x3a4 0x7f026118100807,
  wr 0x3a6 0x7f026118100807,
  wr 0x3a0 0x88704f2b15190380,
  wr 0x3a2 0x88704f2b15190380,
  wr 0x3a4 0x88704f2b15190380,
  wr 0x3a6 0x88704f2b15190380,
  wr 0x3a0 0xffffffffffffffff,
  wr 0x3a2 0xffffffffffffffff,
  wr 0x3a4 0xffffffffffffffff,
  wr 0x3a6 0xffffffffffffffff]

def vec_pmp_addr : List Inputs := [
  wr 0x3b0 0xa3d571b5e96c9b2a,
  wr 0x3b1 0xab68897230390464,
  wr 0x3b2 0x356a245745784af1,
  wr 0x3b3 0x327afa6ad48b8114,
  wr 0x3b4 0x6f8e07526034574f,
  wr 0x3b5 0xcd06b6b9a643457e,
  wr 0x3b6 0x5d7bcfa08094bf2b,
  wr 0x3b7 0x1b6e6b9539bec,
  wr 0x3b8 0x85f3fbc23d72b825,
  wr 0x3b9 0x62b19e8e35405349,
  wr 0x3ba 0x83ca1567823d6419,
  wr 0x3bb 0xee7fa1507364082b,
  wr 0x3bc 0x5ded7110c58cb457,
  wr 0x3bd 0xdbd9b627d06b2d21,
  wr 0x3be 0x47a32edbcb7a71c3,
  wr 0x3bf 0xda25fef7ed61a337,
  wr 0x3c0 0xe2794d316df10bba,
  wr 0x3c1 0xb343e24c674829e,
  wr 0x3c2 0xf49ec3dc4afe21c8,
  wr 0x3c3 0xd00f4372eef854d9,
  wr 0x3c4 0x2235e7c73ba60fcd,
  wr 0x3c5 0xd55fe367151e6d11,
  wr 0x3c6 0xe86230950980d69c,
  wr 0x3c7 0xd9019c7c6f2fc2c,
  wr 0x3c8 0xf0ccce961fd43682,
  wr 0x3c9 0xb224e061106b33a9,
  wr 0x3ca 0xb94ade970abb396b,
  wr 0x3cb 0x63098168774d86f3,
  wr 0x3cc 0x47fda711662eeaca,
  wr 0x3cd 0x64553327b98f66a9,
  wr 0x3ce 0xaa7a742adf8ac70e,
  wr 0x3cf 0xdd86267767ff50c5,
  wr 0x3a2 0x88,
  wr 0x3b7 0x0,
  wr 0x3b8 0x0,
  wr 0x3cf 0xffffffffffffffff]

def vec_pmp_mask : List Inputs := [
  wr 0x3b0 0x0,
  wr 0x3a0 0x0,
  wr 0x3b0 0x1000,
  wr 0x3b0 0x201,
  wr 0x3a0 0x8,
  wr 0x3b0 0x1001,
  wr 0x3b0 0x3fffffffffff,
  wr 0x3a0 0x10,
  wr 0x3b0 0x1002,
  wr 0x3b0 0x3ff,
  wr 0x3a0 0x18,
  wr 0x3b0 0x1003]

def vec_pma_cfg : List Inputs := [
  wr 0x7c0 0x7f026118100807,
  wr 0x7c2 0x7f026118100807,
  wr 0x7c4 0x7f026118100807,
  wr 0x7c6 0x7f026118100807,
  wr 0x7c0 0x88704f2b15190380,
  wr 0x7c2 0x88704f2b15190380,
  wr 0x7c4 0x88704f2b15190380,
  wr 0x7c6 0x88704f2b15190380,
  wr 0x7c0 0xffffffffffffffff,
  wr 0x7c2 0xffffffffffffffff,
  wr 0x7c4 0xffffffffffffffff,
  wr 0x7c6 0xffffffffffffffff]

def vec_pma_addr : List Inputs := [
  wr 0x7c8 0xae018b10e9b7bce9,
  wr 0x7c9 0xe7aba9a8ec33aba2,
  wr 0x7ca 0x166d06c9df91726b,
  wr 0x7cb 0x7cd11b78fae3c40b,
  wr 0x7cc 0x7f374d6d8c038cc7,
  wr 0x7cd 0x99081e34220aa9a5,
  wr 0x7ce 0xb492c5893e1ca91c,
  wr 0x7cf 0x17966248c0652482,
  wr 0x7d0 0xb846ef4386d7ad4c,
  wr 0x7d1 0x2a71d38d032f24db,
  wr 0x7d2 0xe1f0d6672f898683,
  wr 0x7d3 0x166e0af6ee320aff,
  wr 0x7d4 0xbec537d19ef0f732,
  wr 0x7d5 0x28e2798f98c93f1b,
  wr 0x7d6 0x4bcae310ce69a5de,
  wr 0x7d7 0xba1dabc4056ec98d,
  wr 0x7d8 0x57ad1f13fd48fd39,
  wr 0x7d9 0x68475ad9af26b87c,
  wr 0x7da 0x5625d54eb693fb3d,
  wr 0x7db 0xd3754d900c676988,
  wr 0x7dc 0x91ba8b678b5d0429,
  wr 0x7dd 0xacbd657fbe552072,
  wr 0x7de 0xbafa2d89ce3ba7a3,
  wr 0x7df 0x6cc011e3fa0618d7,
  wr 0x7e0 0x793843ab9be879f9,
  wr 0x7e1 0x27131a219ddcd0e7,
  wr 0x7e2 0xdae3e3ab7593dfbf,
  wr 0x7e3 0x5647739f470069b6,
  wr 0x7e4 0xf4c77a4fdf0f2db3,
  wr 0x7e5 0xc3a72f648b861918,
  wr 0x7e6 0xe48a35b847afca4,
  wr 0x7e7 0xbd47fbbcaa0f6e4c,
  wr 0x7c2 0x88,
  wr 0x7cf 0x0,
  wr 0x7d0 0x0,
  wr 0x7e7 0xffffffffffffffff]

def vec_pma_mask : List Inputs := [
  wr 0x7c8 0x0,
  wr 0x7c0 0x0,
  wr 0x7c8 0x1000,
  wr 0x7c8 0x201,
  wr 0x7c0 0x8,
  wr 0x7c8 0x1001,
  wr 0x7c8 0x3fffffffffff,
  wr 0x7c0 0x10,
  wr 0x7c8 0x1002,
  wr 0x7c8 0x3ff,
  wr 0x7c0 0x18,
  wr 0x7c8 0x1003]

def vec_cover_boundary : List Inputs := [
  wr 0x3a0 0x0,
  wr 0x3a2 0x0,
  wr 0x3a4 0x0,
  wr 0x3a6 0x0,
  wr 0x3a0 0x202020202020202,
  wr 0x3a2 0x202020202020202,
  wr 0x3a4 0x202020202020202,
  wr 0x3a6 0x202020202020202,
  wr 0x3a0 0x808080808080808,
  wr 0x3a2 0x808080808080808,
  wr 0x3a4 0x808080808080808,
  wr 0x3a6 0x808080808080808,
  wr 0x3a0 0x1010101010101010,
  wr 0x3a2 0x1010101010101010,
  wr 0x3a4 0x1010101010101010,
  wr 0x3a6 0x1010101010101010,
  wr 0x3a0 0x1818181818181818,
  wr 0x3a2 0x1818181818181818,
  wr 0x3a4 0x1818181818181818,
  wr 0x3a6 0x1818181818181818,
  wr 0x3a0 0xffffffffffffffff,
  wr 0x3a2 0xffffffffffffffff,
  wr 0x3a4 0xffffffffffffffff,
  wr 0x3a6 0xffffffffffffffff,
  wr 0x3a0 0x0,
  wr 0x3a2 0x0,
  wr 0x3a4 0x0,
  wr 0x3a6 0x0,
  wr 0x3a0 0x808080808080808,
  wr 0x3a2 0x808080808080808,
  wr 0x3a4 0x808080808080808,
  wr 0x3a6 0x808080808080808,
  wr 0x3a0 0x1010101010101010,
  wr 0x3a2 0x1010101010101010,
  wr 0x3a4 0x1010101010101010,
  wr 0x3a6 0x1010101010101010,
  wr 0x3a0 0x1818181818181818,
  wr 0x3a2 0x1818181818181818,
  wr 0x3a4 0x1818181818181818,
  wr 0x3a6 0x1818181818181818]
end Ref

namespace RTL2LeanGoals
/-- [FG-API/FC-CSR-CONTRACT/CK-CSR-CAPTURE] 定向 75 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_csr_capture_vectors : Prop := Ref.directed Ref.vec_csr_capture = true

/-- [FG-API/FC-CSR-CONTRACT/CK-CSR-CAPTURE] 全称：任意初态及复位开始的任意输入历史，按规格核对 CSR-CAPTURE -/
def goal_csr_capture_all : Prop := Ref.histories 0

/-- [FG-API/FC-OUTPUT-MAP/CK-OUTPUT-MAP] 定向 11 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_output_map_vectors : Prop := Ref.directed Ref.vec_output_map = true

/-- [FG-API/FC-OUTPUT-MAP/CK-OUTPUT-MAP] 全称：任意初态及复位开始的任意输入历史，按规格核对 OUTPUT-MAP -/
def goal_output_map_all : Prop := ∀ (s : Model.State) (x : Model.Inputs), Ref.agree (if x.reset == 1 then Ref.defaults else Ref.unpack s) (Model.step s x).2.outputs 0 = true

/-- [FG-API/FC-CSR-CONTRACT/CK-NO-EFFECT] 定向 18 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_no_effect_vectors : Prop := Ref.directed Ref.vec_no_effect = true

/-- [FG-API/FC-CSR-CONTRACT/CK-NO-EFFECT] 全称：任意初态及复位开始的任意输入历史，按规格核对 NO-EFFECT -/
def goal_no_effect_all : Prop := Ref.histories 0

/-- [FG-RECOVERY/FC-RESET-RECOVERY/CK-RESET] 定向 12 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_reset_vectors : Prop := Ref.directed Ref.vec_reset = true

/-- [FG-RECOVERY/FC-RESET-RECOVERY/CK-RESET] 全称：任意初态及复位开始的任意输入历史，按规格核对 RESET -/
def goal_reset_all : Prop := Ref.histories 0 ∧ ∀ (s : Model.State) (x : Model.Inputs), x.reset = 1 → Ref.agree Ref.defaults (Model.settle s x).2 0 = true

/-- [FG-LOCK/FC-LOCK-IMMUTABILITY/CK-PMP-LOCK] 定向 17 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pmp_lock_vectors : Prop := Ref.directed Ref.vec_pmp_lock = true

/-- [FG-LOCK/FC-LOCK-IMMUTABILITY/CK-PMP-LOCK] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMP-LOCK -/
def goal_pmp_lock_all : Prop := Ref.histories 0

/-- [FG-CORE/FC-PMP-CONFIG/CK-PMP-CFG] 定向 15 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pmp_cfg_vectors : Prop := Ref.directed Ref.vec_pmp_cfg = true

/-- [FG-CORE/FC-PMP-CONFIG/CK-PMP-CFG] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMP-CFG -/
def goal_pmp_cfg_all : Prop := Ref.histories 1

/-- [FG-CORE/FC-PMP-CONFIG/CK-PMP-ADDR] 定向 39 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pmp_addr_vectors : Prop := Ref.directed Ref.vec_pmp_addr = true

/-- [FG-CORE/FC-PMP-CONFIG/CK-PMP-ADDR] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMP-ADDR -/
def goal_pmp_addr_all : Prop := Ref.histories 2

/-- [FG-MASK/FC-RANGE-MASK/CK-PMP-MASK] 定向 15 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pmp_mask_vectors : Prop := Ref.directed Ref.vec_pmp_mask = true

/-- [FG-MASK/FC-RANGE-MASK/CK-PMP-MASK] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMP-MASK -/
def goal_pmp_mask_all : Prop := Ref.histories 3

/-- [FG-CORE/FC-PMA-CONFIG/CK-PMA-CFG] 定向 15 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pma_cfg_vectors : Prop := Ref.directed Ref.vec_pma_cfg = true

/-- [FG-CORE/FC-PMA-CONFIG/CK-PMA-CFG] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMA-CFG -/
def goal_pma_cfg_all : Prop := Ref.histories 4

/-- [FG-CORE/FC-PMA-CONFIG/CK-PMA-ADDR] 定向 39 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pma_addr_vectors : Prop := Ref.directed Ref.vec_pma_addr = true

/-- [FG-CORE/FC-PMA-CONFIG/CK-PMA-ADDR] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMA-ADDR -/
def goal_pma_addr_all : Prop := Ref.histories 5

/-- [FG-MASK/FC-RANGE-MASK/CK-PMA-MASK] 定向 15 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_pma_mask_vectors : Prop := Ref.directed Ref.vec_pma_mask = true

/-- [FG-MASK/FC-RANGE-MASK/CK-PMA-MASK] 全称：任意初态及复位开始的任意输入历史，按规格核对 PMA-MASK -/
def goal_pma_mask_all : Prop := Ref.histories 6

/-- [FG-CORE/FC-PMP-CONFIG/CK-COVER-BOUNDARY] 定向 43 拍，按两拍事务参考逐拍核对 480 端口（非全称） -/
def goal_cover_boundary_vectors : Prop := Ref.directed Ref.vec_cover_boundary = true
end RTL2LeanGoals
