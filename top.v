module watchdog_timer #(
    parameter integer TIMEOUT_CYCLES   = 1000, 
    parameter integer RST_PULSE_CYCLES = 8     
) (
    input  wire clk,     
    input  wire rst_n,   
    input  wire enable,  
    input  wire kick,    
    output wire wdt_rst  
);
    wire kick_edge;
    wire timeout_trig;
    wdt_sync_edge_det u_sync_edge_det (
        .clk       (clk),
        .rst_n     (rst_n),
        .kick      (kick),
        .kick_edge (kick_edge)
    );
    wdt_down_counter #(
        .TIMEOUT_CYCLES (TIMEOUT_CYCLES)
    ) u_down_counter (
        .clk          (clk),
        .rst_n        (rst_n),
        .enable       (enable),
        .kick_edge    (kick_edge),
        .wdt_rst      (wdt_rst),
        .timeout_trig (timeout_trig)
    );
    wdt_rst_gen #(
        .RST_PULSE_CYCLES (RST_PULSE_CYCLES)
    ) u_rst_gen (
        .clk          (clk),
        .rst_n        (rst_n),
        .timeout_trig (timeout_trig),
        .wdt_rst      (wdt_rst)
    );
endmodule