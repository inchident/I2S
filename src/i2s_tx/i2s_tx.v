module i2s_tx (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        bclk,
    input  wire        lrclk,
    output reg         sdout,

    input  wire [15:0] left_data,
    input  wire [15:0] right_data,
    output reg         tx_ready
);

    reg [1:0] bclk_sync;
    reg [1:0] lrclk_sync;
    wire      bclk_falling_edge;
    wire      lrclk_edge;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bclk_sync  <= 2'b00;
            lrclk_sync <= 2'b00;
        end else begin
            bclk_sync  <= {bclk_sync[0], bclk};
            lrclk_sync <= {lrclk_sync[0], lrclk};
        end
    end

    assign bclk_falling_edge = (bclk_sync == 2'b10);
    assign lrclk_edge        = (lrclk_sync[1] ^ lrclk_sync[0]);

    reg [4:0]  bit_cnt;
    reg [15:0] shift_reg;
    reg        is_right_channel;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt          <= 5'd0;

                if (lrclk_sync[1])
                    shift_reg <= right_data;
                else
                    shift_reg <= left_data;

            sdout            <= 1'b0;
            tx_ready         <= 1'b0;
            is_right_channel <= 1'b0;
        end else begin
            tx_ready <= 1'b0;

            if (lrclk_edge) begin
                // WS edge: outgoing bit is previous word's LSB, then load new word
                bit_cnt          <= 5'd0;
                is_right_channel <= lrclk_sync[1];
                sdout            <= shift_reg[15];

                if (!lrclk_sync[1])
                    shift_reg <= right_data;
                else
                    shift_reg <= left_data;

                tx_ready <= 1'b1;
            end
            else if (bclk_falling_edge) begin
                if (bit_cnt < 16) begin
                    sdout     <= shift_reg[15];
                    shift_reg <= {shift_reg[14:0], 1'b0};
                    bit_cnt   <= bit_cnt + 1'b1;
                end
            end
        end
    end

endmodule