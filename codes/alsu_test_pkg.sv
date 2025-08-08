package alsu_test_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import alsu_env_pkg::*;
import alsu_config_obj_pkg::*;
import alsu_reset_sequence_pkg::*;
import alsu_main_sequence_pkg::*;
import alsu_main2_sequence_pkg::*;
import alsu_seq_item_pkg::*;
class alsu_test extends uvm_test;
`uvm_component_utils(alsu_test)
alsu_env env;
alsu_config_obj alsu_config_obj_test;
virtual ALSU_if ALSUif;
alsu_reset_sequence reset_seq;
alsu_main_sequence main_seq;
alsu_main2_sequence main2_seq;	
function new (string name = "alsu_test", uvm_component parent = null);
	super.new(name, parent);
endfunction
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	env = alsu_env::type_id::create("env", this);
	alsu_config_obj_test = alsu_config_obj::type_id::create("alsu_config_obj_test");
	reset_seq = alsu_reset_sequence::type_id::create("reset_seq");
	main_seq = alsu_main_sequence::type_id::create("main_seq");
	main2_seq = alsu_main2_sequence::type_id::create("main2_seq");
	if(!uvm_config_db#(virtual ALSU_if)::get(this, "", "ALSU_IF", alsu_config_obj_test.alsu_config_vif))
		`uvm_fatal("build_phase", "Test - Unable to get the virtual interface of the ALSU from the uvm_config_db");
	uvm_config_db #(alsu_config_obj)::set(this, "*", "ABC", alsu_config_obj_test);
	set_type_override_by_type(alsu_seq_item::get_type(), alsu_seq_item_valid_invalid::get_type());
endfunction
task run_phase(uvm_phase phase);
	super.run_phase(phase);
	phase.raise_objection(this);
	`uvm_info("run_phase", "Reset Asserted",UVM_LOW)
	reset_seq.start(env.agt.sqr);
	`uvm_info("run_phase", "Reset Deasserted",UVM_LOW)
	`uvm_info("run_phase", "Stimulas Generation Started",UVM_LOW)
	main_seq.start(env.agt.sqr);
	main2_seq.start(env.agt.sqr);
	`uvm_info("run_phase", "Stimulas Generation Ended",UVM_LOW)
	phase.drop_objection(this);
endtask
endclass
endpackage