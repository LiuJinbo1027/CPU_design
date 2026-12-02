`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/30 19:59:23
// Design Name: 
// Module Name: byte_ram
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


module byte_ram(
    input clk,
    input write_en,
    input [11:0] byte_addr,
    input [7:0] write_byte,
    output [31:0] read_word
    );
    reg [31:0] mem [0:1023];
    wire [9:0] word_addr;
    initial begin
        $readmemh("data.mem", mem);
    end

    assign word_addr = byte_addr[11:2];
    assign read_word = mem[word_addr];

    always @(posedge clk) begin
        if (write_en) begin
            case (byte_addr[1:0])
                2'b00: mem[word_addr][7:0]   <= write_byte;
                2'b01: mem[word_addr][15:8]  <= write_byte;
                2'b10: mem[word_addr][23:16] <= write_byte;
                2'b11: mem[word_addr][31:24] <= write_byte;
            endcase
        end
    end
endmodule
