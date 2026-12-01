`timescale 1ns / 1ps

module tb_program_rom;
    reg [11:0] byte_addr;
    wire [31:0] instr_word;

    program_rom dut (
        .byte_addr(byte_addr),
        .instr_word(instr_word)
    );

    task check_word;
        input [11:0] addr;
        input [31:0] expected;
        begin
            byte_addr = addr;
            #1;

            if (instr_word !== expected) begin
                $display("FAIL: addr=%03h expected=%08h got=%08h",
                         addr, expected, instr_word);
                $finish;
            end
        end
    endtask

    initial begin
        check_word(12'h000, 32'h12345678);
        check_word(12'h004, 32'h89ABCDEF);

        $display("PASS: ROM returned both expected words");
        $finish;
    end
endmodule