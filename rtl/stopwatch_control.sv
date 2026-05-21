`timescale 1ns / 1ps

module stopwatch_control (
    input  logic clk,
    input  logic rise_start_stop,
    input  logic rise_lap,
    output logic counter_rst,
    output logic counter_enable,
    output logic lap_hold
);

  logic next_counter_rst;
  logic next_counter_enable;
  logic next_lap_hold;

  initial begin
    counter_rst    = 1'b0;
    counter_enable = 1'b0;
    lap_hold       = 1'b0;
  end

  // Start/stop toggles whether the stopwatch counter is running.
  assign next_counter_enable = (rise_start_stop && !rise_lap) ? !counter_enable : counter_enable;

  // Reset is only a one-cycle pulse when stopped, live, and lap/reset is pressed.
  assign next_counter_rst = (!counter_enable && !lap_hold && rise_lap && !rise_start_stop);

  // Lap button freezes/unfreezes the display, except reset state clears hold.
  always_comb begin
    next_lap_hold = lap_hold;

    // button[0] = start/stop, button[1] = lap
    if (rise_start_stop && rise_lap) begin
      next_lap_hold = lap_hold;     //both buttons are pressed on the same clock edge, the FSM keeps the same state
    end else if (counter_rst) begin
      next_lap_hold = 1'b0;
    end else if (rise_lap) begin
      if (counter_enable) begin
        next_lap_hold = !lap_hold;
      end else if (lap_hold) begin
        next_lap_hold = 1'b0;
      end
    end
  end

  always_ff @(posedge clk) begin
    counter_rst    <= next_counter_rst;
    counter_enable <= next_counter_enable;
    lap_hold       <= next_lap_hold;
  end

endmodule
