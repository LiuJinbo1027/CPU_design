`timescale 1ns / 1ps

module tb_input_debounce;
    reg clk = 1'b0;
    reg rst = 1'b0;
    reg raw_in = 1'b0;
    wire clean_out;

    input_debounce #(.STABLE_TICKS(4)) dut (
        .clk(clk),
        .rst(rst),
        .raw_in(raw_in),
        .clean_out(clean_out)
    );

    always #5 clk = ~clk;

    task check_level_for;
        input integer cycles;
        input expected;
        begin
            repeat (cycles) begin
                @(negedge clk);
                if (clean_out !== expected) begin
                    $display("FAIL: time=%0t raw=%b expected=%b got=%b",
                             $time, raw_in, expected, clean_out);
                    $finish;
                end
            end
        end
    endtask

    initial begin
        rst = 1'b1;
        check_level_for(2, 1'b0);
        rst = 1'b0;

        // Two short pulses separated by one low cycle.
        raw_in = 1'b1;
        check_level_for(2, 1'b0);
        raw_in = 1'b0;
        check_level_for(1, 1'b0);
        raw_in = 1'b1;
        check_level_for(2, 1'b0);
        raw_in = 1'b0;
        check_level_for(6, 1'b0);

        // Stable press.
        raw_in = 1'b1;
        check_level_for(5, 1'b0);
        check_level_for(3, 1'b1);

        // Stable release.
        raw_in = 1'b0;
        check_level_for(5, 1'b1);
        check_level_for(3, 1'b0);

        $display("PASS: input debounce filters pulses and detects press/release");
        $finish;
    end
endmodule