`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia 
// Engineer: ZaiNaveed

// 256 byte instruction memory, holding the machine code of the Lab 10 FSM program (fsm.s).

module instructionMemory#(
    parameter OPERAND_LENGTH = 31
)(
    input [OPERAND_LENGTH:0] instAddress,
    output reg [31:0] instruction
);

    reg [7:0] memory [0:255];

    // 4 bytes per instruction, lowest byte first
    initial begin
        memory[0] = 8'h13; memory[1] = 8'h01; memory[2] = 8'h00; memory[3] = 8'h10; // addi x2, x0, 256
        memory[4] = 8'h93; memory[5] = 8'h02; memory[6] = 8'h00; memory[7] = 8'h10; // addi x5, x0, 256
        memory[8] = 8'h13; memory[9] = 8'h03; memory[10] = 8'h00; memory[11] = 8'h20; // addi x6, x0, 512
        memory[12] = 8'h93; memory[13] = 8'h03; memory[14] = 8'h00; memory[15] = 8'h30; // addi x7, x0, 768
        memory[16] = 8'h23; memory[17] = 8'hA0; memory[18] = 8'h02; memory[19] = 8'h00; // sw x0, 0(x5)
        memory[20] = 8'h03; memory[21] = 8'hA5; memory[22] = 8'h03; memory[23] = 8'h00; // lw x10, 0(x7)
        memory[24] = 8'hE3; memory[25] = 8'h1C; memory[26] = 8'h05; memory[27] = 8'hFE; // bne x10, x0, wait
        memory[28] = 8'h03; memory[29] = 8'h25; memory[30] = 8'h03; memory[31] = 8'h00; // lw x10, 0(x6)
        memory[32] = 8'hE3; memory[33] = 8'h08; memory[34] = 8'h05; memory[35] = 8'hFE; // beq x10, x0, wait
        memory[36] = 8'hEF; memory[37] = 8'h00; memory[38] = 8'h80; memory[39] = 8'h00; // jal x1, countdown
        memory[40] = 8'h6F; memory[41] = 8'hF0; memory[42] = 8'h9F; memory[43] = 8'hFE; // jal x0, wait
        memory[44] = 8'h13; memory[45] = 8'h01; memory[46] = 8'h81; memory[47] = 8'hFF; // addi x2, x2, -8
        memory[48] = 8'h23; memory[49] = 8'h22; memory[50] = 8'h11; memory[51] = 8'h00; // sw x1, 4(x2)
        memory[52] = 8'h23; memory[53] = 8'h20; memory[54] = 8'h81; memory[55] = 8'h00; // sw x8, 0(x2)
        memory[56] = 8'h13; memory[57] = 8'h04; memory[58] = 8'h05; memory[59] = 8'h00; // addi x8, x10, 0
        memory[60] = 8'h23; memory[61] = 8'hA0; memory[62] = 8'h82; memory[63] = 8'h00; // sw x8, 0(x5)
        memory[64] = 8'h63; memory[65] = 8'h0E; memory[66] = 8'h04; memory[67] = 8'h00; // beq x8, x0, count_done
        memory[68] = 8'hEF; memory[69] = 8'h00; memory[70] = 8'h80; memory[71] = 8'h02; // jal x1, delay
        memory[72] = 8'h63; memory[73] = 8'h16; memory[74] = 8'h05; memory[75] = 8'h00; // bne x10, x0, count_reset
        memory[76] = 8'h13; memory[77] = 8'h04; memory[78] = 8'hF4; memory[79] = 8'hFF; // addi x8, x8, -1
        memory[80] = 8'h6F; memory[81] = 8'hF0; memory[82] = 8'hDF; memory[83] = 8'hFE; // jal x0, count_loop
        memory[84] = 8'h13; memory[85] = 8'h04; memory[86] = 8'h00; memory[87] = 8'h00; // addi x8, x0, 0
        memory[88] = 8'h23; memory[89] = 8'hA0; memory[90] = 8'h02; memory[91] = 8'h00; // sw x0, 0(x5)
        memory[92] = 8'h03; memory[93] = 8'h24; memory[94] = 8'h01; memory[95] = 8'h00; // lw x8, 0(x2)
        memory[96] = 8'h83; memory[97] = 8'h20; memory[98] = 8'h41; memory[99] = 8'h00; // lw x1, 4(x2)
        memory[100] = 8'h13; memory[101] = 8'h01; memory[102] = 8'h81; memory[103] = 8'h00; // addi x2, x2, 8
        memory[104] = 8'h67; memory[105] = 8'h80; memory[106] = 8'h00; memory[107] = 8'h00; // jalr x0, 0(x1)
        memory[108] = 8'h13; memory[109] = 8'h0E; memory[110] = 8'h20; memory[111] = 8'h4E; // addi x28, x0, 1250
        memory[112] = 8'h93; memory[113] = 8'h0E; memory[114] = 8'h00; memory[115] = 8'h7D; // addi x29, x0, 2000
        memory[116] = 8'h03; memory[117] = 8'hA5; memory[118] = 8'h03; memory[119] = 8'h00; // lw x10, 0(x7)
        memory[120] = 8'h63; memory[121] = 8'h1A; memory[122] = 8'h05; memory[123] = 8'h00; // bne x10, x0, delay_end
        memory[124] = 8'h93; memory[125] = 8'h8E; memory[126] = 8'hFE; memory[127] = 8'hFF; // addi x29, x29, -1
        memory[128] = 8'hE3; memory[129] = 8'h9A; memory[130] = 8'h0E; memory[131] = 8'hFE; // bne x29, x0, delay_inner
        memory[132] = 8'h13; memory[133] = 8'h0E; memory[134] = 8'hFE; memory[135] = 8'hFF; // addi x28, x28, -1
        memory[136] = 8'hE3; memory[137] = 8'h14; memory[138] = 8'h0E; memory[139] = 8'hFE; // bne x28, x0, delay_outer
        memory[140] = 8'h67; memory[141] = 8'h80; memory[142] = 8'h00; memory[143] = 8'h00; // jalr x0, 0(x1)
    end

    // little endian, so the byte at instAddress is the lowest byte
    always @(*) begin
        instruction = {memory[instAddress + 3], memory[instAddress + 2],
                       memory[instAddress + 1], memory[instAddress]};
    end

endmodule
