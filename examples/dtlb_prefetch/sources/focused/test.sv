module test(input en, input [1:0] stage,vs,g,output [1:0] got,expected,output ok);
 TlbAccessCheck d(.io_in_info_translateEnable(en),.io_in_info_s2xlate(stage),.io_in_pbmt(vs),.io_in_gPbmt(g),.io_out_pbmt(got));
 `ifdef FIRST_VS
 wire [1:0] both = vs!=0 ? vs : g;
 `else
 wire [1:0] both = g!=0 ? g : vs;
 `endif
 assign expected=!en ? 0 : stage==3 ? both : stage==2 ? g : vs;
 assign ok=got==expected;
endmodule
