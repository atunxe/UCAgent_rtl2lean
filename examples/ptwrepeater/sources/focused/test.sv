module test;
 bit clk,rst,f,req,resp,take;
 wire rr,pr,issue,answer;
 wire [37:0] vpn;
 wire [34:0] tag;
 PTWRepeaterNB d(.clock(clk),.reset(rst),.io_sfence_valid(f),.io_csr_satp_changed(1'b0),
 .io_csr_vsatp_changed(1'b0),.io_csr_hgatp_changed(1'b0),.io_csr_priv_virt_changed(1'b0),
 .io_tlb_req_0_valid(req),.io_tlb_req_0_ready(rr),.io_tlb_req_0_bits_vpn(38'h47),
 .io_ptw_req_0_valid(issue),.io_ptw_req_0_ready(take),.io_ptw_req_0_bits_vpn(vpn),
 .io_ptw_resp_valid(resp),.io_ptw_resp_ready(pr),.io_ptw_resp_bits_s1_entry_tag(35'h79),
 .io_tlb_resp_valid(answer),.io_tlb_resp_ready(take),.io_tlb_resp_bits_s1_entry_tag(tag));
 task automatic tick; #2; clk=1; #2; clk=0; #2; endtask
 integer candidate,i;
 bit accepted;
 initial begin
  if(!$value$plusargs("candidate=%d",candidate)) $fatal;
  for(i=0;i<3;i=i+1) begin
   rst=1; f=0; req=0; resp=0; take=1; tick(); tick(); rst=0; tick();
   if(i==1) begin req=1; tick(); req=0; if(!issue || vpn!=71) $fatal; tick(); end
   f=1; tick(); f=0; rst=i==2; tick(); rst=0;
   req=i!=1; resp=i==1; #1;
   if(d._delay_io_out!==1) $fatal;
   accepted=(req && rr)||(resp && pr);
   if(accepted===candidate[0]) $fatal;
   tick();
   if(issue!==0 || answer!==0) $fatal;
   if(accepted) begin req=0; resp=0; end
   if(!rr || !pr) $fatal;
   tick();
   if(i==1 ? (answer!==candidate[0] || (answer && tag!==121)) : (issue!==candidate[0] || (issue && vpn!==71))) $fatal;
   $display("case=%0d accepted_on_clear=%b forwarded_after_retry=%b",i,accepted,issue||answer);
   req=0; resp=0; tick(); if(issue||answer) $fatal;
  end
  $finish;
 end
endmodule
