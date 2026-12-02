`timescale 1ns / 1ps

module board_clock_reset (
    input clk_100mhz,
    input reset_btn,
    output clk_25mhz,
    output rst
);
    wire locked;
    wire reset_request;

    clk_wiz_0 u_clock (
        .clk_in1(clk_100mhz),
        .reset(reset_btn),
        .clk_out1(clk_25mhz),
        .locked(locked)
    );

    assign reset_request = reset_btn | ~locked;

    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync;

    always @(posedge clk_25mhz or posedge reset_request) begin
        if (reset_request)
            reset_sync <= 2'b11;
        else
            reset_sync <= {reset_sync[0], 1'b0};
    end

    assign rst = reset_sync[1];
endmodule