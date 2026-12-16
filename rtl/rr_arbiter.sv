`timescale 1ns/1ps
module rr_arbiter #(parameter integer PORTS = 3) (
    input  logic clk, rst_n,
    input  logic [PORTS-1:0] request,
    input  logic ready,
    output logic [PORTS-1:0] grant
);
    localparam integer IDX_BITS = PORTS > 1 ? $clog2(PORTS) : 1;
    logic [IDX_BITS-1:0] next_first, held;
    logic holding, valid;
    integer offset, index, chosen;

    always @* begin
        grant = '0;
        valid = holding;
        chosen = int'(held);
        index = 0;
        if (!holding) begin
            for (offset = 0; offset < PORTS; offset = offset + 1) begin
                index = int'(next_first) + offset;
                if (index >= PORTS) index = index - PORTS;
                if (!valid && request[index]) begin
                    valid = 1'b1;
                    chosen = index;
                end
            end
        end
        if (rst_n && valid) grant[chosen] = 1'b1;
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            next_first <= '0;
            held <= '0;
            holding <= 1'b0;
        end else if (valid && ready) begin
            next_first <= chosen == PORTS-1 ? '0 : IDX_BITS'(chosen + 1);
            holding <= 1'b0;
        end else if (valid) begin
            held <= IDX_BITS'(chosen);
            holding <= 1'b1;
        end
    end
endmodule
