import «PTWFilter»
import Lean

open Lean

namespace Verification

/-- Lift an initial fact and one-step preservation to every formal timestep. -/
theorem invariantAt (inv : Model.State → Prop) (s : Model.State) (u : Nat → Model.Inputs)
    (base : inv s) (preserve : ∀ t i, inv t → inv (Model.step t i).1) (n : Nat) :
    inv (Model.stateAt s u n) := by
  induction n with
  | zero => exact base
  | succ k ih => exact preserve _ _ ih

/-- A commuting one-step diagram gives equality at every trace prefix. -/
def abstractAt {α : Type} (advance : α → Model.Inputs → α)
    (initial : α) (u : Nat → Model.Inputs) : Nat → α
  | 0 => initial
  | n+1 => advance (abstractAt advance initial u n) (u n)

theorem refinesAt {α : Type} (observe : Model.State → α) (advance : α → Model.Inputs → α)
    (commute : ∀ t i, observe (Model.step t i).1 = advance (observe t) i)
    (s : Model.State) (u : Nat → Model.Inputs) (n : Nat) :
    observe (Model.stateAt s u n) = abstractAt advance (observe s) u n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Model.stateAt, commute, ih, abstractAt]

-- The converter substitutes the concrete register width and the input codec.
structure Trace where
  initial : BitVec 1090 := 0
  inputs : List Model.Inputs

def Trace.frames (trace : Trace) : List Model.Frame :=
  Model.runPrefix (Model.initialState trace.initial) trace.inputs

def Trace.admissibleFrames (trace : Trace) : List Model.Frame :=
  trace.frames.takeWhile Model.assumes

def Trace.firstEvent (trace : Trace) (index : Nat) (event : RTL2Lean.Event) : Option Nat :=
  trace.admissibleFrames.findIdx? (fun frame => frame.events[index]? == some event)

def Trace.verifies (trace : Trace) (index cycle : Nat) (event : RTL2Lean.Event) : Bool :=
  trace.firstEvent index event == some cycle

def bitsJson (value : Nat) : Json :=
  toJson ("0x" ++ String.mk (Nat.toDigits 16 value))

def initialWordAt (positions : Array Nat) (word : Nat) : Nat :=
  (positions.foldl (fun (index, encoded) position =>
    (index + 1, encoded + (((word >>> index) % 2) <<< position))) (0, 0)).2

private def freeChunk_0 : Array Nat := #[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 101, 102, 103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118, 119, 120, 121, 122, 123, 124, 125, 126, 127, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142, 143, 144, 145, 146, 147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159, 160, 161, 162, 163, 164, 165, 166, 167, 168, 169, 170, 171, 172, 173, 174, 175, 176, 177, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 188, 189, 190, 191, 192, 193, 194, 195, 196, 197, 198, 199, 200, 201, 202, 203, 204, 205, 206, 207, 208, 209, 210, 211, 212, 213, 214, 215, 216, 217, 218, 219, 220, 221, 222, 223, 224, 225, 226, 227, 228, 229, 230, 231, 232, 233, 234, 235, 236, 237, 238, 239, 240, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 251, 252, 253, 254, 255]

private def freeChunk_1 : Array Nat := #[256, 257, 258, 259, 260, 261, 262, 263, 264, 265, 266, 267, 268, 269, 270, 271, 272, 273, 274, 275, 276, 277, 278, 279, 280, 281, 282, 283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 293, 294, 295, 296, 297, 298, 299, 300, 301, 302, 303, 304, 305, 306, 307, 308, 309, 310, 311, 312, 313, 314, 315, 316, 317, 318, 319, 320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361, 362, 363, 364, 365, 366, 367, 368, 369, 370, 371, 372, 373, 374, 375, 376, 377, 378, 379, 380, 381, 382, 383, 384, 385, 386, 387, 388, 389, 390, 391, 392, 393, 394, 395, 396, 397, 398, 399, 400, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 411, 412, 413, 414, 415, 416, 417, 418, 419, 420, 421, 422, 423, 424, 425, 426, 427, 428, 429, 430, 431, 432, 433, 434, 435, 436, 437, 438, 439, 440, 441, 442, 443, 444, 445, 446, 447, 448, 449, 450, 451, 452, 453, 454, 455, 456, 457, 458, 459, 460, 461, 462, 463, 464, 465, 466, 467, 468, 469, 470, 471, 472, 473, 474, 475, 476, 477, 478, 479, 480, 481, 482, 483, 484, 485, 486, 487, 488, 489, 490, 491, 492, 493, 494, 495, 496, 497, 498, 499, 500, 501, 502, 503, 504, 505, 506, 507, 508, 509, 510, 511]

