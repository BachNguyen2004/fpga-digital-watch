`timescale 1ns / 1ps

module editable_countdown #(
    parameter int MAX   = 59,
    parameter int WIDTH = 6
) (
    input  logic             clk,
    input  logic             clr,
    input  logic             tick,       // Count increments on tick when edit_mode is low
    input  logic             edit_mode,
    input  logic             inc,        // Count increments by one when edit_mode is high
    input  logic             dec,        // Count decrements by one when edit_mode is high
    output logic [WIDTH-1:0] count,
    output logic             borrow_out
);

  logic enable;
  logic up;

  //internal counter
  up_down_counter_rst #(
      .MAX  (MAX),
      .WIDTH(WIDTH)
  ) u_counter (
      .clk   (clk),
      .rst   (clr),     // If clr = 1, the counter is being reset to 0
      .enable(enable),
      .up    (up),
      .count (count)
  );

  wire inc_event = edit_mode && inc && !dec;  //Only happend in edit mode,
  wire dec_event = edit_mode && dec && !inc;  //
  wire tick_event = !edit_mode && tick;  //Only happend in normal mode, every tick increment the counter

  // In edit mode, inc counts up. In countdown mode and dec edit events, count down.
  assign up = inc_event;
  assign enable = tick_event || inc_event || dec_event;

  // Borrow only happens during normal countdown:
  // when tick tries to decrement from 0, the counter wraps back to MAX,
  // it send borrow_out = 1 so the next higher unit must decrement too.
  // And !clr prevents borrow during reset. This ensure minutes will decrease by 1 when seconds wrap to Max
  assign borrow_out = tick_event && (count == WIDTH'(0)) && !clr;

endmodule
