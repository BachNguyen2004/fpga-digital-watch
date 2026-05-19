`timescale 1ns / 1ps

module up_down_counter_rst #(
    parameter int MAX   = 2,
    parameter int WIDTH = 2
) (
    input logic clk,
    input logic rst,
    input logic enable,
    input logic up,
    output logic [WIDTH-1:0] count
);

  // Width-adjusted constants to avoid Verilator width warnings.
  localparam logic [WIDTH-1:0] Max = WIDTH'(MAX);
  localparam logic [WIDTH-1:0] One = WIDTH'(1);

  logic [WIDTH-1:0] next_count;

  // Initialise counter to zero for simulation and FPGA startup.
  initial count = '0;

  // Next-state logic: decide what count should become next.
  always_comb begin
    if (up) begin
      if (count == Max) next_count = '0;
      else next_count = count + One;
    end else begin
      if (count == '0) next_count = Max;
      else next_count = count - One;
    end
  end

  // State register: reset has priority over enable.
  always_ff @(posedge clk) begin
    if (rst) count <= '0;
    else if (enable) count <= next_count;
  end

endmodule
