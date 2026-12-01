`timescale 1ns / 1ps

module tb_byte_ram;
    reg clk = 1'b0;
    reg write_en = 1'b0;
    reg [11:0] byte_addr = 12'h000;
    reg [7:0] write_byte = 8'h00;
    wire [31:0] read_word;

    byte_ram dut (
        .clk(clk),
        .write_en(write_en),
        .byte_addr(byte_addr),
        .write_byte(write_byte),
        .read_word(read_word)
    );

    always #5 clk = ~clk;

    task write_ram_byte;
        input [11:0] addr;
        input [7:0] data;
        begin
            @(negedge clk);
            byte_addr = addr;
            write_byte = data;
            write_en = 1'b1;

            @(negedge clk);
            write_en = 1'b0;
        end
    endtask

    initial begin
        write_ram_byte(12'h000, 8'h78);
        write_ram_byte(12'h001, 8'h56);
        write_ram_byte(12'h002, 8'h34);
        write_ram_byte(12'h003, 8'h12);

        #1;
        if (read_word !== 32'h12345678) begin
            $display("FAIL: expected 12345678, got %08h", read_word);
            $finish;
        end

        write_ram_byte(12'h001, 8'hAA);

        #1;
        if (read_word !== 32'h1234AA78) begin
            $display("FAIL: expected 1234AA78, got %08h", read_word);
            $finish;
        end

        $display("PASS: read_word = %08h", read_word);
        $finish;
    end
endmodule