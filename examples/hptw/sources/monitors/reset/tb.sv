module tb;
logic         clock = 0;
logic         reset = 0;
logic         io_sfence_valid = 0;
logic         io_csr_satp_changed = 0;
logic         io_csr_vsatp_changed = 0;
logic  [3:0]  io_csr_hgatp_mode = 0;
logic  [15:0] io_csr_hgatp_vmid = 0;
logic  [43:0] io_csr_hgatp_ppn = 0;
logic         io_csr_hgatp_changed = 0;
logic         io_csr_mbmc_BME = 0;
logic         io_csr_mbmc_CMODE = 0;
logic         io_csr_priv_virt_changed = 0;
logic         io_csr_mPBMTE = 0;
logic        io_req_ready;
logic         io_req_valid = 0;
logic  [1:0]  io_req_bits_source = 0;
logic  [2:0]  io_req_bits_id = 0;
logic  [37:0] io_req_bits_gvpn = 0;
logic  [35:0] io_req_bits_ppn = 0;
logic         io_req_bits_l3Hit = 0;
logic         io_req_bits_l2Hit = 0;
logic         io_req_bits_l1Hit = 0;
logic         io_req_bits_bypassed = 0;
logic         io_req_bits_bitmapCheck_jmp_bitmap_check = 0;
logic  [63:0] io_req_bits_bitmapCheck_pte = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_0 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_1 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_2 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_3 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_4 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_5 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_6 = 0;
logic  [63:0] io_req_bits_bitmapCheck_ptes_7 = 0;
logic  [3:0]  io_req_bits_bitmapCheck_hitway = 0;
logic         io_req_bits_bitmapCheck_fromSP = 0;
logic  [1:0]  io_req_bits_bitmapCheck_SPlevel = 0;
logic         io_resp_ready = 0;
logic        io_resp_valid;
logic [37:0] io_resp_bits_resp_entry_tag;
logic [13:0] io_resp_bits_resp_entry_vmid;
logic        io_resp_bits_resp_entry_n;
logic [1:0]  io_resp_bits_resp_entry_pbmt;
logic [37:0] io_resp_bits_resp_entry_ppn;
logic        io_resp_bits_resp_entry_perm_d;
logic        io_resp_bits_resp_entry_perm_a;
logic        io_resp_bits_resp_entry_perm_x;
logic        io_resp_bits_resp_entry_perm_w;
logic        io_resp_bits_resp_entry_perm_r;
logic [1:0]  io_resp_bits_resp_entry_level;
logic        io_resp_bits_resp_gpf;
logic        io_resp_bits_resp_gaf;
logic [3:0]  io_resp_bits_id;
logic         io_mem_req_ready = 0;
logic        io_mem_req_valid;
logic [47:0] io_mem_req_bits_addr;
logic        io_mem_req_bits_hptw_bypassed;
logic         io_mem_resp_valid = 0;
logic  [63:0] io_mem_resp_bits = 0;
logic         io_mem_mask = 0;
logic [37:0] io_refill_req_info_vpn;
logic [1:0]  io_refill_req_info_source;
logic [1:0]  io_refill_level;
logic [47:0] io_pmp_req_bits_addr;
logic         io_pmp_resp_ld = 0;
logic         io_pmp_resp_mmio = 0;
logic         io_bitmap_req_ready = 0;
logic        io_bitmap_req_valid;
logic [35:0] io_bitmap_req_bits_bmppn;
logic [37:0] io_bitmap_req_bits_vpn;
logic [1:0]  io_bitmap_req_bits_level;
logic [3:0]  io_bitmap_req_bits_way_info;
logic        io_bitmap_req_bits_hptw_bypassed;
logic        io_bitmap_req_bits_n;
logic        io_bitmap_resp_ready;
logic         io_bitmap_resp_valid = 0;
logic         io_bitmap_resp_bits_cf = 0;
logic  [3:0]  io_l0_way_info = 0;
HPTW dut(.*);
int cycle=0;
localparam logic [35:0] ROOT=36'h800000004, MID=36'h124, LOW=36'h235, FINAL=36'h12345;
localparam logic [37:0] VPN=38'h1abcdeff;
function automatic logic [63:0] leaf(input logic [35:0] ppn);
  return {18'b0,ppn,10'h0df};
endfunction
task automatic tick;
  #2;
  $display("%0d pre rst=%b req=%b/%b mask=%b mem=%b/%b addr=%h ret=%b pte=%h flush=%b%b%b%b%b bm=%b/%b br=%b/%b resp=%b/%b ppn=%h vmid=%h gpf=%b gaf=%b",cycle,reset,io_req_valid,io_req_ready,io_mem_mask,io_mem_req_valid,io_mem_req_ready,io_mem_req_bits_addr,io_mem_resp_valid,io_mem_resp_bits,io_sfence_valid,io_csr_hgatp_changed,io_csr_satp_changed,io_csr_vsatp_changed,io_csr_priv_virt_changed,io_bitmap_req_valid,io_bitmap_req_ready,io_bitmap_resp_valid,io_bitmap_resp_ready,io_resp_valid,io_resp_ready,io_resp_bits_resp_entry_ppn,io_resp_bits_resp_entry_vmid,io_resp_bits_resp_gpf,io_resp_bits_resp_gaf);
  clock=1; #2; clock=0; #2; cycle++;
