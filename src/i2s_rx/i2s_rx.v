module i2s_rx (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        bclk,
    input  wire        lrclk,
    input  wire        sdin,

    output reg  [15:0] left_data,
    output reg  [15:0] right_data,
    output reg         data_valid
    
);

    // Synchronizers for edge detection
    reg [1:0] bclk_sync;
    reg [1:0] lrclk_sync;
    wire      bclk_rising_edge;
    wire      lrclk_edge;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bclk_sync  <= {bclk, bclk};
            lrclk_sync <= 2'b00;
        end else begin
            bclk_sync  <= {bclk_sync[0], bclk};
            lrclk_sync <= {lrclk_sync[0], lrclk};
        end
    end

    assign bclk_rising_edge = (bclk_sync == 2'b01);
    assign lrclk_edge       = (lrclk_sync[1] ^ lrclk_sync[0]);

    reg [15:0] shift_reg;
    reg        is_right_channel;
    reg        lrclk_ok;
	 reg [4:0]  bit_cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt          <= 5'd0;
            shift_reg        <= 16'd0;
            left_data        <= 16'd0;
            right_data       <= 16'd0;
            data_valid       <= 1'b0;
            is_right_channel <= 1'b0;
            lrclk_ok         <= 1'b0;
        end else begin
            data_valid <= 1'b0;

            // Latch channel on WS edge; allow one latch after this edge
            if (lrclk_edge) begin
                is_right_channel <= lrclk_sync[1];
                lrclk_ok         <= 1'b1;
            end

            if (bclk_rising_edge) begin
                if (bit_cnt < 5'd15) begin
                    shift_reg <= {shift_reg[14:0], sdin};
                    bit_cnt   <= bit_cnt + 1'b1;
                end
                // 16th bit: latch completed word, gated by lrclk_ok
                else if (bit_cnt == 5'd15 && lrclk_ok) begin
                    if (is_right_channel)
                        right_data <= {shift_reg[14:0], sdin};
                    else
                        left_data  <= {shift_reg[14:0], sdin};

                    data_valid <= 1'b1;
                    bit_cnt    <= 5'd0;
                    lrclk_ok   <= 1'b0;
                end
            end
        end
    end

endmodule