`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Immediate generator for I, S, B, J and U type instructions, 32 bits wide.

module immGen(
    input wire [31:0] instruction,
    output reg [31:0] imm
);

    localparam OP_LOAD = 7'b0000011; // lw
    localparam OP_I = 7'b0010011; // addi
    localparam OP_JALR = 7'b1100111; // jalr
    localparam OP_STORE = 7'b0100011; // sw
    localparam OP_BRANCH = 7'b1100011; // beq, bne, blt, bge
    localparam OP_JAL = 7'b1101111; // jal
    localparam OP_LUI = 7'b0110111; // lui

    wire [6:0] opcode = instruction[6:0];

    // B and J give the offset in half words (no 0 at the end), branchAdder does the << 1
    always @(*) begin
        case (opcode)
            OP_LOAD, OP_I, OP_JALR :
                imm = {{20{instruction[31]}}, instruction[31:20]};
            OP_STORE :
                imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            OP_BRANCH :
                imm = {{20{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8]};
            OP_JAL :
                imm = {{12{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21]};
            // U type: the top 20 bits, lower 12 bits are 0
            OP_LUI :
                imm = {instruction[31:12], 12'd0};
            default :
                imm = 32'd0;
        endcase
    end

endmodule
