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


module exmemory(
    input clk,
    input write_en,
    input [15:0] addr,
    input [7:0] write_byte,
    output [31:0] read_word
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

    assign read_word = rom_sel ? rom_word :
                       ram_sel ? ram_word : 32'h00000000;
endmodule
