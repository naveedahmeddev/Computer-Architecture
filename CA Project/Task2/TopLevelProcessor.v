`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Single-cycle RISC-V processor on the Basys 3 with blt, bge and lui added, running the Fibonacci program.

module TopLevelProcessor(
    input wire clk,
    input wire pbin,
    input wire btn,
    input wire [15:0] physical_sw,
    output wire [15:0] physical_leds
);

    // ---------------- clock and buttons ----------------
    // 100 MHz / (2 x 50) = 1 MHz CPU clock, as the project asks
    localparam HALF_COUNT = 50;

    reg [5:0] div_count = 6'd0;
    reg cpu_clk = 1'b0;

    always @(posedge clk) begin
        if (div_count == HALF_COUNT - 1) begin
            div_count <= 6'd0;
            cpu_clk <= ~cpu_clk;
        end
        else begin
            div_count <= div_count + 6'd1;
        end
    end

    wire rst, prog_btn;
    debouncer rst_db (.clk(clk), .pbin(pbin), .pbout(rst));
    debouncer prog_db (.clk(clk), .pbin(btn), .pbout(prog_btn));

    // ---------------- wires ----------------
    wire [31:0] PC, PC_plus4, PC_next, branchTarget, PC_branch, jalrTarget;
    wire [31:0] instruction, imm;
    wire [31:0] ReadData1, ReadData2, ALU_A, ALU_B, ALUResult;
    wire [31:0] memReadData, memOrALU, WriteBack;
    wire RegWrite, MemRead, MemWrite, ALUSrc, MemtoReg, Branch, Jump, Jalr, Lui, Zero, PCSrc;
    wire [1:0] ALUOp;
    wire [3:0] ALUCtrl;

    // ---------------- fetch ----------------
    ProgramCounter pc_reg (.clk(cpu_clk), .rst(rst), .PC_in(PC_next), .PC_out(PC));

    pcAdder pc_add (.PC(PC), .PC_plus4(PC_plus4));

    instructionMemory imem (.instAddress(PC), .instruction(instruction));

    // ---------------- decode ----------------
    MainControl main_ctrl (
        .opcode(instruction[6:0]), .RegWrite(RegWrite), .ALUOp(ALUOp),
        .MemRead(MemRead), .MemWrite(MemWrite), .ALUSrc(ALUSrc),
        .MemtoReg(MemtoReg), .Branch(Branch), .Jump(Jump), .Jalr(Jalr), .Lui(Lui)
    );

    RegisterFile rf (
        .clk(cpu_clk), .rst(rst), .WriteEnable(RegWrite),
        .rs1(instruction[19:15]), .rs2(instruction[24:20]), .rd(instruction[11:7]),
        .WriteData(WriteBack), .ReadData1(ReadData1), .ReadData2(ReadData2)
    );

    immGen imm_gen (.instruction(instruction), .imm(imm));

    ALUControl alu_ctrl (
        .ALUOp(ALUOp), .funct3(instruction[14:12]), .funct7(instruction[31:25]),
        .ALUControl(ALUCtrl)
    );

    // ---------------- execute ----------------
    // lui: A = 0, so the ALU gives 0 + imm
    mux2 lui_mux (.in0(ReadData1), .in1(32'd0), .sel(Lui), .out(ALU_A));
    mux2 alu_src_mux (.in0(ReadData2), .in1(imm), .sel(ALUSrc), .out(ALU_B));

    ALU alu (.A(ALU_A), .B(ALU_B), .ALUControl(ALUCtrl), .ALUResult(ALUResult), .Zero(Zero));

    // ---------------- memory ----------------
    addressDecoderTop memsys (
        .clk(cpu_clk), .rst(rst), .address(ALUResult),
        .readEnable(MemRead), .writeEnable(MemWrite), .writeData(ReadData2),
        .switches(physical_sw), .button(prog_btn),
        .readData(memReadData), .leds(physical_leds)
    );

    // ---------------- write back ----------------
    mux2 mem_to_reg_mux (.in0(ALUResult), .in1(memReadData), .sel(MemtoReg), .out(memOrALU));

    // jal and jalr write the return address PC + 4
    mux2 link_mux (.in0(memOrALU), .in1(PC_plus4), .sel(Jump | Jalr), .out(WriteBack));

    // ---------------- next PC ----------------
    branchAdder br_add (.PC(PC), .imm(imm), .branchTarget(branchTarget));

    BranchControl br_ctrl (
        .Branch(Branch), .Jump(Jump), .Zero(Zero), .funct3(instruction[14:12]), .PCSrc(PCSrc)
    );

    mux2 pc_src_mux (.in0(PC_plus4), .in1(branchTarget), .sel(PCSrc), .out(PC_branch));

    // jalr target is rs1 + imm from the ALU, lowest bit cleared
    assign jalrTarget = {ALUResult[31:1], 1'b0};

    mux2 jalr_mux (.in0(PC_branch), .in1(jalrTarget), .sel(Jalr), .out(PC_next));

endmodule
