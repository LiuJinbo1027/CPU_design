`timescale 1ns / 1ps

module tb_exmemory;
    reg clk = 1'b0;
    reg write_en = 1'b0;
    reg [15:0] addr = 16'h0000;
    reg [7:0] write_byte = 8'h00;
    wire [31:0] read_word;

    exmemory dut (
        .clk(clk),
        .write_en(write_en),
        .addr(addr),
        .write_byte(write_byte),
        .read_word(read_word)
    );

    always #5 clk = ~clk;

    task write_mem_byte;
        input [15:0] byte_addr;
        input [7:0] data;
        begin
            @(negedge clk);
            addr = byte_addr;
            write_byte = data;
            write_en = 1'b1;

            @(negedge clk);
            write_en = 1'b0;
        end
    endtask

    task check_word;
        input [15:0] byte_addr;
        input [31:0] expected;
        begin
            addr = byte_addr;
            #1;

            if (read_word !== expected) begin
                $display("FAIL: addr=%04h expected=%08h got=%08h",
                         byte_addr, expected, read_word);
                $finish;
            end
        end
    endtask

    initial begin
        check_word(16'h0000, 32'h12345678);
        check_word(16'h0004, 32'h89ABCDEF);

        write_mem_byte(16'h1000, 8'h11);
        write_mem_byte(16'h1001, 8'h22);
        write_mem_byte(16'h1002, 8'h33);
        write_mem_byte(16'h1003, 8'h44);
        check_word(16'h1000, 32'h44332211);

        write_mem_byte(16'h0000, 8'hAA);
        check_word(16'h0000, 32'h12345678);
        check_word(16'h1000, 32'h44332211);
        check_word(16'h2000, 32'h00000000);

        $display("PASS: exmemory routes ROM and RAM correctly");
        $finish;
    end
endmodule