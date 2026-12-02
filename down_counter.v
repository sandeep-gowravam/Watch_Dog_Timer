module wdt_down_counter #(
    parameter integer TIMEOUT_CYCLES = 1000
) (
    input  wire clk,
    input  wire rst_n,
    input  wire enable,
    input  wire kick_edge,
    input  wire wdt_rst,      
    output wire timeout_trig  
);
    localparam integer CNT_WIDTH = (TIMEOUT_CYCLES > 1) ? $clog2(TIMEOUT_CYCLES + 1) : 1;
    reg [CNT_WIDTH-1:0] timeout_cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            timeout_cnt <= TIMEOUT_CYCLES[CNT_WIDTH-1:0];
        end else if (wdt_rst || !enable || kick_edge) begin
            timeout_cnt <= TIMEOUT_CYCLES[CNT_WIDTH-1:0];
        end else if (timeout_cnt > {CNT_WIDTH{1'b0}}) begin
            timeout_cnt <= timeout_cnt - 1'b1;
        end
    end
    assign timeout_trig = enable && !wdt_rst && !kick_edge &&
                          (timeout_cnt == {CNT_WIDTH{1'b0}});
endmodule