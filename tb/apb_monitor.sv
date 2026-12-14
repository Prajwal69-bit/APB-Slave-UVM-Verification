class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)
  virtual apb_if vif;
  uvm_analysis_port #(apb_seq_item) ap;

  function new(string name = "apb_monitor", uvm_component parent = null);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "Virtual interface 'vif' not found in apb_monitor")
    end
  endfunction

  task run_phase(uvm_phase phase);
    @(posedge vif.PRESETn);
    forever begin
      @(posedge vif.PCLK);
      if (vif.PSEL && vif.PENABLE && vif.PREADY) begin
        apb_seq_item tr = apb_seq_item::type_id::create("tr");
        tr.addr   = vif.PADDR;
        tr.write  = vif.PWRITE;
        tr.wdata  = vif.PWDATA;
        tr.rdata  = vif.PRDATA;
        tr.slverr = vif.PSLVERR;
        ap.write(tr);
      end
    end
  endtask
endclass