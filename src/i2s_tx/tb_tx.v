`timescale 1ns/1ps

module tb_tx;

    reg         clk;
    reg         rst_n;
    reg         bclk;
    reg         lrclk;
    wire        sdout;

    reg  [15:0] left_data;
    reg  [15:0] right_data;
    wire        tx_ready;

    integer errors = 0;
    integer tests_run = 0;

    i2s_tx uut (
        .clk(clk),
        .rst_n(rst_n),
        .bclk(bclk),
        .lrclk(lrclk),
        .sdout(sdout),
        .left_data(left_data),
        .right_data(right_data),
        .tx_ready(tx_ready)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    initial bclk = 0;
    always #160 bclk = ~bclk;

    // Golden receiver: samples sdout on bclk rising edge, checks against
    // left_data/right_data whenever a full 16-bit word completes.
    reg        prev_lrclk = 1'b1;
    reg [4:0]  rx_bit_cnt = 5'd0;
    reg [15:0] rx_shift_reg = 16'd0;
    reg        rx_current_channel = 1'b1;

    always @(posedge bclk) begin
        if (rst_n) begin
            if (lrclk != prev_lrclk) begin
                prev_lrclk         <= lrclk;
                rx_current_channel <= lrclk;
                rx_bit_cnt         <= 5'd0;
            end
            else begin
                if (rx_bit_cnt < 16) begin
                    rx_shift_reg = {rx_shift_reg[14:0], sdout};
                    rx_bit_cnt   = rx_bit_cnt + 1'b1;

                    if (rx_bit_cnt == 16) begin
                        tests_run = tests_run + 1;

                        if (rx_current_channel == 1'b0) begin
                            if (rx_shift_reg !== left_data) begin
                                $display("[FAIL] Left  Channel. Expected: %h, Got: %h", left_data, rx_shift_reg);
                                errors = errors + 1;
                            end else begin
                                $display("[PASS] Left  Channel correctly transmitted %h", rx_shift_reg);
                            end
                        end
                        else begin
                            if (rx_shift_reg !== right_data) begin
                                $display("[FAIL] Right Channel. Expected: %h, Got: %h", right_data, rx_shift_reg);
                                errors = errors + 1;
                            end else begin
                                $display("[PASS] Right Channel correctly transmitted %h", rx_shift_reg);
                            end
                        end
                    end
                end
            end
        end
    end

    initial begin
        rst_n = 0;
        lrclk = 1;
        left_data  = 16'h0000;
        right_data = 16'h0000;

        #500;
        rst_n = 1;

        @(negedge bclk);

        left_data  = 16'hAAAA;
        right_data = 16'h5555;

        lrclk = 0;
        repeat(32) @(negedge bclk);

        lrclk = 1;
        repeat(32) @(negedge bclk);

        left_data  = 16'hDEAD;
        right_data = 16'hBEEF;

        lrclk = 0;
        repeat(32) @(negedge bclk);

        lrclk = 1;
        repeat(32) @(negedge bclk);

        left_data  = 16'hFFFF;
        right_data = 16'h0000;

        lrclk = 0;
        repeat(32) @(negedge bclk);

        lrclk = 1;
        repeat(32) @(negedge bclk);

        repeat(5) @(negedge bclk);

        if (errors == 0 && tests_run > 0)
            $display("TEST RESULT: SUCCESS! 0 errors in %0d frames.", tests_run);
        else
            $display("TEST RESULT: FAILED! %0d errors in %0d frames.", errors, tests_run);

        $stop;
    end

endmodule