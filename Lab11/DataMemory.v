`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// 512 x 32 data memory. Write on the rising clock edge, read right away.

module DataMemory (
    input wire clk,
    input wire memwrite,
    input wire [31:0] addr,
    input wire [31:0] writedata,
    output wire [31:0] datamemout
);

    reg [31:0] mem [0:511];

    always @(posedge clk) begin
        if (memwrite)
            mem[addr[8:0]] <= writedata;
    end

    // single cycle CPU needs lw data in the same cycle, so the read is not clocked
    assign datamemout = mem[addr[8:0]];

endmodule
