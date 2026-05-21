// ------------------------------------------------------------------
// WARNING: This file is used by the automated test suite. Do not
// modify it.
//
// This file also serves as a template for your own designs. To use
// it:
//   1. Copy the entire contents into a new file with a descriptive
//      name.
//   2. Delete the test logic below and replace it with your own
//      code.
//   3. In top_de1_soc, change the module name from user_top to your
//      new module name.
//
//   The board wrapper sets CYCLES_PER_SECOND; use this parameter in
//   your design wherever timing is needed.
// ------------------------------------------------------------------
`timescale 1ns / 1ps

module user_top_stopwatch_v1 #(
    /* verilator lint_off UNUSEDPARAM */
    parameter int CYCLES_PER_SECOND = 50_000_000
    /* verilator lint_on UNUSEDPARAM */
) (
    input logic clk,
    input logic [3:0] button,
    input logic [9:0] sw,
    output logic [9:0] led,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,
    output logic [6:0] centiseconds_disp,
    output logic blank_minutes,
    output logic blank_seconds,
    output logic blank_centiseconds
);

  // --------------------
  // Stopwatch input pulses
  // --------------------

  logic rise_start_stop;
  logic rise_lap;

  rising_edge_detector u_start_stop_detector (
      .clk(clk),
      .sig_in(button[0]),
      .rise(rise_start_stop)
  );

  rising_edge_detector u_lap_detector (
      .clk(clk),
      .sig_in(button[1]),
      .rise(rise_lap)
  );

  // --------------------
  // Stopwatch control FSM
  // --------------------

  logic counter_rst;
  logic counter_enable;
  logic lap_hold;

  stopwatch_control u_stopwatch_control (
      .clk(clk),
      .rise_start_stop(rise_start_stop),
      .rise_lap(rise_lap),
      .counter_rst(counter_rst),
      .counter_enable(counter_enable),
      .lap_hold(lap_hold)
  );

  // --------------------
  // Stopwatch counter
  // --------------------

  logic [6:0] live_minutes;
  logic [5:0] live_seconds;
  logic [6:0] live_centiseconds;

  stopwatch_counter #(
      .CYCLES_PER_SECOND(CYCLES_PER_SECOND)
  ) u_stopwatch_counter (
      .clk(clk),
      .rst(counter_rst),
      .enable(counter_enable),
      .minutes(live_minutes),
      .seconds(live_seconds),
      .centiseconds(live_centiseconds)
  );

  // --------------------
  // Lap snapshot display
  // --------------------

  logic [19:0] live_time;
  logic [19:0] display_time;

  // Pack all of them into one function because they freeze together at the same clock edge
  // Otherwise, might freeze them at slightly different times
  assign live_time = {live_minutes, live_seconds, live_centiseconds};

  snapshot_mux #(
      .WIDTH(20)
  ) u_snapshot_mux (
      .clk(clk),
      .hold(lap_hold),
      .d(live_time),
      .q(display_time)
  );

  assign minutes_disp       = display_time[19:13];  // Stopwatch minutes
  assign seconds_disp       = {1'b0, display_time[12:7]};  // Stopwatch seconds, zero-extended
  assign centisecond_disp   = display_time[6:0];  // Stopwatch centiseconds

  // --------------------
  // Unused board features
  // --------------------

  assign led                = 10'b0;

  assign blank_minutes      = 1'b0;
  assign blank_seconds      = 1'b0;
  assign blank_centiseconds = 1'b0;

  // button[3:2] and sw are unused in stopwatch v1.
  wire unused_inputs = &{1'b0, button[3:2], sw};

endmodule
