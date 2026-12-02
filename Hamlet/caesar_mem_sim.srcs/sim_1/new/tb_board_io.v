`timescale 1ns / 1ps

module tb_board_io;
    reg clk_100mhz = 1'b0;
    reg reset_btn = 1'b1;
    reg [4:0] sw_raw = 5'b00000;
    reg btn_up = 1'b0;

    reg [15:0] addr = 16'h0000;
    reg write_en = 1'b0;
    reg [7:0] write_byte = 8'h00;

    wire [31:0] read_word;
    wire clk_25mhz;
    wire rst;
    wire [7:0] led;
    wire [6:0] seg;
    wire dp;
    wire [3:0] an;

    integer scan_wait;

    board_io #(
        .STABLE_TICKS(4),
        .SCAN_TICKS(4)
    ) dut (
        .clk_100mhz(clk_100mhz),
        .reset_btn(reset_btn),
        .sw_raw(sw_raw),
        .btn_up(btn_up),
        .btn_down(1'b0),
        .btn_left(1'b0),
        .btn_right(1'b0),
        .addr(addr),
        .write_en(write_en),
        .write_byte(write_byte),
        .read_word(read_word),
        .clk_25mhz(clk_25mhz),
        .rst(rst),
        .led(led),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

    always #5 clk_100mhz = ~clk_100mhz;

    task check_read;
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

    task write_mem_byte;
        input [15:0] byte_addr;
        input [7:0] data;
        begin
            @(negedge clk_25mhz);
            addr = byte_addr;
            write_byte = data;
            write_en = 1'b1;
            @(negedge clk_25mhz);
            write_en = 1'b0;
        end
    endtask

    initial begin
        #100;
        reset_btn = 1'b0;
        wait (rst === 1'b0);

        check_read(16'h0000, 32'h12345678);
        check_read(16'h1000, 32'h00213941);

        @(negedge clk_25mhz);
        sw_raw = 5'b11111;
        btn_up = 1'b1;
        repeat (6) @(negedge clk_25mhz);
        check_read(16'hFFFC, 32'h0000001F);
        check_read(16'hFFF4, 32'h00000001);

        write_mem_byte(16'hFFF0, 8'hA5);
        if (led !== 8'hA5) begin
            $display("FAIL: LED expected A5, got %02h", led);
            $finish;
        end

        write_mem_byte(16'hFFF8, 8'hF9);
        write_mem_byte(16'hFFF9, 8'h0E);

        for (scan_wait = 0; scan_wait < 16 && (an !== 4'b1110);
             scan_wait = scan_wait + 1) begin
            @(negedge clk_25mhz);
        end

        if (an !== 4'b1110 || {dp, seg} !== 8'hF9) begin
            $display("FAIL: expected an=1110 segments=F9, got an=%b segments=%02h",
                     an, {dp, seg});
            $finish;
        end

        $display("PASS: board_io integration with preloaded RAM text");
        $finish;
    end

    initial begin
        #1_000_000;
        $display("FAIL: board_io integration timed out");
        $finish;
    end
endmodule