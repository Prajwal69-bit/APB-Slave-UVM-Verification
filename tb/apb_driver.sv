class apb_driver extends uvm_driver #(apb_seq_item);
  `uvm_component_utils(apb_driver)
  virtual apb_if vif;

  function new(string name = "apb_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "Virtual interface 'vif' not found in apb_driver")
    end
  endfunction

  task run_phase(uvm_phase phase);
    vif.PSEL    <= 1'b0;
    vif.PENABLE <= 1'b0;
    vif.PWRITE  <= 1'b0;
    vif.PADDR   <= 32'h0;
    vif.PWDATA  <= 32'h0;

    @(posedge vif.PRESETn);
    @(posedge vif.PCLK);

    forever begin
      apb_seq_item req;
      seq_item_port.get_next_item(req);

      // Setup phase
      @(posedge vif.PCLK);
      vif.PADDR   <= req.addr;
      vif.PWRITE  <= req.write;
      vif.PWDATA  <= req.write ? req.wdata : 32'h0;
      vif.PSEL    <= 1'b1;
      vif.PENABLE <= 1'b0;

      // Access phase
      @(posedge vif.PCLK);
      vif.PENABLE <= 1'b1;

      @(posedge vif.PCLK);
      while (!vif.PREADY) begin
        @(posedge vif.PCLK);
      end

      if (!req.back_to_back) begin
        vif.PSEL    <= 1'b0;
        vif.PENABLE <= 1'b0;
      end else begin
        vif.PENABLE <= 1'b0;
      end

      seq_item_port.item_done();
    end
  endtask
endclass