`timescale 1ns / 1ps

module snapshot_mux #(
    parameter int WIDTH = 1
) (
    input logic clk,
    input logic hold,
    input logic [WIDTH-1:0] d,  // live input value (real stopwatch time)
    output logic [WIDTH-1:0] q  // value that gets sent to the display
);

  logic [WIDTH-1:0] snapshot;

  initial snapshot = '0;

  // Capture live input while not holding, so the stored value is ready
  // before hold freezes the display.
  // hold = 0 -> live mode
  // hold = 1 -> frozen mode
  always_ff @(posedge clk) begin
    if (!hold) begin  // hold = 0
      snapshot <= d;    // snapshot always tracking the latest live value (it always have the value of d)
    end
  end

  // Live mode follows d immediately; hold mode displays stored value.
  assign q = hold ? snapshot : d;  // q = snapshot (showed the save value ignore the change in d)
                                   // (the one saved in flip-flop above)
                                   // when hold = 1, else q = d

endmodule
