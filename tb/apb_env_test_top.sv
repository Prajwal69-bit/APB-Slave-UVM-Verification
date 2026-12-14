typedef uvm_sequencer #(apb_seq_item) apb_sequencer;

class apb_agent extends uvm_agent;
  `uvm_component_utils(apb_agent)
  apb_sequencer drv_seqr;
  apb_driver    drv;
  apb_monitor   mon;

  function new(string name = "apb_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv_seqr = apb_sequencer::type_id::create("drv_seqr", this);
    drv      = apb_driver::type_id::create("drv", this);
    mon      = apb_monitor::type_id::create("mon", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(drv_seqr.seq_item_export);
  endfunction
endclass

class apb_env extends uvm_env;
  `uvm_component_utils(apb_env)
  apb_agent      agt;
  apb_scoreboard scb;
  apb_coverage   cov;

  function new(string name = "apb_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agt = apb_agent::type_id::create("agt", this);
    scb = apb_scoreboard::type_id::create("scb", this);
    cov = apb_coverage::type_id::create("cov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    agt.mon.ap.connect(scb.item_export);
    agt.mon.ap.connect(cov.analysis_export);
  endfunction
endclass

class apb_full_seq extends uvm_sequence #(apb_seq_item);
  `uvm_object_utils(apb_full_seq)
  function new(string name = "apb_full_seq"); super.new(name); endfunction

  task body();
    apb_seq_item req;
    // 1. Write & Read all 64 locations (back-to-back enabled)
    for (int i = 0; i < 64; i++) begin
      `uvm_do_with(req, { addr == i*4; write == 1'b1; back_to_back == 1'b1; })
      `uvm_do_with(req, { addr == i*4; write == 1'b0; back_to_back == (i < 63); })
    end
    // 2. Error injection (out-of-range & unaligned)
    `uvm_do_with(req, { addr == 32'h0000_0104; write == 1'b1; })
    `uvm_do_with(req, { addr == 32'h0000_0104; write == 1'b0; })
    `uvm_do_with(req, { addr == 32'h0000_0003; write == 1'b1; })
    // 3. 100 Random transfers
    repeat (100) `uvm_do(req)
  endtask
endclass

class apb_regression_test extends uvm_test;
  `uvm_component_utils(apb_regression_test)
  apb_env env;
  function new(string name = "apb_regression_test", uvm_component parent = null); super.new(name, parent); endfunction
  function void build_phase(uvm_phase phase); super.build_phase(phase); env = apb_env::type_id::create("env", this); endfunction
  task run_phase(uvm_phase phase);
    apb_full_seq seq = apb_full_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agt.drv_seqr);
    #50ns;
    phase.drop_objection(this);
  endtask
endclass