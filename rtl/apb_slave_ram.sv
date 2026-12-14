module apb_slave_ram (
  input  logic        PCLK,
  input  logic        PRESETn,
  input  logic [31:0] PADDR,
  input  logic        PSEL,
  input  logic        PENABLE,
  input  logic        PWRITE,
  input  logic [31:0] PWDATA,
  output logic [31:0] PRDATA,
  output logic        PREADY,
  output logic        PSLVERR
);
  logic [31:0] mem [0:63];
  logic        addr_err;

  assign addr_err = (PADDR >= 32'h0000_0100) || (PADDR[1:0] != 2'b00);
  assign PREADY   = 1'b1;
  assign PSLVERR  = PSEL && PENABLE && addr_err;

  always_comb begin
    if (PRESETn && PSEL && PENABLE && !PWRITE && !addr_err)
      PRDATA = mem[PADDR[7:2]];
    else
      PRDATA = 32'h0;
  end

  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      for (int i = 0; i < 64; i++) begin
        mem[i] <= 32'h0;
      end
    end else if (PSEL && PENABLE && PREADY && PWRITE && !addr_err) begin
      mem[PADDR[7:2]] <= PWDATA;
    end
  end
endmodule