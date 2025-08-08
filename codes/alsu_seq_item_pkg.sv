package alsu_seq_item_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import shared_pkg::*;
class alsu_seq_item extends uvm_sequence_item;
`uvm_object_utils(alsu_seq_item)
rand logic clk, rst, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
rand logic signed [2:0] A, B;
logic [15:0] leds;
logic signed [5:0] out;
rand opcode_e opcode;
rand opcode_e opcode_arr[6];
function new(string name = "alsu_seq_item");
	super.new(name);		
endfunction
function string convert2string();
	return $sformatf("%s reset=0b%0b, A=0b%0b, B=0b%0b, opcode=0b%0b, cin=0b%0b, red_op_A=0b%0b, red_op_B=0b%0b, bypass_A=0b%0b, bypass_B=0b%0b, direction=0b%0b, serial_in=0b%0b, out=0b%0b, leds=0b%0b",super.convert2string(), rst, A, B, opcode, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in, out, leds);	
endfunction
constraint c_reset {
    rst dist {0:/90, 1:/10};
}
constraint c_bypass {
    bypass_A dist {0:/90, 1:/10};
    bypass_B dist {0:/90, 1:/10};
}
constraint c_red_op {
    red_op_A dist {0:/90, 1:/10};
    red_op_B dist {0:/90, 1:/10};
}
constraint c_serial_in {
    serial_in dist {0:/50, 1:/50};
}
constraint c_cin {
    cin dist {0:/50, 1:/50};
}
constraint c_direction {
    direction dist {0:/50, 1:/50};
}
constraint c_opcode {
    opcode dist {OR:/17, XOR:/17, ADD:/17, MULT:/17, SHIFT:/16, ROTATE:/16};
}
constraint c_unique_opcode {
    foreach(opcode_arr[i]){ 
        opcode_arr[i] inside {OR, XOR, ADD, MULT, SHIFT, ROTATE};  
        if (i > 0)
        opcode_arr[i] > opcode_arr[i-1];
    }
}
constraint c_input { 
    if ((opcode == OR || opcode == XOR)) {
        red_op_A dist {0:/90, 1:/10};
        red_op_B dist {0:/90, 1:/10};
        if (red_op_A) {
            A dist {1:/30, 2:/30, -4:/30, [-3:0]:/8, 3:/2};
            B dist {0:/100};
        } else if (red_op_B) {
            A dist {0:/100};
            B dist {1:/30, 2:/30, -4:/30, [-3:0]:/8, 3:/2};
        } else {
            A dist {[-4:3]:/100};
            B dist {[-4:3]:/100};
        }
    }
    else {
        red_op_A dist {0:/100};
        red_op_B dist {0:/100};
        if((opcode == ADD || opcode == MULT)) {
            A dist { MAXNEG:/20, ZERO:/20, MAXPOS:/30, [-3:-1]:/15, [1:2]:/15 };
            B dist { MAXNEG:/20, ZERO:/20, MAXPOS:/30, [-3:-1]:/15, [1:2]:/15 };
        }   
    }
}	
endclass

class alsu_seq_item_valid_invalid extends alsu_seq_item;
`uvm_object_utils(alsu_seq_item_valid_invalid)
function new(string name = "alsu_seq_item_valid_invalid");
    super.new(name);        
endfunction    
constraint c_opcode {
    opcode dist {INVALID_6:/5, INVALID_7:/5, OR:/15, XOR:/15, ADD:/15, MULT:/15, SHIFT:/15, ROTATE:/15};
}
constraint c_input {
    if((opcode == ADD || opcode == MULT)) {
        A dist { MAXNEG:/20, ZERO:/20, MAXPOS:/30, [-3:-1]:/15, [1:2]:/15 };
        B dist { MAXNEG:/20, ZERO:/20, MAXPOS:/30, [-3:-1]:/15, [1:2]:/15 };
    }    
    else if ((opcode == OR || opcode == XOR)) {
        if (red_op_A) {
            A dist {1:/30, 2:/30, -4:/30, [-3:0]:/8, 3:/2};
            B dist {0:/100};
        } else if (red_op_B) {
            A dist {0:/100};
            B dist {1:/30, 2:/30, -4:/30, [-3:0]:/8, 3:/2};
        } else {
            A dist {[-4:3]:/100};
            B dist {[-4:3]:/100};
        }
    }
    else if ((opcode == INVALID_6 || opcode == INVALID_7)) {
        A dist {[-4:3]:/100};
        B dist {[-4:3]:/100};
    }
}
endclass
endpackage