`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Branch target = PC + (imm << 1).

module branchAdder(
    input wire [31:0] PC,
    input wire [31:0] imm,
    output wire [31:0] branchTarget
);

    // imm counts half words, so shift left by 1 to get bytes
    assign branchTarget = PC + (imm << 1);

endmodule
