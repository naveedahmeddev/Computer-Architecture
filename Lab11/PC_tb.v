`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Testbench for the PC update datapath: ProgramCounter, pcAdder, branchAdder, mux2 and immGen.

module PC_tb;

    reg clk = 1'b0;
    reg rst = 1'b1;
    reg PCSrc = 1'b0;
    reg [31:0] instruction = 32'd0;

    wire [31:0] PC, PC_plus4, imm, branchTarget, PC_next;

    ProgramCounter pc_reg (.clk(clk), .rst(rst), .PC_in(PC_next), .PC_out(PC));
    pcAdder pc_add (.PC(PC), .PC_plus4(PC_plus4));
    immGen imm_gen (.instruction(instruction), .imm(imm));
    branchAdder br_add (.PC(PC), .imm(imm), .branchTarget(branchTarget));
    mux2 pc_mux (.in0(PC_plus4), .in1(branchTarget), .sel(PCSrc), .out(PC_next));

    always #5 clk = ~clk;

    initial begin
        $monitor("%0t PC=%0d PCSrc=%b instruction=%h imm=%0d target=%0d",
                 $time, PC, PCSrc, instruction, $signed(imm), branchTarget);

        // reset, then PC goes 0, 4, 8, 12
        #12 rst = 1'b0;
        #30;

        // beq x8, x0, +28 taken: 12 -> 40
        instruction = 32'h00040E63; PCSrc = 1'b1;
        #10;
        // beq x10, x0, -16 taken: 40 -> 24
        instruction = 32'hFE0508E3;
        #10;
        // same beq but not taken: 24 -> 28
        PCSrc = 1'b0;
        #10;

        // I and S immediates, PC keeps adding 4
        instruction = 32'hFF810113; // addi x2, x2, -8
        #10;
        instruction = 32'h30000393; // addi x7, x0, 768
        #10;
        instruction = 32'h00112223; // sw x1, 4(x2)
        #10;
        instruction = 32'hFE112E23; // sw x1, -4(x2)
        #10;
        $finish;
    end

endmodule
