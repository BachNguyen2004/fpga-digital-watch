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

module user_top_timer_v1 #(
    parameter int CYCLES_PER_SECOND = 50_000_000
) (
`ifdef FORMAL
    output logic       probe_running,
    output logic [2:0] probe_mode_enable,
`endif

    input logic clk,

    /* verilator lint_off UNUSED */
    input logic [3:0] button,
    input logic [9:0] sw,

    /* verilator lint_on UNUSED */
    output logic [9:0] led,

    output logic [6:0] hours_disp,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,

    output logic blank_hours,
    output logic blank_minutes,
    output logic blank_seconds
);
  logic [5:0] seconds;
  logic [5:0] minutes;
  logic [4:0] hours;

  // ----------------------
  // Button edge detection
  // ----------------------

  logic rise_start_stop;

  // button[0] rising edge for start/stop control
  rising_edge_detector u_start_stop_edge (
      .clk   (clk),
      .sig_in(button[0]),
      .rise  (rise_start_stop)
  );


  // -------------------------------------------
  // Auto-repeat buttons for edit mode
  // button[1] increments, button[0] decrements
  // -------------------------------------------

  logic inc_repeat;
  logic dec_repeat;

  // button[1] auto-repeat for increment in set mode
  button_auto_repeat #(
      .HOLD_CYCLES  (CYCLES_PER_SECOND / 2),  // 0.5s hold before repeating
      .REPEAT_CYCLES(CYCLES_PER_SECOND / 10)  // 10Hz repeat rate
  ) u_inc_repeat (
      .clk(clk),
      .button(button[1]),
      .pulse(inc_repeat)
  );

  // button[0] auto-repeat for decrement in set mode
  button_auto_repeat #(
      .HOLD_CYCLES  (CYCLES_PER_SECOND / 2),  // 0.5s hold before repeating
      .REPEAT_CYCLES(CYCLES_PER_SECOND / 10)  // 10Hz repeat rate
  ) u_dec_repeat (
      .clk(clk),
      .button(button[0]),
      .pulse(dec_repeat)
  );


  // --------------------------------------------------------------
  // Edit mode selector
  // Hold button[3] for 1 second to enter edit mode.
  // Then each press advances seconds -> minutes -> hours -> exit.
  // --------------------------------------------------------------

  logic [2:0] mode_enable;
  logic       in_edit_mode;

  assign in_edit_mode = |mode_enable;

  edit_mode_selector #(
      .HOLD_CYCLES(CYCLES_PER_SECOND)
  ) u_mode_selector (
      .clk(clk),
      .button(button[3]),
      .mode_enable(mode_enable)
  );


  // --------------------------------------------
  // PWM generator for flashing selected digits
  // 2 Hz flash, 80% duty cycle.
  // --------------------------------------------

  logic pwm_out;

  pwm_generator #(
      .PERIOD_CYCLES(CYCLES_PER_SECOND / 2),
      .DUTY_CYCLES  ((CYCLES_PER_SECOND / 2) * 4 / 5)
  ) u_flash_pwm (
      .clk(clk),
      .rst(1'b0),
      .pwm_out(pwm_out)
  );

  // --------------------------
  // One-second tick generator
  // --------------------------

  logic one_hz_tick;
  logic running;

  restartable_rate_generator #(
      .CYCLE_COUNT(CYCLES_PER_SECOND)
  ) u_1hz_tick (
      .clk (clk),
      .run (running),
      .tick(one_hz_tick)
  );


  // --------------------
  // Timer running state
  // --------------------

  logic timer_zero;
  logic can_start;

  assign timer_zero = (hours == 5'd0) && (minutes == 6'd0) && (seconds == 6'd0);

  assign can_start  = !timer_zero;

  initial running = 1'b0;

  always_ff @(posedge clk) begin
    if (in_edit_mode) begin
      running <= 1'b0;
    end else if (timer_zero) begin
      running <= 1'b0;
    end else if (rise_start_stop && can_start) begin
      running <= !running;
    end
  end


  // -----------------------
  // Countdown tick routing
  // -----------------------

  logic timer_tick;

  assign timer_tick = one_hz_tick && running && !timer_zero;


  // ----------------------------
  // Editable countdown counters
  // ----------------------------

  logic seconds_borrow;
  logic minutes_borrow;
  logic hours_borrow;

  logic seconds_inc;
  logic seconds_dec;
  logic minutes_inc;
  logic minutes_dec;
  logic hours_inc;
  logic hours_dec;

  assign seconds_inc = mode_enable[0] && inc_repeat;
  assign seconds_dec = mode_enable[0] && dec_repeat;

  assign minutes_inc = mode_enable[1] && inc_repeat;
  assign minutes_dec = mode_enable[1] && dec_repeat;

  assign hours_inc = mode_enable[2] && inc_repeat;
  assign hours_dec = mode_enable[2] && dec_repeat;

  //zero-extend time display to match the 7-bit display outputs of the countdown counter
  assign seconds_disp = {1'b0, seconds};  // 6-bit seconds becomes 7-bit display value
  assign minutes_disp = {1'b0, minutes};  // 6-bit minutes becomes 7-bit display value
  assign hours_disp = {2'b00, hours};     // 5-bit hours becomes 7-bit display value


  editable_countdown #(
      .MAX  (59),
      .WIDTH(6)
  ) u_seconds (
      .clk(clk),
      .clr(1'b0),
      .tick(timer_tick),
      .edit_mode(mode_enable[0]),
      .inc(seconds_inc),
      .dec(seconds_dec),
      .count(seconds),
      .borrow_out(seconds_borrow)
  );


  editable_countdown #(
      .MAX  (59),
      .WIDTH(6)
  ) u_minutes (
      .clk(clk),
      .clr(1'b0),
      .tick(seconds_borrow),
      .edit_mode(mode_enable[1]),
      .inc(minutes_inc),
      .dec(minutes_dec),
      .count(minutes),
      .borrow_out(minutes_borrow)
  );


  editable_countdown #(
      .MAX  (23),
      .WIDTH(5)
  ) u_hours (
      .clk(clk),
      .clr(1'b0),
      .tick(minutes_borrow),
      .edit_mode(mode_enable[2]),
      .inc(hours_inc),
      .dec(hours_dec),
      .count(hours),
      .borrow_out(hours_borrow)
  );


  // --------------------------------------
  // Display blanking
  // Selected field flashes while editing.
  // --------------------------------------

  assign blank_seconds = mode_enable[0] && !pwm_out;
  assign blank_minutes = mode_enable[1] && !pwm_out;
  assign blank_hours = mode_enable[2] && !pwm_out;


  // -------------------------------
  // Unused outputs
  // -------------------------------

  assign led = 10'b0;

  /* verilator lint_off UNUSED */
  logic unused_hours_borrow;
  assign unused_hours_borrow = hours_borrow;
  /* verilator lint_on UNUSED */


  /* verilator lint_off UNUSED */
  logic [9:0] unused_sw;
  assign unused_sw = sw;
  /* verilator lint_on UNUSED */

`ifdef FORMAL
  assign probe_running = running;
  assign probe_mode_enable = mode_enable;
`endif



endmodule
