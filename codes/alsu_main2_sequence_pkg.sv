package alsu_main2_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import alsu_seq_item_pkg::*;
import shared_pkg::*;
class alsu_main2_sequence extends uvm_sequence #(alsu_seq_item);
`uvm_object_utils(alsu_main2_sequence)
alsu_seq_item seq_item = new;
function new(string name = "alsu_main2_sequence");
	super.new(name);		
endfunction
task body();
	repeat(100) begin
		seq_item = alsu_seq_item::type_id::create("seq_item");
		seq_item.constraint_mode(0);
		seq_item.c_unique_opcode.constraint_mode(1);
		seq_item.rst.rand_mode(0);
		seq_item.bypass_A.rand_mode(0);
		seq_item.bypass_B.rand_mode(0);
		seq_item.red_op_A.rand_mode(0);
		seq_item.red_op_B.rand_mode(0);
		seq_item.rst=0;
		seq_item.red_op_A=0;
		seq_item.red_op_B=0;
		seq_item.bypass_A=0;
		seq_item.bypass_B=0;
		assert(seq_item.randomize());
		for (int i=0 ; i < 6 ; i++) begin
			start_item(seq_item);
			seq_item.opcode=seq_item.opcode_arr[i];		
			finish_item(seq_item);
		end
	end
endtask		
endclass	
endpackage