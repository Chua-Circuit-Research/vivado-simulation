`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 05:44:31 PM
// Design Name: 
// Module Name: chua_chaos
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

module chua_chaos (
    input wire clk,
    input wire reset,
    output reg signed [31:0] x,
    output reg signed [31:0] y,
    output reg signed [31:0] z
);

    // Fixed-point Q8.24 constants (value * 2^24)
    localparam signed [31:0] DT    = 32'sd83886;    // 0.005
    localparam signed [31:0] ALPHA = 32'sd261724569; // 15.6
    localparam signed [31:0] BETA  = 32'sd469762048; // 28.0
    localparam signed [31:0] M0    = -32'sd19173961; // -1.143
    localparam signed [31:0] M1    = -32'sd11978932; // -0.714
    localparam signed [31:0] ONE   = 32'sd16777216;  // 1.0

    // Signed fixed-point multiplication helper function (Q8.24 * Q8.24 -> Q8.24)
    function signed [31:0] fmul;
        input signed [31:0] a;
        input signed [31:0] b;
        reg signed [63:0] prod;
        begin
            prod = a * b;
            fmul = prod >>> 24;
        end
    endfunction

    // Piecewise-linear Chua's diode function h(x)
    reg signed [31:0] hx;
    always @(*) begin
        if (x > ONE)
            hx = fmul(M1, x) + (M0 - M1);
        else if (x < -ONE)
            hx = fmul(M1, x) - (M0 - M1);
        else
            hx = fmul(M0, x);
    end

    // Derivatives (all strictly signed 32-bit, no part-selects)
    wire signed [31:0] dx_dt = fmul(ALPHA, (y - x - hx));
    wire signed [31:0] dy_dt = x - y + z;
    wire signed [31:0] dz_dt = fmul(-BETA, y);

    // Sequential state update
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            x <= 32'sd11744051; // 0.7
            y <= 32'sd0;        // 0.0
            z <= 32'sd0;        // 0.0
        end else begin
            x <= x + fmul(DT, dx_dt);
            y <= y + fmul(DT, dy_dt);
            z <= z + fmul(DT, dz_dt);
        end
    end

endmodule