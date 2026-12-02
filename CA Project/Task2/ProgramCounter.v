`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Program counter, loads the next PC on every rising clock edge.

module ProgramCounter(
    input wire clk,
    input wire rst,
    input wire [31:0] PC_in,
    output reg [31:0] PC_out
);

    // reset starts the program from address 0
    always @(posedge clk) begin
        if (rst)
            PC_out <= 32'd0;
        else
            PC_out <= PC_in;
    end

endmodule
