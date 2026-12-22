module top_replay;
  bit clock,reset;
  top_repro h(.*);
  initial begin
    $dumpfile("replay/store.vcd"); $dumpvars(0,top_replay);
    for (int n=0;n<15;n++) begin
      reset=(n<3 || n==11 || n==12);
      #3;
      $display("cycle=%0d rst=%b req=%b%b kill0=%b resp=%b%b ptw=%b%b perf=%0d,%0d",n,reset,h.io_requestor_1_req_valid,h.io_requestor_0_req_valid,h.io_requestor_0_req_kill,h.io_requestor_1_resp_valid,h.io_requestor_0_resp_valid,h.io_ptw_req_1_valid,h.io_ptw_req_0_valid,h.io_perf_0_value,h.io_perf_1_value);
      if (!h.aligned || h.phase!=n[3:0]) $fatal(1,"stimulus mismatch");
      if (n==7 && !(h.io_requestor_0_resp_valid && h.io_ptw_req_0_valid)) $fatal(1,"kill not reproduced");
      if (n==12 && !(h.io_perf_0_value==2 && h.io_perf_1_value==2)) $fatal(1,"perf not reproduced");
      if (n==13 && (h.io_perf_0_value!=0 || h.io_perf_1_value!=0)) $fatal(1,"drain mismatch");
      clock=1; #3; clock=0; #2;
    end
    $finish;
  end
endmodule
