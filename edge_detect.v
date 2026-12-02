module wdt_sync_edge_det (
    input  wire clk,
    input  wire rst_n,
    input  wire kick,
    output wire kick_edge
);
    reg kick_sync_0; 
    reg kick_sync_1; 
    reg kick_d;      
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            kick_sync_0 <= 1'b0;
            kick_sync_1 <= 1'b0;
            kick_d      <= 1'b0;
        end else begin
            kick_sync_0 <= kick;
            kick_sync_1 <= kick_sync_0;
            kick_d      <= kick_sync_1;
        end
    end
    assign kick_edge = kick_sync_1 & ~kick_d;

endmodule