`timescale 1ns / 1ps

module tb_board_inputs;
    reg clk = 1'b0;
    reg rst = 1'b0;
    reg [4:0] sw_raw = 5'b00000;
    reg [3:0] buttons_raw = 4'b0000;
    reg [15:0] addr = 16'hFFF4;

    wire [4:0] sw;
    wire [3:0] buttons;
    wire [31:0] read_word;

    integer button_index;

    board_inputs #(.STABLE_TICKS(4)) u_inputs (
        .clk(clk),
        .rst(rst),
        .sw_raw(sw_raw),
        .btn_up(buttons_raw[0]),
        .btn_down(buttons_raw[1]),
        .btn_left(buttons_raw[2]),
        .btn_right(buttons_raw[3]),
        .sw(sw),
        .buttons(buttons)
    );

    exmemory u_memory (
        .clk(clk),
        .rst(rst),
        .write_en(1'b0),
        .addr(addr),
        .write_byte(8'h00),
        .sw(sw),
        .buttons(buttons),
        .read_word(read_word)
    );

    always #5 clk = ~clk;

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
        rst = 1'b1;
        repeat (2) @(negedge clk);
        rst = 1'b0;

        // A short pulse on Up must leave the button register at zero.
        buttons_raw = 4'b0001;
        repeat (2) @(negedge clk);
        check_word(16'hFFF4, 32'h00000000);
        buttons_raw = 4'b0000;
        repeat (6) @(negedge clk);
        check_word(16'hFFF4, 32'h00000000);

        // Each direction must reach its agreed bit.
        for (button_index = 0; button_index < 4; button_index = button_index + 1) begin
            @(negedge clk);
            buttons_raw = 4'b0001 << button_index;
            repeat (6) @(negedge clk);
            check_word(16'hFFF4, 32'h00000001 << button_index);
        end

        @(negedge clk);
        buttons_raw = 4'b0000;
        sw_raw = 5'b10000;
        repeat (6) @(negedge clk);
        check_word(16'hFFF4, 32'h00000000);
        check_word(16'hFFFC, 32'h00000010);

        $display("PASS: board inputs reach exmemory after debounce");
        $finish;
    end
endmodule