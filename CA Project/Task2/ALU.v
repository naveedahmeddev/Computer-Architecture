`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia 
// Engineer: ZaiNaveed

// 32-bit ALU for the single-cycle RISC-V processor, with SLT added for blt and bge.

module ALU(
    input wire [31:0] A,
    input wire [31:0] B,
    input wire [3:0] ALUControl,
    output reg [31:0] ALUResult,
    output wire Zero
);

    localparam ALU_AND = 4'b0000;
    localparam ALU_OR = 4'b0001;
    localparam ALU_ADD = 4'b0010;
    localparam ALU_XOR = 4'b0011;
    localparam ALU_SLL = 4'b0100;
    localparam ALU_SRL = 4'b0101;
    localparam ALU_SUB = 4'b0110;   // BEQ uses this code too, the answer is on Zero
    localparam ALU_SLT = 4'b0111;   // blt and bge, 1 when A < B (signed)

    // A - B = A + ~B + 1, so one adder does ADD, SUB and the SLT compare
    wire sub = (ALUControl == ALU_SUB) | (ALUControl == ALU_SLT);
    wire [31:0] b_mux = sub ? ~B : B;
    wire [31:0] sum = A + b_mux + {31'd0, sub};

    wire [31:0] and_out = A & B;
    wire [31:0] or_out = A | B;
    wire [31:0] xor_out = A ^ B;

    // signed A < B: if the signs differ A is smaller when A is negative,
    // if the signs are the same A - B cannot overflow so its sign bit is the answer
    wire less = (A[31] ^ B[31]) ? A[31] : sum[31];
    wire [31:0] slt_out = {31'd0, less};

    // RV32I shifts use only the low 5 bits of the second operand
    wire [4:0] shamt = B[4:0];
    wire [31:0] sll_out = A << shamt;
    wire [31:0] srl_out = A >> shamt;

    always @(*) begin
        case (ALUControl)
            ALU_AND : ALUResult = and_out;
            ALU_OR : ALUResult = or_out;
            ALU_ADD : ALUResult = sum;
            ALU_XOR : ALUResult = xor_out;
            ALU_SLL : ALUResult = sll_out;
            ALU_SRL : ALUResult = srl_out;
            ALU_SUB : ALUResult = sum;
            ALU_SLT : ALUResult = slt_out;
            default : ALUResult = 32'd0;
        endcase
    end

    assign Zero = (ALUResult == 32'd0);

endmodule
