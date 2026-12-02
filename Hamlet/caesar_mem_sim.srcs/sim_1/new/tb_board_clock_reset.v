`timescale 1ns / 1ps

module tb_board_clock_reset;
    reg clk_100mhz = 1'b0;
    reg reset_btn = 1'b1;
    wire clk_25mhz;
    wire rst;

    integer release_edges = 0;
    realtime first_edge;
    realtime period_ns;

    board_clock_reset dut (
        .clk_100mhz(clk_100mhz),
        .reset_btn(reset_btn),
        .clk_25mhz(clk_25mhz),
        .rst(rst)
    );

    always #5 clk_100mhz = ~clk_100mhz;

    // Count output clock edges after the reset request is released.
    always @(posedge clk_25mhz or posedge dut.reset_request) begin
        if (dut.reset_request)
            release_edges <= 0;
        else if (release_edges < 2)
            release_edges <= release_edges + 1;
    end

    always @(negedge clk_25mhz) begin
        if (dut.reset_request === 1'b0 &&
            rst !== (release_edges < 2)) begin
            $display("FAIL: reset release timing, edges=%0d rst=%b",
                     release_edges, rst);
            $finish;
        end
    end

    initial begin
        #100;
        reset_btn = 1'b0;

        wait (rst === 1'b0);
        if (dut.locked !== 1'b1) begin
            $display("FAIL: reset released before clock lock");
            $finish;
        end

        @(posedge clk_25mhz);
        first_edge = $realtime;
        @(posedge clk_25mhz);
        period_ns = $realtime - first_edge;

        if (period_ns < 39.9 || period_ns > 40.1) begin
            $display("FAIL: expected 40 ns, got %0.3f ns", period_ns);
            $finish;
        end

        // Press reset between clock edges.
        #1;
        reset_btn = 1'b1;
        #1;
        if (rst !== 1'b1) begin
            $display("FAIL: reset did not assert between clock edges");
            $finish;
        end

        $display("PASS: clock period = %0.3f ns, reset timing correct", period_ns);
        $finish;
    end

    initial begin
        #1_000_000;
        $display("FAIL: timed out waiting for clock lock and reset release");
        $finish;
    end
endmodule