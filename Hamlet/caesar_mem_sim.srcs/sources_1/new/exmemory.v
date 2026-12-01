`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 20:50:23
// Design Name: 
// Module Name: exmemory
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


module exmemory #(
    parameter integer SCAN_TICKS = 25000
) (
    input clk,
    input rst,
    input write_en,
    input [15:0] addr,
    input [7:0] write_byte,
    input [4:0] sw,
    input [3:0] buttons,
    output [31:0] read_word,
    output reg [7:0] led,
    output [6:0] seg,
    output dp,
    output [3:0] an
);

    wire rom_sel;
    wire ram_sel;
    wire [31:0] rom_word;
    wire [31:0] ram_word;

    assign rom_sel = (addr[15:12] == 4'h0);
    assign ram_sel = (addr[15:12] == 4'h1);

    program_rom u_rom (
        .byte_addr(addr[11:0]),
        .instr_word(rom_word)
    );

    byte_ram u_ram (
        .clk(clk),
        .write_en(write_en && ram_sel),
        .byte_addr(addr[11:0]),
        .write_byte(write_byte),
        .read_word(ram_word)
    );

    assign read_word = rom_sel             ? rom_word :
                       ram_sel             ? ram_word :
                       (addr == 16'hFFFC)  ? {27'b0, sw} :
                       (addr == 16'hFFF4) ? {28'b0, buttons} :
                                            32'h00000000;
    always @(posedge clk or posedge rst) begin
        if (rst)
            led <= 8'h00;
        else if (write_en && (addr == 16'hFFF0))
            led <= write_byte;
    end
    reg [7:0] pending_segments;
    reg [7:0] digit_segments [0:3];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pending_segments <= 8'hFF;
            digit_segments[0] <= 8'hFF;
            digit_segments[1] <= 8'hFF;
            digit_segments[2] <= 8'hFF;
            digit_segments[3] <= 8'hFF;
        end else if (write_en) begin
            case (addr)
                16'hFFF8: pending_segments <= write_byte;
                16'hFFF9: begin
                    if (!write_byte[0]) digit_segments[0] <= pending_segments;
                    if (!write_byte[1]) digit_segments[1] <= pending_segments;
                    if (!write_byte[2]) digit_segments[2] <= pending_segments;
                    if (!write_byte[3]) digit_segments[3] <= pending_segments;
                end
            endcase
        end
    end                                                   
    localparam integer SCAN_COUNT_WIDTH =
        (SCAN_TICKS > 1) ? $clog2(SCAN_TICKS) : 1;

    reg [SCAN_COUNT_WIDTH-1:0] scan_count;
    reg [1:0] scan_digit;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            scan_count <= 0;
            scan_digit <= 2'd0;
        end else if (scan_count == SCAN_TICKS - 1) begin
            scan_count <= 0;
            scan_digit <= scan_digit + 2'd1;
        end else begin
            scan_count <= scan_count + 1'b1;
        end
    end

    assign an = rst ? 4'b1111 : ~(4'b0001 << scan_digit);
    assign {dp, seg} = digit_segments[scan_digit];
endmodule
