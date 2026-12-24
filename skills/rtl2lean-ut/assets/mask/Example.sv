module Example(input clock, input a, input b, output y);
assign y = a & b;
always @(posedge clock) begin
// description('[FG-TOP/FC-MASK/CK-MASK] Output requires enable.')
goal_mask: assert (!y || a);
end
endmodule
