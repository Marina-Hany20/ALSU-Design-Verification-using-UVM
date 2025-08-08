package alsu_scoreboard_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import alsu_seq_item_pkg::*;
import shared_pkg::*;
class alsu_scoreboard extends uvm_scoreboard;
`uvm_component_utils(alsu_scoreboard)
uvm_analysis_export #(alsu_seq_item) sb_export;
uvm_tlm_analysis_fifo #(alsu_seq_item) sb_fifo;
alsu_seq_item seq_item_sb;
int correct_count=0, error_count=0;
bit red_op_A_reg, red_op_B_reg, bypass_A_reg, bypass_B_reg, direction_reg, serial_in_reg;
bit signed [1:0] cin_reg;
bit [2:0] opcode_reg;
bit signed [2:0] A_reg, B_reg;
bit [15:0] leds_ref;
bit signed [5:0] out_ref;
logic invalid1;
function new(string name = "alsu_scoreboard", uvm_component parent = null);
	super.new(name, parent);	
endfunction
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	sb_export = new("sb_export", this);
	sb_fifo = new("sb_fifo", this);
endfunction
function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	sb_export.connect(sb_fifo.analysis_export);
endfunction
task run_phase(uvm_phase phase);
	super.run_phase(phase);
	forever begin
		sb_fifo.get(seq_item_sb);
		ref_model(seq_item_sb);
		if((seq_item_sb.out != out_ref) || (seq_item_sb.leds != leds_ref)) begin
			`uvm_error("run_phase", $sformatf("Comparsion faild, Transaction received by the DUT:%s while the reference out:0b%0b and leds:0b%0b", seq_item_sb.convert2string(), out_ref, leds_ref));
			error_count++;
		end
		else begin
			`uvm_info("run_phase", $sformatf("Correct ALSU out:%s", seq_item_sb.convert2string()), UVM_HIGH);
			correct_count++;
		end
	end
endtask
task ref_model(alsu_seq_item seq_item_chk);
	invalid1 = ((opcode_reg==6 | opcode_reg==7) | ((red_op_A_reg|red_op_B_reg) & (opcode_reg!=0 & opcode_reg!=1)));
	if (seq_item_chk.rst) begin
		out_ref = 0;
		leds_ref = 0;
		cin_reg = seq_item_chk.cin;
		A_reg = 0;
		B_reg= 0;
		opcode_reg = 0;
		bypass_A_reg = 0;
		bypass_B_reg = 0;
		red_op_A_reg = 0;
		red_op_B_reg = 0;
		direction_reg = 0;
		serial_in_reg = 0;
	end
	else begin
		if(invalid1)
			leds_ref = ~leds_ref;
		else 
			leds_ref = 0;
		if (bypass_A_reg && bypass_B_reg) begin
			case (INPUT_PRIORITY)
			"A": out_ref = A_reg;
			"B": out_ref = B_reg;
			endcase
		end
		else if (bypass_A_reg)
		out_ref = A_reg;
		else if (bypass_B_reg)
		out_ref = B_reg;
		else if (invalid1) begin
			out_ref = 0;
		end
		else begin
			case(opcode_reg)
			0: begin
				if(red_op_A_reg && red_op_B_reg) begin
					case (INPUT_PRIORITY)
					"A": out_ref = |A_reg;
					"B": out_ref = |B_reg;
					endcase
				end
				else if (red_op_A_reg)
				out_ref = |A_reg;
				else if (red_op_B_reg)
				out_ref = |B_reg;
				else 
				out_ref = A_reg|B_reg;
			end
			1: begin
				if(red_op_A_reg && red_op_B_reg) begin
					case (INPUT_PRIORITY)
					"A": out_ref = ^A_reg;
					"B": out_ref = ^B_reg;
					endcase
				end
				else if (red_op_A_reg)
				out_ref = ^A_reg;
				else if (red_op_B_reg)
				out_ref = ^B_reg;
				else 
				out_ref = A_reg^B_reg;
			end
			2: begin
		    	case (FULL_ADDER)
			    "ON":out_ref = A_reg+B_reg+cin_reg;
			    "OFF":out_ref = A_reg+B_reg;
			    endcase
			end
			3:begin
			    out_ref = A_reg*B_reg;
			end 
			4: begin
		    	case (direction_reg)
			    0: out_ref = {serial_in_reg,out_ref[5:1]};
			    1: out_ref = {out_ref[4:0],serial_in_reg};
			    endcase
			end
			5: begin
		    	case (direction_reg)
			    0: out_ref = {out_ref[0],out_ref[5:1]};
			    1: out_ref = {out_ref[4:0],out_ref[5]};
			    endcase
			end
			endcase
		end
		delay(seq_item_sb);
	end
endtask
task delay(alsu_seq_item seq_item_chk);
	cin_reg = seq_item_chk.cin;
	A_reg = seq_item_chk.A;
	B_reg= seq_item_chk.B;
	opcode_reg = seq_item_chk.opcode;
	bypass_A_reg = seq_item_chk.bypass_A;
	bypass_B_reg = seq_item_chk.bypass_B;
	red_op_A_reg = seq_item_chk.red_op_A;
	red_op_B_reg = seq_item_chk.red_op_B;
	direction_reg = seq_item_chk.direction;
	serial_in_reg = seq_item_chk.serial_in;
endtask
function void report_phase(uvm_phase phase);
	super.report_phase(phase);
	`uvm_info("report_phase", $sformatf("Total Successful Transactions:%0d", correct_count), UVM_MEDIUM);
	`uvm_info("report_phase", $sformatf("Total Failed Transactions:%0d", error_count), UVM_MEDIUM);
endfunction
endclass
endpackage