`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Testbench for instructionMemory.v. PC goes up by 4 every 10 ns, like a single-cycle CPU.

module instructionMemory_tb;

    reg clk = 1'b0;
    reg [31:0] pc = 32'd0;
    wire [31:0] instruction;

    instructionMemory imem (
        .instAddress(pc),
        .instruction(instruction)
    );

    always #5 clk = ~clk;

    // 36 instructions in fsm.s, so stop after PC = 140
    always @(posedge clk) begin
        if (pc == 32'd140)
            $finish;
        else
            pc <= pc + 32'd4;
    end

    initial
        $monitor("%0t pc=%0d instruction=%h", $time, pc, instruction);

endmodule
