`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 06:05:06 PM
// Design Name: 
// Module Name: tb_chua_chaos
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

module tb_chua_chaos;

    reg clk;
    reg reset;
    wire signed [31:0] x;
    wire signed [31:0] y;
    wire signed [31:0] z;

    integer file;

    // Connect testbench to your chaos module
    chua_chaos uut (
        .clk(clk),
        .reset(reset),
        .x(x),
        .y(y),
        .z(z)
    );

    // Generate a 100 MHz clock (toggles every 5 ns)
    always #5 clk = ~clk;

    initial begin
        file = $fopen("chua_output.csv", "w");
        $fwrite(file, "x,y,z\n");

        clk = 0;
        reset = 1;
        #20;          // Hold reset for 20 ns
        reset = 0;

        // Run for 30,000 clock cycles and log coordinates
        repeat (100000) begin
            @(posedge clk);
            $fwrite(file, "%d,%d,%d\n", x, y, z);
        end

        $fclose(file);
        $finish;
    end

endmodule