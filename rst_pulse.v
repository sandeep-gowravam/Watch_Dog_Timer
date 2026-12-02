module wdt_rst_gen #(
    parameter integer RST_PULSE_CYCLES = 8
) (
    input  wire clk,
    input  wire rst_n,
    input  wire timeout_trig,
    output reg  wdt_rst
);
    localparam integer RST_WIDTH = (RST_PULSE_CYCLES > 1) ? $clog2(RST_PULSE_CYCLES + 1) : 1;
    reg [RST_WIDTH-1:0] rst_cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wdt_rst <= 1'b0;
            rst_cnt <= {RST_WIDTH{1'b0}};
        end else if (wdt_rst) begin
            if (rst_cnt > {{(RST_WIDTH-1){1'b0}}, 1'b1}) begin
                rst_cnt <= rst_cnt - 1'b1;
            end else begin
                wdt_rst <= 1'b0;
                rst_cnt <= {RST_WIDTH{1'b0}};
            end
        end else if (timeout_trig) begin
            wdt_rst <= 1'b1;
            rst_cnt <= RST_PULSE_CYCLES[RST_WIDTH-1:0];
        end
    end
endmodule