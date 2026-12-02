`timescale 1ns / 1ps

module board_io #(
    parameter integer STABLE_TICKS = 250000,
    parameter integer SCAN_TICKS = 25000
) (
    input clk_100mhz,
    input reset_btn,
    input [4:0] sw_raw,
    input btn_up,
    input btn_down,
    input btn_left,
    input btn_right,

    input [15:0] addr,
    input write_en,
    input [7:0] write_byte,
    output [31:0] read_word,

    output clk_25mhz,
    output rst,
    output [7:0] led,
    output [6:0] seg,
    output dp,
    output [3:0] an
);
    wire [4:0] sw;
    wire [3:0] buttons;

    board_clock_reset u_clock_reset (
        .clk_100mhz(clk_100mhz),
        .reset_btn(reset_btn),
        .clk_25mhz(clk_25mhz),
        .rst(rst)
    );

    board_inputs #(.STABLE_TICKS(STABLE_TICKS)) u_inputs (
        .clk(clk_25mhz),
        .rst(rst),
        .sw_raw(sw_raw),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .btn_left(btn_left),
        .btn_right(btn_right),
        .sw(sw),
        .buttons(buttons)
    );

    exmemory #(.SCAN_TICKS(SCAN_TICKS)) u_memory (
        .clk(clk_25mhz),
        .rst(rst),
        .write_en(write_en && !rst),
        .addr(addr),
        .write_byte(write_byte),
        .sw(sw),
        .buttons(buttons),
        .read_word(read_word),
        .led(led),
        .seg(seg),
        .dp(dp),
        .an(an)
    );
endmodule