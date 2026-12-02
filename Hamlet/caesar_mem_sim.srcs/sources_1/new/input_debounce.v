`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/02 14:34:28
// Design Name: 
// Module Name: input_debounce
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module input_debounce #(
    parameter integer STABLE_TICKS = 250000
) (
    input clk,
    input rst,
    input raw_in,
    output clean_out
    );
    (* ASYNC_REG = "TRUE" *) reg [1:0] sync_ff;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            sync_ff <= 2'b00;
        end else begin
            sync_ff[0] <= raw_in;
            sync_ff[1] <= sync_ff[0];
        end
    end

    localparam integer COUNT_WIDTH =
        (STABLE_TICKS > 1) ? $clog2(STABLE_TICKS) : 1;

    reg [COUNT_WIDTH-1:0] stable_count;
    reg filtered_level;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            stable_count <= 0;
            filtered_level <= 1'b0;
        end else if (sync_ff[1] == filtered_level) begin
            stable_count <= 0;
        end else if (stable_count == STABLE_TICKS - 1) begin
            stable_count <= 0;
            filtered_level <= sync_ff[1];
        end else begin
            stable_count <= stable_count + 1'b1;
        end
    end

    assign clean_out = filtered_level;
endmodule
