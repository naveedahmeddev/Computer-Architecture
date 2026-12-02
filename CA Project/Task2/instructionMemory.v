`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia 
// Engineer: ZaiNaveed

// 256 byte instruction memory, holding the Task 2 Fibonacci sequence program (fib.s).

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
        memory[12] = 8'hB7; memory[13] = 8'h03; memory[14] = 8'h01; memory[15] = 8'h00; // lui x7, 16
        memory[16] = 8'h93; memory[17] = 8'h83; memory[18] = 8'hF3; memory[19] = 8'hFF; // addi x7, x7, -1
        memory[20] = 8'h93; memory[21] = 8'h0E; memory[22] = 8'h90; memory[23] = 8'h01; // addi x29, x0, 25
        memory[24] = 8'h83; memory[25] = 8'h24; memory[26] = 8'h03; memory[27] = 8'h00; // lw x9, 0(x6)
        memory[28] = 8'h63; memory[29] = 8'hD0; memory[30] = 8'hD4; memory[31] = 8'h05; // bge x9, x29, too_big
        memory[32] = 8'h23; memory[33] = 8'hA0; memory[34] = 8'h02; memory[35] = 8'h00; // sw x0, 0(x5)
        memory[36] = 8'h13; memory[37] = 8'h06; memory[38] = 8'hA0; memory[39] = 8'h0F; // addi x12, x0, 250
        memory[40] = 8'hEF; memory[41] = 8'h00; memory[42] = 8'hC0; memory[43] = 8'h07; // jal x1, delay
        memory[44] = 8'h13; memory[45] = 8'h04; memory[46] = 8'h10; memory[47] = 8'h00; // addi x8, x0, 1
        memory[48] = 8'hE3; memory[49] = 8'hC4; memory[50] = 8'h84; memory[51] = 8'hFE; // blt x9, x8, loop
        memory[52] = 8'h13; memory[53] = 8'h05; memory[54] = 8'h04; memory[55] = 8'h00; // addi x10, x8, 0
        memory[56] = 8'hEF; memory[57] = 8'h00; memory[58] = 8'hC0; memory[59] = 8'h02; // jal x1, fib
        memory[60] = 8'h23; memory[61] = 8'hA0; memory[62] = 8'hA2; memory[63] = 8'h00; // sw x10, 0(x5)
        memory[64] = 8'h13; memory[65] = 8'h06; memory[66] = 8'hA0; memory[67] = 8'h0F; // addi x12, x0, 250
        memory[68] = 8'hEF; memory[69] = 8'h00; memory[70] = 8'h00; memory[71] = 8'h06; // jal x1, delay
        memory[72] = 8'h23; memory[73] = 8'hA0; memory[74] = 8'h02; memory[75] = 8'h00; // sw x0, 0(x5)
        memory[76] = 8'h13; memory[77] = 8'h06; memory[78] = 8'h20; memory[79] = 8'h03; // addi x12, x0, 50
        memory[80] = 8'hEF; memory[81] = 8'h00; memory[82] = 8'h40; memory[83] = 8'h05; // jal x1, delay
        memory[84] = 8'h13; memory[85] = 8'h04; memory[86] = 8'h14; memory[87] = 8'h00; // addi x8, x8, 1
        memory[88] = 8'h6F; memory[89] = 8'hF0; memory[90] = 8'h9F; memory[91] = 8'hFD; // jal x0, seq
        memory[92] = 8'h23; memory[93] = 8'hA0; memory[94] = 8'h72; memory[95] = 8'h00; // sw x7, 0(x5)
        memory[96] = 8'h6F; memory[97] = 8'hF0; memory[98] = 8'h9F; memory[99] = 8'hFB; // jal x0, loop
        memory[100] = 8'h13; memory[101] = 8'h0E; memory[102] = 8'h20; memory[103] = 8'h00; // addi x28, x0, 2
        memory[104] = 8'h63; memory[105] = 8'h4C; memory[106] = 8'hC5; memory[107] = 8'h03; // blt x10, x28, fib_ret
        memory[108] = 8'h13; memory[109] = 8'h01; memory[110] = 8'h81; memory[111] = 8'hFF; // addi x2, x2, -8
        memory[112] = 8'h23; memory[113] = 8'h22; memory[114] = 8'h11; memory[115] = 8'h00; // sw x1, 4(x2)
        memory[116] = 8'h23; memory[117] = 8'h20; memory[118] = 8'hA1; memory[119] = 8'h00; // sw x10, 0(x2)
        memory[120] = 8'h13; memory[121] = 8'h05; memory[122] = 8'hF5; memory[123] = 8'hFF; // addi x10, x10, -1
        memory[124] = 8'hEF; memory[125] = 8'hF0; memory[126] = 8'h9F; memory[127] = 8'hFE; // jal x1, fib
        memory[128] = 8'h83; memory[129] = 8'h25; memory[130] = 8'h01; memory[131] = 8'h00; // lw x11, 0(x2)
        memory[132] = 8'h23; memory[133] = 8'h20; memory[134] = 8'hA1; memory[135] = 8'h00; // sw x10, 0(x2)
        memory[136] = 8'h13; memory[137] = 8'h85; memory[138] = 8'hE5; memory[139] = 8'hFF; // addi x10, x11, -2
        memory[140] = 8'hEF; memory[141] = 8'hF0; memory[142] = 8'h9F; memory[143] = 8'hFD; // jal x1, fib
        memory[144] = 8'h83; memory[145] = 8'h25; memory[146] = 8'h01; memory[147] = 8'h00; // lw x11, 0(x2)
        memory[148] = 8'h33; memory[149] = 8'h05; memory[150] = 8'hB5; memory[151] = 8'h00; // add x10, x10, x11
        memory[152] = 8'h83; memory[153] = 8'h20; memory[154] = 8'h41; memory[155] = 8'h00; // lw x1, 4(x2)
        memory[156] = 8'h13; memory[157] = 8'h01; memory[158] = 8'h81; memory[159] = 8'h00; // addi x2, x2, 8
        memory[160] = 8'h67; memory[161] = 8'h80; memory[162] = 8'h00; memory[163] = 8'h00; // jalr x0, 0(x1)
        memory[164] = 8'h93; memory[165] = 8'h0F; memory[166] = 8'h00; memory[167] = 8'h7D; // addi x31, x0, 2000
        memory[168] = 8'h93; memory[169] = 8'h8F; memory[170] = 8'hFF; memory[171] = 8'hFF; // addi x31, x31, -1
        memory[172] = 8'hE3; memory[173] = 8'h9E; memory[174] = 8'h0F; memory[175] = 8'hFE; // bne x31, x0, delay_inner
        memory[176] = 8'h13; memory[177] = 8'h06; memory[178] = 8'hF6; memory[179] = 8'hFF; // addi x12, x12, -1
        memory[180] = 8'hE3; memory[181] = 8'h18; memory[182] = 8'h06; memory[183] = 8'hFE; // bne x12, x0, delay
        memory[184] = 8'h67; memory[185] = 8'h80; memory[186] = 8'h00; memory[187] = 8'h00; // jalr x0, 0(x1)
    end

    // little endian, so the byte at instAddress is the lowest byte
    always @(*) begin
        instruction = {memory[instAddress + 3], memory[instAddress + 2],
                       memory[instAddress + 1], memory[instAddress]};
    end

endmodule