private def freeChunk_2 : Array Nat := #[512, 513, 514, 515, 516, 517, 518, 519, 520, 521, 522, 523, 524, 525, 526, 527, 528, 529, 530, 531, 532, 533, 534, 535, 536, 537, 538, 539, 540, 541, 542, 543, 544, 545, 546, 547, 548, 549, 550, 551, 552, 553, 554, 555, 556, 557, 558, 559, 560, 561, 562, 563, 564, 565, 566, 567, 568, 569, 570, 571, 572, 573, 574, 575, 576, 577, 578, 579, 580, 581, 582, 583, 584, 585, 586, 587, 588, 589, 590, 591, 592, 593, 594, 595, 596, 597, 598, 599, 600, 601, 602, 603, 604, 605, 606, 607, 608, 609, 610, 611, 612, 613, 614, 615, 616, 617, 618, 619, 620, 621, 622, 623, 624, 625, 626, 627, 628, 629, 630, 631, 632, 633, 634, 635, 636, 637, 638, 639, 640, 641, 642, 643, 644, 645, 646, 647, 648, 649, 650, 651, 652, 653, 654, 655, 656, 657, 658, 659, 660, 661, 662, 663, 664, 665, 666, 667, 668, 669, 670, 671, 672, 673, 674, 675, 676, 677, 678, 679, 680, 681, 682, 683, 684, 685, 686, 687, 688, 689, 690, 691, 692, 693, 694, 695, 696, 697, 698, 699, 700, 701, 702, 703, 704, 705, 706, 707, 708, 709, 710, 711, 712, 713, 714, 715, 716, 717, 718, 719, 720, 721, 722, 723, 724, 725, 726, 727, 728, 729, 730, 731, 732, 733, 734, 735, 736, 737, 738, 739, 740, 741, 742, 743, 744, 745, 746, 747, 748, 749, 750, 751, 752, 753, 754, 755, 756, 757, 758, 759, 760, 761, 762, 763, 764, 765, 766, 767]

private def freeChunk_3 : Array Nat := #[768, 769, 770, 771, 772, 773, 774, 775, 776, 777, 778, 779, 780, 781, 782, 783, 784, 785, 786, 787, 788, 789, 790, 791, 792, 793, 794, 795, 796, 797, 798, 799, 800, 801, 802, 803, 804, 805, 806, 807, 808, 809, 810, 811, 812, 813, 814, 815, 816, 817, 818, 819, 820, 821, 822, 823, 824, 825, 826, 827, 828, 829, 830, 831, 832, 833, 834, 835, 836, 837, 838, 839, 840, 841, 842, 843, 844, 845, 846, 847, 848, 849, 850, 851, 852, 853, 854, 855, 856, 857, 858, 859, 860, 861, 862, 863, 864, 865, 866, 867, 868, 869, 870, 871, 872, 873, 874, 875, 876, 877, 878, 879, 880, 881, 882, 883, 884, 885, 886, 887, 888, 889, 890, 891, 892, 893, 894, 895, 896, 897, 898, 899, 900, 901, 902, 903, 904, 905, 906, 907, 908, 909, 910, 911, 912, 913, 914, 915, 916, 917, 918, 919, 920, 921, 922, 923, 924, 925, 926, 927, 928, 929, 930, 931, 932, 933, 934, 935, 936, 937, 938, 939, 940, 941, 942, 943, 944, 945, 946, 947, 948, 949, 950, 951, 952, 953, 954, 955, 956, 957, 958, 959, 960, 961, 962, 963, 964, 965, 966, 967, 968, 969, 970, 971, 972, 973, 974, 975, 976, 977, 978, 979, 980, 981, 982, 983, 984, 985, 986, 987, 988, 989, 990, 991, 992, 993, 994, 995, 996, 997, 998, 999, 1000, 1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010, 1011, 1012, 1013, 1014, 1015, 1016, 1017, 1018, 1019, 1020, 1021, 1022, 1023]

