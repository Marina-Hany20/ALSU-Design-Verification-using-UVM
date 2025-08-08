package alsu_main_sequence_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import alsu_seq_item_pkg::*;
import shared_pkg::*;
class alsu_main_sequence extends uvm_sequence #(alsu_seq_item);
`uvm_object_utils(alsu_main_sequence)
alsu_seq_item seq_item;
function new(string name = "alsu_main_sequence");
	super.new(name);		
endfunction
int i=0;
task body();
	repeat(10000) begin
		seq_item = alsu_seq_item::type_id::create("seq_item");
		start_item(seq_item);
		seq_item.c_unique_opcode.constraint_mode(0);
		assert(seq_item.randomize());
		finish_item(seq_item);
	end
endtask		
endclass	
endpackage