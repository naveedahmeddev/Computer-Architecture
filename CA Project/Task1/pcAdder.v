`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Adds 4 to the PC to get the next instruction address.

module pcAdder(
    input wire [31:0] PC,
    output wire [31:0] PC_plus4
);

    assign PC_plus4 = PC + 32'd4;

endmodule