private def freeChunk_4 : Array Nat := #[1024, 1025, 1026, 1027, 1028, 1029, 1030, 1031, 1032, 1033, 1034, 1035, 1036, 1037, 1038, 1039, 1040, 1041, 1042, 1043, 1044, 1045, 1046, 1047, 1048, 1049, 1050, 1051, 1058, 1059, 1060, 1061, 1062, 1063, 1064, 1065, 1066, 1067, 1068, 1069, 1070, 1071, 1072, 1073, 1074, 1075, 1076, 1077, 1078, 1079, 1080, 1081, 1082, 1083, 1084, 1085, 1086, 1087, 1088, 1089]

def inputWidth : Nat := 366
def freeInitialBits : Nat := 1084
def initialFromWord (word : Nat) : BitVec 1090 := BitVec.ofNat _ (initialWordAt freeChunk_0 (word >>> 0) |||
    initialWordAt freeChunk_1 (word >>> 256) |||
    initialWordAt freeChunk_2 (word >>> 512) |||
    initialWordAt freeChunk_3 (word >>> 768) |||
    initialWordAt freeChunk_4 (word >>> 1024))
def inputFromWord (word : Nat) : Model.Inputs := {
  «io_csr_hgatp_changed» := BitVec.ofNat _ (word >>> 0)
  «io_csr_hgatp_vmid» := BitVec.ofNat _ (word >>> 1)
  «io_csr_priv_virt_changed» := BitVec.ofNat _ (word >>> 17)
  «io_csr_satp_asid» := BitVec.ofNat _ (word >>> 18)
  «io_csr_satp_changed» := BitVec.ofNat _ (word >>> 34)
  «io_csr_vsatp_asid» := BitVec.ofNat _ (word >>> 35)
  «io_csr_vsatp_changed» := BitVec.ofNat _ (word >>> 51)
  «io_ptw_req_0_ready» := BitVec.ofNat _ (word >>> 52)
  «io_ptw_resp_bits_s1_addr_low» := BitVec.ofNat _ (word >>> 53)
  «io_ptw_resp_bits_s1_af» := BitVec.ofNat _ (word >>> 56)
  «io_ptw_resp_bits_s1_entry_asid» := BitVec.ofNat _ (word >>> 57)
  «io_ptw_resp_bits_s1_entry_level» := BitVec.ofNat _ (word >>> 73)
  «io_ptw_resp_bits_s1_entry_n» := BitVec.ofNat _ (word >>> 75)
  «io_ptw_resp_bits_s1_entry_pbmt» := BitVec.ofNat _ (word >>> 76)
  «io_ptw_resp_bits_s1_entry_perm_a» := BitVec.ofNat _ (word >>> 78)
  «io_ptw_resp_bits_s1_entry_perm_d» := BitVec.ofNat _ (word >>> 79)
  «io_ptw_resp_bits_s1_entry_perm_g» := BitVec.ofNat _ (word >>> 80)
  «io_ptw_resp_bits_s1_entry_perm_r» := BitVec.ofNat _ (word >>> 81)
  «io_ptw_resp_bits_s1_entry_perm_u» := BitVec.ofNat _ (word >>> 82)
  «io_ptw_resp_bits_s1_entry_perm_w» := BitVec.ofNat _ (word >>> 83)
  «io_ptw_resp_bits_s1_entry_perm_x» := BitVec.ofNat _ (word >>> 84)
  «io_ptw_resp_bits_s1_entry_ppn» := BitVec.ofNat _ (word >>> 85)
  «io_ptw_resp_bits_s1_entry_tag» := BitVec.ofNat _ (word >>> 126)
  «io_ptw_resp_bits_s1_entry_v» := BitVec.ofNat _ (word >>> 161)
  «io_ptw_resp_bits_s1_entry_vmid» := BitVec.ofNat _ (word >>> 162)
  «io_ptw_resp_bits_s1_pf» := BitVec.ofNat _ (word >>> 176)
  «io_ptw_resp_bits_s1_ppn_low_0» := BitVec.ofNat _ (word >>> 177)
  «io_ptw_resp_bits_s1_ppn_low_1» := BitVec.ofNat _ (word >>> 180)
  «io_ptw_resp_bits_s1_ppn_low_2» := BitVec.ofNat _ (word >>> 183)
  «io_ptw_resp_bits_s1_ppn_low_3» := BitVec.ofNat _ (word >>> 186)
  «io_ptw_resp_bits_s1_ppn_low_4» := BitVec.ofNat _ (word >>> 189)
  «io_ptw_resp_bits_s1_ppn_low_5» := BitVec.ofNat _ (word >>> 192)
  «io_ptw_resp_bits_s1_ppn_low_6» := BitVec.ofNat _ (word >>> 195)
  «io_ptw_resp_bits_s1_ppn_low_7» := BitVec.ofNat _ (word >>> 198)
  «io_ptw_resp_bits_s1_pteidx_0» := BitVec.ofNat _ (word >>> 201)
  «io_ptw_resp_bits_s1_pteidx_1» := BitVec.ofNat _ (word >>> 202)
  «io_ptw_resp_bits_s1_pteidx_2» := BitVec.ofNat _ (word >>> 203)
  «io_ptw_resp_bits_s1_pteidx_3» := BitVec.ofNat _ (word >>> 204)
  «io_ptw_resp_bits_s1_pteidx_4» := BitVec.ofNat _ (word >>> 205)
  «io_ptw_resp_bits_s1_pteidx_5» := BitVec.ofNat _ (word >>> 206)
  «io_ptw_resp_bits_s1_pteidx_6» := BitVec.ofNat _ (word >>> 207)
  «io_ptw_resp_bits_s1_pteidx_7» := BitVec.ofNat _ (word >>> 208)
  «io_ptw_resp_bits_s1_valididx_0» := BitVec.ofNat _ (word >>> 209)
  «io_ptw_resp_bits_s1_valididx_1» := BitVec.ofNat _ (word >>> 210)
  «io_ptw_resp_bits_s1_valididx_2» := BitVec.ofNat _ (word >>> 211)
  «io_ptw_resp_bits_s1_valididx_3» := BitVec.ofNat _ (word >>> 212)
  «io_ptw_resp_bits_s1_valididx_4» := BitVec.ofNat _ (word >>> 213)
  «io_ptw_resp_bits_s1_valididx_5» := BitVec.ofNat _ (word >>> 214)
  «io_ptw_resp_bits_s1_valididx_6» := BitVec.ofNat _ (word >>> 215)
  «io_ptw_resp_bits_s1_valididx_7» := BitVec.ofNat _ (word >>> 216)
  «io_ptw_resp_bits_s2_entry_level» := BitVec.ofNat _ (word >>> 217)
  «io_ptw_resp_bits_s2_entry_n» := BitVec.ofNat _ (word >>> 219)
  «io_ptw_resp_bits_s2_entry_pbmt» := BitVec.ofNat _ (word >>> 220)
  «io_ptw_resp_bits_s2_entry_perm_a» := BitVec.ofNat _ (word >>> 222)
  «io_ptw_resp_bits_s2_entry_perm_d» := BitVec.ofNat _ (word >>> 223)
  «io_ptw_resp_bits_s2_entry_perm_r» := BitVec.ofNat _ (word >>> 224)
  «io_ptw_resp_bits_s2_entry_perm_w» := BitVec.ofNat _ (word >>> 225)
  «io_ptw_resp_bits_s2_entry_perm_x» := BitVec.ofNat _ (word >>> 226)
  «io_ptw_resp_bits_s2_entry_ppn» := BitVec.ofNat _ (word >>> 227)
  «io_ptw_resp_bits_s2_entry_tag» := BitVec.ofNat _ (word >>> 265)
  «io_ptw_resp_bits_s2_entry_vmid» := BitVec.ofNat _ (word >>> 303)
  «io_ptw_resp_bits_s2_gaf» := BitVec.ofNat _ (word >>> 317)
  «io_ptw_resp_bits_s2_gpf» := BitVec.ofNat _ (word >>> 318)
  «io_ptw_resp_bits_s2xlate» := BitVec.ofNat _ (word >>> 319)
  «io_ptw_resp_valid» := BitVec.ofNat _ (word >>> 321)
  «io_sfence_valid» := BitVec.ofNat _ (word >>> 322)
  «io_tlb_req_0_bits_getGpa» := BitVec.ofNat _ (word >>> 323)
  «io_tlb_req_0_bits_s2xlate» := BitVec.ofNat _ (word >>> 324)
  «io_tlb_req_0_bits_vpn» := BitVec.ofNat _ (word >>> 326)
  «io_tlb_req_0_valid» := BitVec.ofNat _ (word >>> 364)
  «reset» := BitVec.ofNat _ (word >>> 365)
}
def inputJson (value : Model.Inputs) : Json := Json.mkObj [("io_csr_hgatp_changed", bitsJson value.«io_csr_hgatp_changed».toNat), ("io_csr_hgatp_vmid", bitsJson value.«io_csr_hgatp_vmid».toNat), ("io_csr_priv_virt_changed", bitsJson value.«io_csr_priv_virt_changed».toNat), ("io_csr_satp_asid", bitsJson value.«io_csr_satp_asid».toNat), ("io_csr_satp_changed", bitsJson value.«io_csr_satp_changed».toNat), ("io_csr_vsatp_asid", bitsJson value.«io_csr_vsatp_asid».toNat), ("io_csr_vsatp_changed", bitsJson value.«io_csr_vsatp_changed».toNat), ("io_ptw_req_0_ready", bitsJson value.«io_ptw_req_0_ready».toNat), ("io_ptw_resp_bits_s1_addr_low", bitsJson value.«io_ptw_resp_bits_s1_addr_low».toNat), ("io_ptw_resp_bits_s1_af", bitsJson value.«io_ptw_resp_bits_s1_af».toNat), ("io_ptw_resp_bits_s1_entry_asid", bitsJson value.«io_ptw_resp_bits_s1_entry_asid».toNat), ("io_ptw_resp_bits_s1_entry_level", bitsJson value.«io_ptw_resp_bits_s1_entry_level».toNat), ("io_ptw_resp_bits_s1_entry_n", bitsJson value.«io_ptw_resp_bits_s1_entry_n».toNat), ("io_ptw_resp_bits_s1_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s1_entry_pbmt».toNat), ("io_ptw_resp_bits_s1_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_a».toNat), ("io_ptw_resp_bits_s1_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_d».toNat), ("io_ptw_resp_bits_s1_entry_perm_g", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_g».toNat), ("io_ptw_resp_bits_s1_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_r».toNat), ("io_ptw_resp_bits_s1_entry_perm_u", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_u».toNat), ("io_ptw_resp_bits_s1_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_w».toNat), ("io_ptw_resp_bits_s1_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s1_entry_perm_x».toNat), ("io_ptw_resp_bits_s1_entry_ppn", bitsJson value.«io_ptw_resp_bits_s1_entry_ppn».toNat), ("io_ptw_resp_bits_s1_entry_tag", bitsJson value.«io_ptw_resp_bits_s1_entry_tag».toNat), ("io_ptw_resp_bits_s1_entry_v", bitsJson value.«io_ptw_resp_bits_s1_entry_v».toNat), ("io_ptw_resp_bits_s1_entry_vmid", bitsJson value.«io_ptw_resp_bits_s1_entry_vmid».toNat), ("io_ptw_resp_bits_s1_pf", bitsJson value.«io_ptw_resp_bits_s1_pf».toNat), ("io_ptw_resp_bits_s1_ppn_low_0", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_0».toNat), ("io_ptw_resp_bits_s1_ppn_low_1", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_1».toNat), ("io_ptw_resp_bits_s1_ppn_low_2", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_2».toNat), ("io_ptw_resp_bits_s1_ppn_low_3", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_3».toNat), ("io_ptw_resp_bits_s1_ppn_low_4", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_4».toNat), ("io_ptw_resp_bits_s1_ppn_low_5", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_5».toNat), ("io_ptw_resp_bits_s1_ppn_low_6", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_6».toNat), ("io_ptw_resp_bits_s1_ppn_low_7", bitsJson value.«io_ptw_resp_bits_s1_ppn_low_7».toNat), ("io_ptw_resp_bits_s1_pteidx_0", bitsJson value.«io_ptw_resp_bits_s1_pteidx_0».toNat), ("io_ptw_resp_bits_s1_pteidx_1", bitsJson value.«io_ptw_resp_bits_s1_pteidx_1».toNat), ("io_ptw_resp_bits_s1_pteidx_2", bitsJson value.«io_ptw_resp_bits_s1_pteidx_2».toNat), ("io_ptw_resp_bits_s1_pteidx_3", bitsJson value.«io_ptw_resp_bits_s1_pteidx_3».toNat), ("io_ptw_resp_bits_s1_pteidx_4", bitsJson value.«io_ptw_resp_bits_s1_pteidx_4».toNat), ("io_ptw_resp_bits_s1_pteidx_5", bitsJson value.«io_ptw_resp_bits_s1_pteidx_5».toNat), ("io_ptw_resp_bits_s1_pteidx_6", bitsJson value.«io_ptw_resp_bits_s1_pteidx_6».toNat), ("io_ptw_resp_bits_s1_pteidx_7", bitsJson value.«io_ptw_resp_bits_s1_pteidx_7».toNat), ("io_ptw_resp_bits_s1_valididx_0", bitsJson value.«io_ptw_resp_bits_s1_valididx_0».toNat), ("io_ptw_resp_bits_s1_valididx_1", bitsJson value.«io_ptw_resp_bits_s1_valididx_1».toNat), ("io_ptw_resp_bits_s1_valididx_2", bitsJson value.«io_ptw_resp_bits_s1_valididx_2».toNat), ("io_ptw_resp_bits_s1_valididx_3", bitsJson value.«io_ptw_resp_bits_s1_valididx_3».toNat), ("io_ptw_resp_bits_s1_valididx_4", bitsJson value.«io_ptw_resp_bits_s1_valididx_4».toNat), ("io_ptw_resp_bits_s1_valididx_5", bitsJson value.«io_ptw_resp_bits_s1_valididx_5».toNat), ("io_ptw_resp_bits_s1_valididx_6", bitsJson value.«io_ptw_resp_bits_s1_valididx_6».toNat), ("io_ptw_resp_bits_s1_valididx_7", bitsJson value.«io_ptw_resp_bits_s1_valididx_7».toNat), ("io_ptw_resp_bits_s2_entry_level", bitsJson value.«io_ptw_resp_bits_s2_entry_level».toNat), ("io_ptw_resp_bits_s2_entry_n", bitsJson value.«io_ptw_resp_bits_s2_entry_n».toNat), ("io_ptw_resp_bits_s2_entry_pbmt", bitsJson value.«io_ptw_resp_bits_s2_entry_pbmt».toNat), ("io_ptw_resp_bits_s2_entry_perm_a", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_a».toNat), ("io_ptw_resp_bits_s2_entry_perm_d", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_d».toNat), ("io_ptw_resp_bits_s2_entry_perm_r", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_r».toNat), ("io_ptw_resp_bits_s2_entry_perm_w", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_w».toNat), ("io_ptw_resp_bits_s2_entry_perm_x", bitsJson value.«io_ptw_resp_bits_s2_entry_perm_x».toNat), ("io_ptw_resp_bits_s2_entry_ppn", bitsJson value.«io_ptw_resp_bits_s2_entry_ppn».toNat), ("io_ptw_resp_bits_s2_entry_tag", bitsJson value.«io_ptw_resp_bits_s2_entry_tag».toNat), ("io_ptw_resp_bits_s2_entry_vmid", bitsJson value.«io_ptw_resp_bits_s2_entry_vmid».toNat), ("io_ptw_resp_bits_s2_gaf", bitsJson value.«io_ptw_resp_bits_s2_gaf».toNat), ("io_ptw_resp_bits_s2_gpf", bitsJson value.«io_ptw_resp_bits_s2_gpf».toNat), ("io_ptw_resp_bits_s2xlate", bitsJson value.«io_ptw_resp_bits_s2xlate».toNat), ("io_ptw_resp_valid", bitsJson value.«io_ptw_resp_valid».toNat), ("io_sfence_valid", bitsJson value.«io_sfence_valid».toNat), ("io_tlb_req_0_bits_getGpa", bitsJson value.«io_tlb_req_0_bits_getGpa».toNat), ("io_tlb_req_0_bits_s2xlate", bitsJson value.«io_tlb_req_0_bits_s2xlate».toNat), ("io_tlb_req_0_bits_vpn", bitsJson value.«io_tlb_req_0_bits_vpn».toNat), ("io_tlb_req_0_valid", bitsJson value.«io_tlb_req_0_valid».toNat), ("reset", bitsJson value.«reset».toNat)]
def outputJson (value : Model.Outputs) : Json := Json.mkObj [("io_ptw_req_0_bits_s2xlate", bitsJson value.«io_ptw_req_0_bits_s2xlate».toNat), ("io_ptw_req_0_bits_vpn", bitsJson value.«io_ptw_req_0_bits_vpn».toNat), ("io_ptw_req_0_valid", bitsJson value.«io_ptw_req_0_valid».toNat), ("io_tlb_req_0_ready", bitsJson value.«io_tlb_req_0_ready».toNat), ("io_tlb_resp_bits_data_getGpa", bitsJson value.«io_tlb_resp_bits_data_getGpa».toNat), ("io_tlb_resp_bits_data_s1_addr_low", bitsJson value.«io_tlb_resp_bits_data_s1_addr_low».toNat), ("io_tlb_resp_bits_data_s1_af", bitsJson value.«io_tlb_resp_bits_data_s1_af».toNat), ("io_tlb_resp_bits_data_s1_entry_asid", bitsJson value.«io_tlb_resp_bits_data_s1_entry_asid».toNat), ("io_tlb_resp_bits_data_s1_entry_level", bitsJson value.«io_tlb_resp_bits_data_s1_entry_level».toNat), ("io_tlb_resp_bits_data_s1_entry_n", bitsJson value.«io_tlb_resp_bits_data_s1_entry_n».toNat), ("io_tlb_resp_bits_data_s1_entry_pbmt", bitsJson value.«io_tlb_resp_bits_data_s1_entry_pbmt».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_a", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_a».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_d", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_d».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_g", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_g».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_r", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_r».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_u", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_u».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_w", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_w».toNat), ("io_tlb_resp_bits_data_s1_entry_perm_x", bitsJson value.«io_tlb_resp_bits_data_s1_entry_perm_x».toNat), ("io_tlb_resp_bits_data_s1_entry_ppn", bitsJson value.«io_tlb_resp_bits_data_s1_entry_ppn».toNat), ("io_tlb_resp_bits_data_s1_entry_tag", bitsJson value.«io_tlb_resp_bits_data_s1_entry_tag».toNat), ("io_tlb_resp_bits_data_s1_entry_v", bitsJson value.«io_tlb_resp_bits_data_s1_entry_v».toNat), ("io_tlb_resp_bits_data_s1_entry_vmid", bitsJson value.«io_tlb_resp_bits_data_s1_entry_vmid».toNat), ("io_tlb_resp_bits_data_s1_pf", bitsJson value.«io_tlb_resp_bits_data_s1_pf».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_0", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_0».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_1", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_1».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_2", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_2».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_3", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_3».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_4", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_4».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_5", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_5».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_6", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_6».toNat), ("io_tlb_resp_bits_data_s1_ppn_low_7", bitsJson value.«io_tlb_resp_bits_data_s1_ppn_low_7».toNat), ("io_tlb_resp_bits_data_s1_pteidx_0", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_0».toNat), ("io_tlb_resp_bits_data_s1_pteidx_1", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_1».toNat), ("io_tlb_resp_bits_data_s1_pteidx_2", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_2».toNat), ("io_tlb_resp_bits_data_s1_pteidx_3", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_3».toNat), ("io_tlb_resp_bits_data_s1_pteidx_4", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_4».toNat), ("io_tlb_resp_bits_data_s1_pteidx_5", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_5».toNat), ("io_tlb_resp_bits_data_s1_pteidx_6", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_6».toNat), ("io_tlb_resp_bits_data_s1_pteidx_7", bitsJson value.«io_tlb_resp_bits_data_s1_pteidx_7».toNat), ("io_tlb_resp_bits_data_s1_valididx_0", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_0».toNat), ("io_tlb_resp_bits_data_s1_valididx_1", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_1».toNat), ("io_tlb_resp_bits_data_s1_valididx_2", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_2».toNat), ("io_tlb_resp_bits_data_s1_valididx_3", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_3».toNat), ("io_tlb_resp_bits_data_s1_valididx_4", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_4».toNat), ("io_tlb_resp_bits_data_s1_valididx_5", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_5».toNat), ("io_tlb_resp_bits_data_s1_valididx_6", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_6».toNat), ("io_tlb_resp_bits_data_s1_valididx_7", bitsJson value.«io_tlb_resp_bits_data_s1_valididx_7».toNat), ("io_tlb_resp_bits_data_s2_entry_level", bitsJson value.«io_tlb_resp_bits_data_s2_entry_level».toNat), ("io_tlb_resp_bits_data_s2_entry_n", bitsJson value.«io_tlb_resp_bits_data_s2_entry_n».toNat), ("io_tlb_resp_bits_data_s2_entry_pbmt", bitsJson value.«io_tlb_resp_bits_data_s2_entry_pbmt».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_a", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_a».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_d", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_d».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_r", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_r».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_w", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_w».toNat), ("io_tlb_resp_bits_data_s2_entry_perm_x", bitsJson value.«io_tlb_resp_bits_data_s2_entry_perm_x».toNat), ("io_tlb_resp_bits_data_s2_entry_ppn", bitsJson value.«io_tlb_resp_bits_data_s2_entry_ppn».toNat), ("io_tlb_resp_bits_data_s2_entry_tag", bitsJson value.«io_tlb_resp_bits_data_s2_entry_tag».toNat), ("io_tlb_resp_bits_data_s2_entry_vmid", bitsJson value.«io_tlb_resp_bits_data_s2_entry_vmid».toNat), ("io_tlb_resp_bits_data_s2_gaf", bitsJson value.«io_tlb_resp_bits_data_s2_gaf».toNat), ("io_tlb_resp_bits_data_s2_gpf", bitsJson value.«io_tlb_resp_bits_data_s2_gpf».toNat), ("io_tlb_resp_bits_data_s2xlate", bitsJson value.«io_tlb_resp_bits_data_s2xlate».toNat), ("io_tlb_resp_valid", bitsJson value.«io_tlb_resp_valid».toNat)]

def traceFromWord (cycles word : Nat) : Trace :=
  ⟨initialFromWord word,
   (List.range cycles).map (fun n => inputFromWord (word >>> (freeInitialBits + n * inputWidth)))⟩

def readWord (text : String) : Nat :=
  text.toList.foldl (fun value digit =>
    let code := digit.toNat
    value * 16 + (if code < 97 then code - 48 else code - 87)) 0

structure Goal where
  index : Nat
  event : RTL2Lean.Event

def describe (trace : Trace) (frames : List Model.Frame) (cycle : Nat) : Json :=
  Json.mkObj [
    ("cycle", toJson cycle),
    ("initial", bitsJson trace.initial.toNat),
    ("registers", bitsJson (Model.initialState trace.initial).regs.toNat),
    ("trace", toJson (((trace.inputs.zip frames).take (cycle + 1)).map fun (input, frame) =>
      Json.mkObj [("inputs", inputJson input), ("outputs", outputJson frame.outputs)]))]

def Trace.matches (trace : Trace) (cycle : Nat) (record : String) : Bool :=
  match Json.parse record with
  | .ok expected => describe trace trace.admissibleFrames cycle == expected
  | .error _ => false

def search (goals : List Goal) (cycles : Nat) (words : List Nat) : Json := Id.run do
  let mut remaining := goals
  let mut findings : List Json := []
  let mut tested := 0
  let mut admissible := 0
  for word in words do
    if remaining.isEmpty then break
    let trace := traceFromWord cycles word
    let frames := trace.admissibleFrames
    tested := tested + 1
    if !frames.isEmpty then admissible := admissible + 1
    let mut pending := []
    for goal in remaining do
      match frames.findIdx? (fun frame => frame.events[goal.index]? == some goal.event) with
      | some cycle =>
        findings := Json.mkObj [("index", toJson goal.index), ("witness", describe trace frames cycle)] :: findings
      | none => pending := goal :: pending
    remaining := pending.reverse
  return Json.mkObj [("tested", toJson tested), ("admissible", toJson admissible),
                     ("findings", toJson findings.reverse)]

-- A passing assertion case must reach its enable within an admissible prefix.
-- A prefix with an earlier failure of that assertion cannot supply a pass.
def firstPassingAssertion (frames : List Model.Frame) (index : Nat) : Option Nat :=
  (frames.takeWhile (fun frame => frame.events[index]? != some .failed)).findIdx?
    (fun frame => frame.enabledAssertions[index]? == some true)

def Trace.passes (trace : Trace) (index cycle : Nat) : Bool :=
  firstPassingAssertion trace.admissibleFrames index == some cycle

def testSamples (goals : List (Nat × Bool)) (cycles : Nat) (words : List Nat) : Json := Id.run do
  let mut remaining := goals
  let mut findings : List Json := []
  let mut tested := 0
  let mut admissible := 0
  for word in words do
    if remaining.isEmpty then break
    let trace := traceFromWord cycles (word <<< freeInitialBits)
    let frames := trace.admissibleFrames
    tested := tested + 1
    if !frames.isEmpty then admissible := admissible + 1
    let mut pending := []
    for (index, cover) in remaining do
      let event := if cover then frames.findIdx? (fun frame => frame.events[index]? == some .hit)
        else firstPassingAssertion frames index
      match event with
      | some cycle =>
        findings := Json.mkObj [("index", toJson index), ("witness", describe trace frames cycle)] :: findings
      | none => pending := (index, cover) :: pending
    remaining := pending.reverse
  return Json.mkObj [("tested", toJson tested), ("admissible", toJson admissible),
                     ("findings", toJson findings.reverse)]

end Verification