endtask
task automatic quiet;
  assert(io_req_ready && !io_resp_valid && !io_mem_req_valid && !io_bitmap_req_valid && !io_bitmap_resp_ready);
endtask
task automatic restart;
  reset=1; tick(); reset=0; tick(); quiet();
endtask
task automatic request;
  quiet(); io_req_valid=1; tick(); io_req_valid=0; assert(!io_req_ready);
endtask
task automatic read_pte(input logic [35:0] base, input int lvl);
  logic [47:0] addr;
  addr={base,12'b0}+(({10'b0,io_req_bits_gvpn}>>(9*lvl)) & (lvl==2 && io_csr_hgatp_mode==8 ? 48'h7ff : 48'h1ff))*8;
  for(int i=0;i<5 && !io_mem_req_valid;i++) begin assert(!io_resp_valid); tick(); end
  assert(io_mem_req_valid && io_mem_req_bits_addr==addr && io_pmp_req_bits_addr==addr && io_refill_level==lvl[1:0]);
  tick(); assert(!io_mem_req_valid);
endtask
task automatic reply(input logic [63:0] pte);
  io_mem_resp_valid=1; io_mem_resp_bits=pte; tick(); io_mem_resp_valid=0;
endtask
task automatic result_check(input logic [35:0] ppn,input logic [1:0] lvl,input bit pf=0,input bit af=0,input bit nap=0,input logic [1:0] pb=0);
  repeat(3) begin
    assert(io_resp_valid && !io_mem_req_valid && io_resp_bits_resp_gpf==pf && io_resp_bits_resp_gaf==af);
    assert(io_resp_bits_resp_entry_tag==io_req_bits_gvpn && io_resp_bits_resp_entry_vmid==14'h1234 && io_resp_bits_id==5 && io_resp_bits_resp_entry_level==lvl);
    if(!pf && !af) begin
      assert(io_resp_bits_resp_entry_ppn=={2'b0,ppn} && io_resp_bits_resp_entry_n==nap && io_resp_bits_resp_entry_pbmt==pb);
      assert({io_resp_bits_resp_entry_perm_d,io_resp_bits_resp_entry_perm_a,io_resp_bits_resp_entry_perm_x,io_resp_bits_resp_entry_perm_w,io_resp_bits_resp_entry_perm_r}==5'b11111);
    end
    tick();
  end
  assert(io_resp_valid); io_resp_ready=1; tick(); io_resp_ready=0; quiet();
endtask
task automatic walk(input logic [35:0] ppn);
  request(); read_pte(ROOT,2); reply({18'b0,MID,10'b1}); read_pte(MID,1); reply({18'b0,LOW,10'b1}); read_pte(LOW,0); reply(leaf(ppn)); result_check(ppn,0);
endtask
task automatic deny(input bit mmio);
  io_pmp_resp_mmio=mmio; io_pmp_resp_ld=!mmio; request();
  repeat(2) begin assert(!io_mem_req_valid); tick(); end
  result_check(0,2,0,1); io_pmp_resp_mmio=0; io_pmp_resp_ld=0;
endtask
initial begin
  io_csr_hgatp_mode=8; io_csr_hgatp_ppn={8'b0,ROOT}; io_csr_hgatp_vmid=16'h1234;
  io_req_bits_gvpn=VPN; io_req_bits_id=5; io_mem_req_ready=1;
  $display("EXTRA: pending PMP fault, reset before consumption, bitmap first");
  restart();
  io_pmp_resp_ld=1; request(); repeat(2) tick();
  assert(io_resp_valid && io_resp_bits_resp_gaf && !io_resp_ready);
  io_pmp_resp_ld=0;
  if($test$plusargs("consume")) begin io_resp_ready=1; tick(); io_resp_ready=0; end
  restart();
  if($test$plusargs("fence")) begin io_sfence_valid=1; tick(); io_sfence_valid=0; end
  io_csr_mbmc_BME=1; io_req_bits_bitmapCheck_jmp_bitmap_check=1;
  io_req_bits_bitmapCheck_fromSP=1; io_req_bits_bitmapCheck_SPlevel=1;
  io_req_bits_bitmapCheck_pte=leaf(36'h200);
  io_req_bits_id=2; io_req_bits_gvpn=VPN+38'h200;
  request();
  repeat(3) begin
    if(io_resp_valid || !io_bitmap_req_valid) $display("FAIL before bitmap handshake: t=%0d resp=%b gaf=%b bm_req=%b",cycle,io_resp_valid,io_resp_bits_resp_gaf,io_bitmap_req_valid);
    tick();
  end
  io_bitmap_req_ready=1; tick(); io_bitmap_req_ready=0;
  if(io_bitmap_resp_ready) begin io_bitmap_resp_valid=1; tick(); io_bitmap_resp_valid=0; end
  if (io_resp_valid && !io_resp_bits_resp_gaf && !io_resp_bits_resp_gpf && io_resp_bits_resp_entry_ppn==38'h200 && io_resp_bits_id==2) $display("PASS bitmap result");
  else $display("FAIL bitmap result");
  tick(); $finish;
end
endmodule
