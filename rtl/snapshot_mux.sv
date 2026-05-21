`timescale 1ns / 1ps

module snapshot_mux #(
    parameter int WIDTH = 1
) (
    input logic clk,
    input logic hold,
    input logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q
);

  logic [WIDTH-1:0] snapshot;

  initial snapshot = '0;

  // Capture live input while not holding, so the stored value is ready
  // before hold freezes the display.
  always_ff @(posedge clk) begin
    if (!hold) begin
      snapshot <= d;
    end
  end

  // Live mode follows d immediately; hold mode displays stored value.
  assign q = hold ? snapshot : d;

endmodule
