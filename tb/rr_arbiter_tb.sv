`timescale 1ns/1ps
module rr_arbiter_tb;
    parameter integer PORTS = 3;
    logic clk = 0, rst_n = 0, ready = 0;
    logic [PORTS-1:0] request = '0, grant, expected;
    rr_arbiter #(.PORTS(PORTS)) dut(.*);
    always #5 clk = ~clk;

    int order[PORTS], bypasses[PORTS];
    int locked = -1, chosen, cycle, i, shift_at;
    int transfers = 0, stalls = 0, resets = 0, seed;
    int unsigned prng;
    logic [PORTS-1:0] pending = '0;
    function automatic int unsigned step(input int unsigned x);
        x ^= x << 13; x ^= x >> 17; x ^= x << 5;
        return x;
    endfunction

    initial begin
        if (!$value$plusargs("seed=%d", seed)) seed = 1;
        prng = seed;
        for (cycle = 0; cycle < 1200; cycle++) begin
            @(negedge clk);
            rst_n = (cycle % 199) != 0;
            if (!rst_n) begin
                locked = -1;
                pending = '0;
                resets++;
                for (i = 0; i < PORTS; i++) begin
                    order[i] = i;
                    bypasses[i] = 0;
                end
            end
            prng = step(prng);
            request = pending | PORTS'(prng >> 10);
            ready = prng[3] && prng[9];
            // Directed case: requester 0 appears while the last port is stalled.
            if (cycle == 1) begin
                request = '0; request[PORTS-1] = 1; ready = 0;
            end else if (cycle == 2) begin
                request = '1; ready = 0;
            end else if (cycle == 3) begin
                request = '1; ready = 1;
            end
            if (cycle >= 4 && cycle < 4 + 4*PORTS) begin
                request = '1; ready = 1;
            end
            chosen = locked;
            if (rst_n && chosen < 0)
                for (i = 0; i < PORTS; i++)
                    if (chosen < 0 && request[order[i]]) chosen = order[i];
            expected = '0;
            if (rst_n && chosen >= 0) expected[chosen] = 1;
            #1;
            if (grant !== expected)
                $fatal(1,"P=%0d seed=%0d cycle=%0d got=%b expected=%b", PORTS,seed,cycle,grant,expected);
            pending = rst_n ? request : '0;
            if (rst_n && chosen >= 0 && ready) begin
                transfers++;
                pending[chosen] = 0;
                // Queue oracle: put earlier (unselected) ports after the tail,
                // so the port following the chosen one goes first.
                shift_at = 0;
                for (i = 0; i < PORTS; i++) if (order[i] == chosen) shift_at = i+1;
                repeat (shift_at) begin
                    int first;
                    first = order[0];
                    for (i = 1; i < PORTS; i++) order[i-1] = order[i];
                    order[PORTS-1] = first;
                end
                locked = -1;
                for (i = 0; i < PORTS; i++) begin
                    if (!request[i] || i == chosen) bypasses[i] = 0;
                    else bypasses[i]++;
                    if (bypasses[i] >= PORTS)
                        $fatal(1,"persistent requester %0d bypassed %0d acceptances",i,bypasses[i]);
                end
            end else if (rst_n && chosen >= 0) begin
                locked = chosen;
                stalls++;
            end
        end
        if (!transfers || !stalls || !resets) $fatal(1,"coverage missing");
        $display("PASS P=%0d seed=%0d cycles=1200 transfers=%0d stalls=%0d resets=%0d",
                 PORTS,seed,transfers,stalls,resets);
        $finish;
    end
endmodule
