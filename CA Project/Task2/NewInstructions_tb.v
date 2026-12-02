`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Unit test for blt, bge and lui: MainControl, immGen, ALUControl, ALU (SLT) and BranchControl.

module NewInstructions_tb;

    reg [31:0] instruction;
    wire RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg, Branch, Jump, Jalr, Lui;
    wire [1:0] ALUOp;
    wire [31:0] imm;
    wire [3:0] ALUCtrl;
    reg [31:0] A, B;
    wire [31:0] ALUResult;
    wire Zero, PCSrc;
    reg [7:0] pass = 8'd0;
    reg [7:0] fail = 8'd0;

    MainControl main_ctrl (
        .opcode(instruction[6:0]), .RegWrite(RegWrite), .ALUOp(ALUOp),
        .MemRead(MemRead), .MemWrite(MemWrite), .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg), .Branch(Branch), .Jump(Jump), .Jalr(Jalr), .Lui(Lui)
    );
    immGen imm_gen (.instruction(instruction), .imm(imm));
    ALUControl alu_ctrl (.ALUOp(ALUOp), .funct3(instruction[14:12]), .funct7(instruction[31:25]), .ALUControl(ALUCtrl));
    ALU alu (.A(A), .B(B), .ALUControl(ALUCtrl), .ALUResult(ALUResult), .Zero(Zero));
    BranchControl br_ctrl (.Branch(Branch), .Jump(Jump), .Zero(Zero), .funct3(instruction[14:12]), .PCSrc(PCSrc));

    initial begin
        // lui x7, 16 = 0x000103B7: x7 should get 0x00010000
        instruction = 32'h000103B7; A = 32'd0; B = 32'd0;
        #10;
        if (RegWrite && ALUSrc && Lui && !Branch && imm == 32'h00010000) begin pass = pass + 1; $display("PASS lui x7, 16: imm = %h, Lui = 1, RegWrite = 1", imm); end
        else begin fail = fail + 1; $display("FAIL lui: imm = %h Lui = %b RegWrite = %b", imm, Lui, RegWrite); end
        // in the CPU A = 0 for lui, so the ALU adds 0 + imm
        B = imm;
        #10;
        if (ALUResult == 32'h00010000) begin pass = pass + 1; $display("PASS lui ALU: 0 + imm = %h", ALUResult); end
        else begin fail = fail + 1; $display("FAIL lui ALU: %h", ALUResult); end

        // blt x10, x28, +56 = 0x03C54C63
        instruction = 32'h03C54C63;
        A = 32'd1; B = 32'd2;
        #10;
        if (ALUCtrl == 4'b0111 && ALUResult == 32'd1 && PCSrc) begin pass = pass + 1; $display("PASS blt 1 < 2: SLT = %0d, taken", ALUResult); end
        else begin fail = fail + 1; $display("FAIL blt 1 < 2: ctrl = %b SLT = %0d PCSrc = %b", ALUCtrl, ALUResult, PCSrc); end
        A = 32'd5; B = 32'd2;
        #10;
        if (ALUResult == 32'd0 && !PCSrc) begin pass = pass + 1; $display("PASS blt 5 < 2: SLT = %0d, not taken", ALUResult); end
        else begin fail = fail + 1; $display("FAIL blt 5 < 2: SLT = %0d PCSrc = %b", ALUResult, PCSrc); end
        // signed check: -1 < 1 is true, an unsigned compare would say false
        A = 32'hFFFFFFFF; B = 32'd1;
        #10;
        if (ALUResult == 32'd1 && PCSrc) begin pass = pass + 1; $display("PASS blt -1 < 1 (signed): taken"); end
        else begin fail = fail + 1; $display("FAIL blt -1 < 1: SLT = %0d PCSrc = %b", ALUResult, PCSrc); end
        A = 32'd1; B = 32'hFFFFFFFF;
        #10;
        if (ALUResult == 32'd0 && !PCSrc) begin pass = pass + 1; $display("PASS blt 1 < -1 (signed): not taken"); end
        else begin fail = fail + 1; $display("FAIL blt 1 < -1: SLT = %0d PCSrc = %b", ALUResult, PCSrc); end
        // big numbers with different signs, A - B would overflow here
        A = 32'h80000000; B = 32'h7FFFFFFF;
        #10;
        if (ALUResult == 32'd1 && PCSrc) begin pass = pass + 1; $display("PASS blt min_int < max_int: taken"); end
        else begin fail = fail + 1; $display("FAIL blt min_int < max_int: SLT = %0d", ALUResult); end

        // bge x10, x29, +16 = 0x01D55863
        instruction = 32'h01D55863;
        A = 32'd30; B = 32'd25;
        #10;
        if (ALUCtrl == 4'b0111 && PCSrc) begin pass = pass + 1; $display("PASS bge 30 >= 25: taken"); end
        else begin fail = fail + 1; $display("FAIL bge 30 >= 25: PCSrc = %b", PCSrc); end
        A = 32'd25; B = 32'd25;
        #10;
        if (PCSrc) begin pass = pass + 1; $display("PASS bge 25 >= 25: taken"); end
        else begin fail = fail + 1; $display("FAIL bge 25 >= 25: PCSrc = %b", PCSrc); end
        A = 32'd7; B = 32'd25;
        #10;
        if (!PCSrc) begin pass = pass + 1; $display("PASS bge 7 >= 25: not taken"); end
        else begin fail = fail + 1; $display("FAIL bge 7 >= 25: PCSrc = %b", PCSrc); end
        A = 32'hFFFFFFF6; B = 32'd0;
        #10;
        if (!PCSrc) begin pass = pass + 1; $display("PASS bge -10 >= 0 (signed): not taken"); end
        else begin fail = fail + 1; $display("FAIL bge -10 >= 0: PCSrc = %b", PCSrc); end

        // beq and bne must still use SUB
        instruction = 32'h00040E63; // beq x8, x0, +28
        A = 32'd0; B = 32'd0;
        #10;
        if (ALUCtrl == 4'b0110 && PCSrc) begin pass = pass + 1; $display("PASS beq 0 == 0: SUB, taken"); end
        else begin fail = fail + 1; $display("FAIL beq: ctrl = %b PCSrc = %b", ALUCtrl, PCSrc); end
        instruction = 32'hFE051CE3; // bne x10, x0, -8
        A = 32'd3; B = 32'd0;
        #10;
        if (ALUCtrl == 4'b0110 && PCSrc) begin pass = pass + 1; $display("PASS bne 3 != 0: SUB, taken"); end
        else begin fail = fail + 1; $display("FAIL bne: ctrl = %b PCSrc = %b", ALUCtrl, PCSrc); end

        $display("%0d passed, %0d failed", pass, fail);
        $finish;
    end

endmodule
