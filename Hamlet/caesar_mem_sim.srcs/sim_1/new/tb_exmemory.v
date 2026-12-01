`timescale 1ns / 1ps

module tb_exmemory;
    reg clk = 1'b0;
    reg write_en = 1'b0;
    reg [15:0] addr = 16'h0000;
    reg [7:0] write_byte = 8'h00;
    reg [4:0] sw = 5'b00000;
    reg [3:0] buttons = 4'b0000;
    reg rst = 1'b0;
    wire [7:0] led;
    wire [31:0] read_word;
    wire [6:0] seg;
    wire dp;
    wire [3:0] an;
    integer scan_wait;

    exmemory #(.SCAN_TICKS(4)) dut (
        .clk(clk),
        .rst(rst),
        .write_en(write_en),
        .addr(addr),
        .write_byte(write_byte),
        .sw(sw),
        .buttons(buttons),
        .read_word(read_word),
        .led(led),
        .seg(seg),
        .dp(dp),
        .an(an)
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

    task check_scan;
        input [3:0] expected_an;
        input [7:0] expected_segments;
        begin
            if (an !== expected_an || {dp, seg} !== expected_segments) begin
                $display("FAIL: scan expected an=%b segments=%02h, got an=%b segments=%02h",
                         expected_an, expected_segments, an, {dp, seg});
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

        sw = 5'b00001;
        check_word(16'hFFFC, 32'h00000001);

        sw = 5'b10000;
        check_word(16'hFFFC, 32'h00000010);

        sw = 5'b11111;
        check_word(16'hFFFC, 32'h0000001F);

        check_word(16'hFFF4, 32'h00000000);

        buttons = 4'b0001;  // Up
        check_word(16'hFFF4, 32'h00000001);
        
        buttons = 4'b0010;  // Down
        check_word(16'hFFF4, 32'h00000002);
        
        buttons = 4'b0100;  // Left
        check_word(16'hFFF4, 32'h00000004);
        
        buttons = 4'b1000;  // Right
        check_word(16'hFFF4, 32'h00000008);
        
        write_mem_byte(16'hFFF0, 8'hA5);
        if (led !== 8'hA5) begin
            $display("FAIL: LED write expected A5, got %02h", led);
            $finish;
        end

        write_mem_byte(16'hFFF1, 8'h5A);
        if (led !== 8'hA5) begin
            $display("FAIL: LED should hold A5, got %02h", led);
            $finish;
        end

        #1;
        rst = 1'b1;
        #1;
        if (led !== 8'h00) begin
            $display("FAIL: LED reset expected 00, got %02h", led);
            $finish;
        end

        rst = 1'b0;

        write_mem_byte(16'hFFF8, 8'hF9);
        if (dut.digit_segments[0] !== 8'hFF) begin
            $display("FAIL: writing FFF8 alone changed digit 0");
            $finish;
        end
        write_mem_byte(16'hFFF9, 8'h0E);

        write_mem_byte(16'hFFF8, 8'hA4);
        write_mem_byte(16'hFFF9, 8'h0D);

        write_mem_byte(16'hFFF8, 8'hB0);
        write_mem_byte(16'hFFF9, 8'h0B);

        write_mem_byte(16'hFFF8, 8'h99);
        write_mem_byte(16'hFFF9, 8'h07);

        if ({dut.digit_segments[3], dut.digit_segments[2],
             dut.digit_segments[1], dut.digit_segments[0]} !== 32'h99B0A4F9) begin
            $display("FAIL: digits 3 to 0 expected 99 B0 A4 F9, got %02h %02h %02h %02h",
                     dut.digit_segments[3], dut.digit_segments[2],
                     dut.digit_segments[1], dut.digit_segments[0]);
            $finish;
        end

        // Wait for digit 0, for at most one full scan cycle.
        for (scan_wait = 0; scan_wait < 16 && (an !== 4'b1110);
             scan_wait = scan_wait + 1) begin
            @(negedge clk);
        end

        check_scan(4'b1110, 8'hF9);
        repeat (4) @(negedge clk);
        check_scan(4'b1101, 8'hA4);
        repeat (4) @(negedge clk);
        check_scan(4'b1011, 8'hB0);
        repeat (4) @(negedge clk);
        check_scan(4'b0111, 8'h99);
        repeat (4) @(negedge clk);
        check_scan(4'b1110, 8'hF9);

        $display("PASS: exmemory tests including four-digit display scan");            
        $finish;
    end
endmodule