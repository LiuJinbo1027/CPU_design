`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 20:28:31
// Design Name: 
// Module Name: program_rom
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


module program_rom(
    input [11:0] byte_addr,
    output [31:0] instr_word
    );
    reg [31:0] rom [0:1023];

    initial begin
        $readmemh("program.mem", rom);
    end

    assign instr_word = rom[byte_addr[11:2]];
endmodule
