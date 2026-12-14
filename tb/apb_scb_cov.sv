class apb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(apb_scoreboard)
  uvm_analysis_imp #(apb_seq_item, apb_scoreboard) item_export;
  bit [31:0] ref_mem [bit [31:0]];
  int pass_cnt, fail_cnt;

  function new(string name = "apb_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    item_export = new("item_export", this);
  endfunction

  function void write(apb_seq_item tr);
    bit exp_err = (tr.addr >= 32'h0000_0100) || (tr.addr[1:0] != 2'b00);
    bit [31:0] exp_rdata;

    if (tr.slverr !== exp_err) begin
      `uvm_error("APB_SCB", $sformatf("PSLVERR mismatch at 0x%08h: exp=%0b act=%0b", tr.addr, exp_err, tr.slverr))
      fail_cnt++;
      return;
    end

    if (!exp_err) begin
      if (tr.write) begin
        ref_mem[tr.addr] = tr.wdata;
        pass_cnt++;
      end else begin
        exp_rdata = ref_mem.exists(tr.addr) ? ref_mem[tr.addr] : 32'h0;
        if (tr.rdata !== exp_rdata) begin
          `uvm_error("APB_SCB", $sformatf("RDATA mismatch at 0x%08h: exp=0x%08h act=0x%08h", tr.addr, exp_rdata, tr.rdata))
          fail_cnt++;
        end else begin
          pass_cnt++;
        end
      end
    end else begin
      pass_cnt++;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("APB_SCB", $sformatf("SUMMARY: PASSED=%0d | FAILED=%0d", pass_cnt, fail_cnt), UVM_NONE)
  endfunction
endclass

class apb_coverage extends uvm_subscriber #(apb_seq_item);
  `uvm_component_utils(apb_coverage)
  apb_seq_item tr;

  covergroup apb_cg;
    cp_op   : coverpoint tr.write { bins READ = {0}; bins WRITE = {1}; bins trans[] = (0,1 => 0,1); }
    cp_addr : coverpoint tr.addr  { bins LOW = {[32'h00:32'h3C]}; bins MID = {[32'h40:32'hBC]}; bins HIGH = {[32'hC0:32'hFC]}; bins OOR = {[32'h100:$]}; }
    cp_err  : coverpoint tr.slverr{ bins OKAY = {0}; bins ERR = {1}; }
    cx_all  : cross cp_op, cp_err;
  endgroup

  function new(string name = "apb_coverage", uvm_component parent = null);
    super.new(name, parent);
    apb_cg = new();
  endfunction

  function void write(apb_seq_item t);
    tr = t;
    apb_cg.sample();
  endfunction
endclass