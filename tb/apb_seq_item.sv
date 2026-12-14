class apb_seq_item extends uvm_sequence_item;
  rand bit [31:0] addr;
  rand bit [31:0] wdata;
  rand bit        write;
  rand bit        back_to_back;

  bit [31:0]      rdata;
  bit             slverr;
  int unsigned    wait_states;

  `uvm_object_utils_begin(apb_seq_item)
    `uvm_field_int(addr,         UVM_ALL_ON)
    `uvm_field_int(wdata,        UVM_ALL_ON)
    `uvm_field_int(write,        UVM_ALL_ON)
    `uvm_field_int(back_to_back, UVM_ALL_ON)
    `uvm_field_int(rdata,        UVM_ALL_ON)
    `uvm_field_int(slverr,       UVM_ALL_ON)
    `uvm_field_int(wait_states,  UVM_ALL_ON)
  `uvm_object_utils_end

  constraint c_valid_default {
    soft addr < 32'h0000_0100;
    soft addr[1:0] == 2'b00;
    soft back_to_back == 1'b0;
  }

  function new(string name = "apb_seq_item");
    super.new(name);
  endfunction
endclass