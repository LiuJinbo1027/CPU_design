`timescale 1ns / 1ps

module board_inputs #(
    parameter integer STABLE_TICKS = 250000
) (
    input clk,
    input rst,
    input [4:0] sw_raw,
    input btn_up,
    input btn_down,
    input btn_left,
    input btn_right,
    output [4:0] sw,
    output [3:0] buttons
);
    wire [8:0] raw_inputs;
    wire [8:0] clean_inputs;

    assign raw_inputs = {sw_raw, btn_right, btn_left, btn_down, btn_up};
    assign {sw, buttons} = clean_inputs;

    genvar channel;
    generate
        for (channel = 0; channel < 9; channel = channel + 1) begin : gen_filter
            input_debounce #(.STABLE_TICKS(STABLE_TICKS)) u_filter (
                .clk(clk),
                .rst(rst),
                .raw_in(raw_inputs[channel]),
                .clean_out(clean_inputs[channel])
            );
        end
    endgenerate
endmodule