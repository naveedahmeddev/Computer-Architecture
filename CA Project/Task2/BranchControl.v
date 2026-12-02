`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Branch control, decides PCSrc for beq, bne, blt, bge and jal.

module BranchControl(
    input wire Branch,
    input wire Jump,
    input wire Zero,
    input wire [2:0] funct3,
    output wire PCSrc
);

    // beq (000) and bge (101) branch when Zero = 1,
    // bne (001) and blt (100) branch when Zero = 0.
    // For blt and bge the ALU does SLT, so Zero = 0 means A < B.
    wire flip = funct3[0] ^ funct3[2];

    assign PCSrc = (Branch & (Zero ^ flip)) | Jump;

endmodule
