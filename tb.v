`timescale 1ns / 1ps
module tb_watchdog_timer;
    localparam integer CLK_PERIOD       = 10;
    localparam integer TIMEOUT_CYCLES   = 20;
    localparam integer RST_PULSE_CYCLES = 4;
    reg  clk;
    reg  rst_n;
    reg  enable;
    reg  kick;
    wire wdt_rst;
    integer pulse_cycles;
    watchdog_timer #(
        .TIMEOUT_CYCLES   (TIMEOUT_CYCLES),
        .RST_PULSE_CYCLES (RST_PULSE_CYCLES)
    ) dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .enable  (enable),
        .kick    (kick),
        .wdt_rst (wdt_rst)
    );
    initial clk = 1'b0;
    always #(CLK_PERIOD / 2) clk = ~clk;
    task send_kick;
        begin
            @(posedge clk);
            kick <= 1'b1;
            @(posedge clk);
            kick <= 1'b0;
        end
    endtask
    initial begin
        $dumpfile("wdt_sim.vcd");
        $dumpvars(0, tb_watchdog_timer);
        rst_n  = 1'b0;
        enable = 1'b0;
        kick   = 1'b0;
        pulse_cycles=1'b0;
        repeat (3) @(posedge clk);
        rst_n = 1'b1;
        $display("[%0t] Phase 1: Disabled state check...", $time);
        repeat (TIMEOUT_CYCLES + 10) @(posedge clk);
        if (wdt_rst !== 1'b0) begin
            $display("[%0t] FAIL: wdt_rst asserted while disabled.", $time);
            $finish;
        end
        $display("[%0t] PASS: Timer held in reset while enable=0.", $time);

        $display("[%0t] Phase 2: Normal periodic kicking...", $time);
        enable = 1'b1;
        repeat (3) begin
            repeat (12) @(posedge clk);
            send_kick();
            if (wdt_rst !== 1'b0) begin
                $display("[%0t] FAIL: Unexpected wdt_rst during normal operation.", $time);
                $finish;
            end
        end
        $display("[%0t] PASS: Periodic kicks prevented timeout.", $time);

        $display("[%0t] Phase 3: Missed kick (simulated software hang)...", $time);
        @(posedge wdt_rst);
        pulse_cycles = 0;
        while (wdt_rst === 1'b1) begin
            @(posedge clk);
            pulse_cycles = pulse_cycles + 1;
        end
        if (pulse_cycles == RST_PULSE_CYCLES) begin
            $display("[%0t] PASS: wdt_rst asserted for exact %0d cycles.", $time, pulse_cycles);
        end else begin
            $display("[%0t] FAIL: Expected %0d cycles, got %0d.", $time, RST_PULSE_CYCLES, pulse_cycles);
            $finish;
        end

        $display("[%0t] Phase 4: Stuck-high kick fault check...", $time);
        @(posedge clk);
        kick <= 1'b1;
        @(posedge wdt_rst);
        $display("[%0t] PASS: wdt_rst triggered despite kick stuck at 1.", $time);
        @(negedge wdt_rst);
        kick <= 1'b0;
        $display("[%0t] Phase 5: Kick immunity during active reset pulse...", $time);
        @(posedge wdt_rst);
        send_kick();
        if (wdt_rst !== 1'b1) begin
            $display("[%0t] FAIL: Kick prematurely cleared wdt_rst.", $time);
            $finish;
        end
        @(negedge wdt_rst);
        $display("[%0t] PASS: Active reset pulse ignored incoming kick.", $time);
        repeat (5) @(posedge clk);
        $display("[%0t] ALL VERIFICATION PHASES PASSED.", $time);
        $finish;
    end

endmodule