package alsu_coverage_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import alsu_seq_item_pkg::*;
import shared_pkg::*;
class alsu_coverage extends uvm_component;
`uvm_component_utils(alsu_coverage)
uvm_analysis_export #(alsu_seq_item) cov_export;
uvm_tlm_analysis_fifo #(alsu_seq_item) cov_fifo;
alsu_seq_item seq_item_cov;
covergroup cvr_gp;
    A_cp: coverpoint seq_item_cov.A{
    bins A_data_0 ={ZERO};
    bins A_data_max={MAXPOS};
    bins A_data_min={MAXNEG};
    bins A_data_default= default;
    }
    A_RED_cp: coverpoint seq_item_cov.A iff(seq_item_cov.red_op_A){
    bins A_data_walkingones[]={3'b001, 3'b010, 3'b100};
    }
    B_cp: coverpoint seq_item_cov.B{
    bins B_data_0={0};
    bins B_data_max={MAXPOS};
    bins B_data_min={MAXNEG};
    bins B_data_default= default;
    }
    B_RED_cp: coverpoint seq_item_cov.B iff(seq_item_cov.red_op_B && ~seq_item_cov.red_op_A){
    bins B_data_walkingones[] ={3'b001, 3'b010, 3'b100};
    }
    ALU_cp: coverpoint seq_item_cov.opcode{
    bins Bins_shift[]={SHIFT, ROTATE};
    bins Bins_arith[]={ADD, MULT};
    bins Bins_bitwise[]={OR, XOR};
    illegal_bins Bins_invalid={INVALID_6, INVALID_7};
    bins Bins_trans=(OR => XOR => ADD => MULT => SHIFT => ROTATE);
    }
    C_in_cp: coverpoint seq_item_cov.cin;
    Direction_cp: coverpoint seq_item_cov.direction;
    serial_in_cp: coverpoint seq_item_cov.serial_in;
    Red_Op_A: coverpoint seq_item_cov.red_op_A{
    bins A_zero={0};
    bins A_one={1};
    }
    Red_Op_B: coverpoint seq_item_cov.red_op_B{
    bins B_zero={0};
    bins B_one={1};
    }
    cross1:cross A_cp, B_cp, ALU_cp{
    bins A_B_op= binsof(ALU_cp.Bins_arith) && binsof(A_cp) intersect {MAXPOS, MAXNEG, ZERO} && binsof(B_cp) intersect {MAXPOS, MAXNEG, ZERO};
    option.cross_auto_bin_max=0;
    }
    cross2:cross C_in_cp, ALU_cp{
    bins Cin_add= binsof(C_in_cp) && binsof(ALU_cp.Bins_arith) intersect{ADD};
    option.cross_auto_bin_max=0;
    }
    cross3:cross serial_in_cp, ALU_cp{
    bins shift_sin= binsof(serial_in_cp) && binsof(ALU_cp.Bins_shift) intersect{SHIFT};
    option.cross_auto_bin_max=0;
    }
    cross4:cross Direction_cp, ALU_cp{
    bins shift_dir= binsof(ALU_cp.Bins_shift) && binsof(Direction_cp);
    option.cross_auto_bin_max=0;
    }
    cross5:cross B_cp, A_RED_cp, ALU_cp{
    bins OR_A_XOR= binsof(ALU_cp.Bins_bitwise) && binsof(B_cp.B_data_0) && binsof(A_RED_cp);
    option.cross_auto_bin_max=0;
    }
    cross6:cross A_cp, B_RED_cp, ALU_cp{
    bins OR_B_XOR= binsof(ALU_cp.Bins_bitwise) && binsof(A_cp.A_data_0) && binsof(B_RED_cp);
    option.cross_auto_bin_max=0;
    }
    cross7:cross Red_Op_A, Red_Op_B, ALU_cp{
    bins invalid_1= (binsof(Red_Op_A.A_one) || binsof(Red_Op_B.B_one)) && binsof(ALU_cp) && !binsof(ALU_cp.Bins_bitwise);
    option.cross_auto_bin_max=0;
    }
endgroup
function new(string name = "alsu_coverage", uvm_component parent = null);
	super.new(name, parent);
	cvr_gp=new();	
endfunction
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	cov_export = new("cov_export", this);
	cov_fifo = new("cov_fifo", this);
endfunction
function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
	cov_export.connect(cov_fifo.analysis_export);
endfunction
task run_phase(uvm_phase phase);
	super.run_phase(phase);
	forever begin
		cov_fifo.get(seq_item_cov);
		cvr_gp.sample();
	end	
endtask
endclass	
endpackage