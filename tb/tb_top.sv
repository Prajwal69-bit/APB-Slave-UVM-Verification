module tb_top;
  import uvm_pkg::*;
  import apb_pkg::*;
  `include "uvm_macros.svh"

  bit PCLK, PRESETn;
  always #5ns PCLK = ~PCLK;

  apb_if vif(PCLK, PRESETn);

  apb_slave_ram dut (
    .PCLK(PCLK), .PRESETn(PRESETn), .PADDR(vif.PADDR), .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE), .PWRITE(vif.PWRITE), .PWDATA(vif.PWDATA),
    .PRDATA(vif.PRDATA), .PREADY(vif.PREADY), .PSLVERR(vif.PSLVERR)
  );

  initial begin
    PRESETn = 0;
    repeat (3) @(posedge PCLK);
    PRESETn = 1;
  end

  initial begin
    uvm_config_db#(virtual apb_if)::set(null, "*", "vif", vif);
    run_test("apb_regression_test");
  end
endmodule