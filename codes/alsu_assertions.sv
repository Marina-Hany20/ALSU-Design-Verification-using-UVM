module alsu_assertions(A, B, cin, serial_in, red_op_A, red_op_B, opcode, bypass_A, bypass_B, clk, rst, direction, leds, out);
import shared_pkg::*;
input clk, rst, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
input [2:0] opcode;
input signed [2:0] A, B;
input reg [15:0] leds;
input reg signed [5:0] out;
always_comb begin
  if(rst) begin
    p_reset: assert final(out == 0 && leds == 0);
    pc_reset: cover final(out == 0 && leds == 0);
  end
end
property p1;
  @(posedge clk) disable iff(rst)
  (!((opcode==6 | opcode==7) | ((red_op_A|red_op_B) & (opcode!=0 & opcode!=1)))) |-> ##2 (leds == 0);
endproperty
property p2;
  @(posedge clk) disable iff(rst)
  ((opcode==6 | opcode==7) | ((red_op_A|red_op_B) & (opcode!=0 & opcode!=1))) |-> ##2 (leds == $past(~leds));
endproperty
property p3;
  @(posedge clk) disable iff(rst || INPUT_PRIORITY == "B")
  (bypass_A && bypass_B) |-> ##2 (out == $past(A,2));
endproperty
property p4;
  @(posedge clk) disable iff(rst)
  (bypass_A && bypass_B && INPUT_PRIORITY == "B") |-> ##2 (out == $past(B,2));
endproperty
property p5;
  @(posedge clk) disable iff(rst)
  (bypass_A && !bypass_B) |-> ##2 (out == $past(A,2));
endproperty
property p6;
  @(posedge clk) disable iff(rst || bypass_A)
  (bypass_B && !bypass_A) |-> ##2 (out == $past(B,2));
endproperty
property p7;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  ((opcode==6 | opcode==7) | ((red_op_A|red_op_B) & (opcode!=0 & opcode!=1))) |-> ##2 (out == 0);
endproperty
property p8;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B|| INPUT_PRIORITY == "B")
  (opcode == 0 && red_op_A && red_op_B) |-> ##2 (out == |$past(A,2));
endproperty
property p9;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 0 && red_op_A && red_op_B && INPUT_PRIORITY == "B") |-> ##2 (out == |$past(B,2));
endproperty   
property p10;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 0 && red_op_A && !red_op_B) |-> ##2 (out == |$past(A,2));
endproperty
property p11;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 0 && !red_op_A && red_op_B) |-> ##2 (out == |$past(B,2));
endproperty
property p12;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 0 && !red_op_A && !red_op_B) |-> ##2 (out == $past(A,2)|$past(B,2));
endproperty
property p13;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B|| INPUT_PRIORITY == "B")
  (opcode == 1 && red_op_A && red_op_B) |-> ##2 (out == ^$past(A,2));
endproperty
property p14;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 1 && red_op_A && red_op_B && INPUT_PRIORITY == "B") |-> ##2 (out == ^$past(B,2));
endproperty   
property p15;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 1 && red_op_A && !red_op_B) |-> ##2 (out == ^$past(A,2));
endproperty
property p16;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 1 && !red_op_A && red_op_B) |-> ##2 (out == ^$past(B,2));
endproperty
property p17;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B)
  (opcode == 1 && !red_op_A && !red_op_B) |-> ##2 (out == $past(A,2)^$past(B,2));
endproperty
property p18;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B || FULL_ADDER == "OFF")
  (opcode == 2) |-> ##2 out == $past(A,2)+$past(B,2)+$signed($past({1'b0,cin},2));
endproperty
property p19;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 2 && FULL_ADDER == "OFF") |-> ##2 (out == $past(A,2)+$past(B,2));
endproperty
property p20;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 3) |-> ##2 (out == $past(A,2)*$past(B,2));
endproperty
property p21;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 4 && !direction) |-> ##2 (out == {$past(serial_in,2),$past(out[5:1])});
endproperty
property p22;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 4 && direction) |-> ##2 (out == {$past(out[4:0]),$past(serial_in,2)});
endproperty
property p23;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 5 && !direction) |-> ##2 (out == {$past(out[0]),$past(out[5:1])});
endproperty
property p24;
  @(posedge clk) disable iff(rst || bypass_A || bypass_B || red_op_A || red_op_B)
  (opcode == 5 && direction) |-> ##2 (out == {$past(out[4:0]),$past(out[5])});
endproperty
pa1:assert property (p1);
pa2:assert property (p2);
pa3:assert property (p3);
pa4:assert property (p4);
pa5:assert property (p5);
pa6:assert property (p6);
pa7:assert property (p7);
pa8:assert property (p8);
pa9:assert property (p9);
pa10:assert property (p10);
pa11:assert property (p11);
pa12:assert property (p12);
pa13:assert property (p13);
pa14:assert property (p14);
pa15:assert property (p15);
pa16:assert property (p16);
pa17:assert property (p17);
pa18:assert property (p18);
pa19:assert property (p19);
pa20:assert property (p20);
pa21:assert property (p21);
pa22:assert property (p22);
pa23:assert property (p23);
pa24:assert property (p24);
pc1:cover property (p1);
pc2:cover property (p2);
pc3:cover property (p3);
pc4:cover property (p4);
pc5:cover property (p5);
pc6:cover property (p6);
pc7:cover property (p7);
pc8:cover property (p8);
pc9:cover property (p9);
pc10:cover property (p10);
pc11:cover property (p11);
pc12:cover property (p12);
pc13:cover property (p13);
pc14:cover property (p14);
pc15:cover property (p15);
pc16:cover property (p16);
pc17:cover property (p17);
pc18:cover property (p18);
pc19:cover property (p19);
pc20:cover property (p20);
pc21:cover property (p21);
pc22:cover property (p22);
pc23:cover property (p23);
pc24:cover property (p24);
endmodule						