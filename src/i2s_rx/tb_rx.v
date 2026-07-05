`timescale 1ns/1ps

module tb_rx;

    parameter CLK_PERIOD  = 20;
    parameter BCLK_PERIOD = 160;

    reg         clk;
    reg         rst_n;
    reg         bclk;
    reg         lrclk;
    reg         sdin;
    wire [15:0] left_data;
    wire [15:0] right_data;
    wire        data_valid;
    

    i2s_rx dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .bclk       (bclk),
        .lrclk      (lrclk),
        .sdin       (sdin),
        .left_data  (left_data),
        .right_data (right_data),
        .data_valid (data_valid)
    );

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    initial bclk = 0;
    always #(BCLK_PERIOD/2) bclk = ~bclk;

    initial begin
        rst_n = 0;
        lrclk = 0;
        sdin  = 0;
        repeat (5) @(posedge clk);
        rst_n = 1;
    end

    reg [15:0] left_word  = 16'b1000000000000001;
    reg [15:0] right_word = 16'b1010101010101010;
    reg [15:0] sr;
    integer    i;

    initial begin
        wait (rst_n == 1);

        // Left word, MSB first
        lrclk = 0;
        sr = left_word;
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge bclk);
            sdin = sr[15];
            sr = {sr[14:0], 1'b0};
        end

        // Right word, MSB first
        lrclk = 1;
        sr = right_word;
        for (i = 0; i < 16; i = i + 1) begin
            @(negedge bclk);
            sdin = sr[15];
            sr = {sr[14:0], 1'b0};
        end

        // tail cycles so right_data has time to latch
        lrclk = 0;
        repeat (5) @(negedge bclk);

        $display("left_data  = %b (expected %b)", left_data,  left_word);
        $display("right_data = %b (expected %b)", right_data, right_word);
        if (left_data === left_word && right_data === right_word)
            $display("*** PASS ***");
        else
            $display("*** FAIL ***");

        $stop;
    end

endmodule