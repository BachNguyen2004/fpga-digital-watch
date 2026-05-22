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

module user_top_brightness_timepiece #(
    /* verilator lint_off UNUSEDPARAM */
    parameter int CYCLES_PER_SECOND = 50_000_000
    /* verilator lint_on UNUSEDPARAM */
) (
    input logic clk,
    input logic [3:0] button,
    input logic [9:0] sw,
    output logic [9:0] led,
    output logic [6:0] hours_disp,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,
    output logic blank_hours,
    output logic blank_minutes,
    output logic blank_seconds
);

  // ---------------------------------------------
  // Internal blanking signals from the real app
  // ---------------------------------------------

  logic app_blank_hours;
  logic app_blank_minutes;
  logic app_blank_seconds;

  // ---------------------------------------------------
  // Instantiate the original user_top app
  // Everything is passed through except blank signals.
  // ---------------------------------------------------

  user_top_timepiece_v1 #(
      .CYCLES_PER_SECOND(CYCLES_PER_SECOND)
  ) u_app (
      .clk(clk),
      .button(button),
      .sw(sw),

      .led(led),

      .hours_disp  (hours_disp),
      .minutes_disp(minutes_disp),
      .seconds_disp(seconds_disp),

      .blank_hours  (app_blank_hours),
      .blank_minutes(app_blank_minutes),
      .blank_seconds(app_blank_seconds)
  );

  // ------------------------------------------------------------
  // Brightness PWM
  // PWM period = 1 ms
  // Frequency = 1000 Hz, fast enough that display looks steady.
  // ------------------------------------------------------------

  localparam int PwmCycles = CYCLES_PER_SECOND / 1000;
  logic [16:0] pwm_count;
  logic [16:0] duty_cycles;
  logic        pwm_blank;

  mod_n_counter #(
      .N(PwmCycles),
      .WIDTH(17)
  ) u_pwm_counter (
      .clk(clk),
      .rst(1'b0),
      .enable(1'b1),
      .count(pwm_count)
  );

  // ------------------------------------------
  // Grey-code brightness level from sw[9:8]
  //
  // sw[9:8] = 00 -> Dim    = 12.5%
  // sw[9:8] = 01 -> Low    = 25%
  // sw[9:8] = 11 -> Medium = 50%
  // sw[9:8] = 10 -> Full   = 100%
  // ------------------------------------------

  logic [1:0] brightness_sel;

  assign brightness_sel = {sw[9], sw[8]};

  always_comb begin
    case (brightness_sel)
      2'b00:   duty_cycles = 17'(PwmCycles / 8);  // 12.5%
      2'b01:   duty_cycles = 17'(PwmCycles / 4);  // 25%
      2'b11:   duty_cycles = 17'(PwmCycles / 2);  // 50%
      2'b10:   duty_cycles = 17'(PwmCycles);  // 100%
      default: duty_cycles = 17'(PwmCycles);
    endcase
  end

  // pwm_blank is high when the display should be off.
  // If pwm_count is below duty_cycles, display is on.
  // If pwm_count is above duty_cycles, display is blanked.

  assign pwm_blank = (sw[9:8] == 2'b10) ? 1'b0 : (pwm_count >= duty_cycles);

  // ------------------------------------------------------------
  // Final blank outputs
  // If the app wants blanking, keep it.
  // Otherwise add PWM blanking for brightness control.
  // ------------------------------------------------------------

  logic brightness_blank;

  assign brightness_blank = (sw[9:8] == 2'b10) ? 1'b0 : pwm_blank;

  assign blank_hours = app_blank_hours || brightness_blank;
  assign blank_minutes = app_blank_minutes || brightness_blank;
  assign blank_seconds = app_blank_seconds || brightness_blank;



endmodule
