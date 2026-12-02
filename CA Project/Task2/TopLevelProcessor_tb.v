`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Testbench for TopLevelProcessor at 1 MHz running fib.s: the sequence fib(1) ... fib(n) on the LEDs.

module TopLevelProcessor_tb;

    reg clk = 1'b0;
    reg pbin = 1'b1;
    reg btn = 1'b0;
    reg [15:0] physical_sw = 16'd0;
    wire [15:0] physical_leds;

    // every number the LEDs show (blanks skipped), in order
    reg [15:0] seq [0:31];
    reg [5:0] cnt = 6'd0;

    // counts to show blt and bge going both ways, and the lowest sp
    reg [31:0] blt_taken = 32'd0, blt_not = 32'd0, bge_taken = 32'd0, bge_not = 32'd0;
    reg [31:0] min_sp = 32'd256;
    reg [7:0] pass = 8'd0;
    reg [7:0] fail = 8'd0;

    TopLevelProcessor cpu (
        .clk(clk), .pbin(pbin), .btn(btn),
        .physical_sw(physical_sw), .physical_leds(physical_leds)
    );

    // 100 MHz board clock, the CPU clock inside is 1 MHz
    always #5 clk = ~clk;

    // the 1 s delay is 1,000,000 clocks, too long to simulate, so make the
    // inner count 4 instead of 2000 (addi x31, x0, 4 at address 164): 1 s becomes about 2.75 ms
    initial begin
        #1;
        cpu.imem.memory[166] = 8'h40;
        cpu.imem.memory[167] = 8'h00;
    end

    // watch the new instructions and the stack on every CPU clock
    always @(posedge cpu.cpu_clk) begin
        if (!pbin) begin
            if (cpu.instruction[6:0] == 7'b1100011 && cpu.instruction[14:12] == 3'b100) begin
                if (cpu.PCSrc) blt_taken <= blt_taken + 1;
                else blt_not <= blt_not + 1;
            end
            if (cpu.instruction[6:0] == 7'b1100011 && cpu.instruction[14:12] == 3'b101) begin
                if (cpu.PCSrc) bge_taken <= bge_taken + 1;
                else bge_not <= bge_not + 1;
            end
            // sp is set by the first instruction, so start checking after it
            if (cpu.PC > 32'd4 && cpu.rf.regs[2] < min_sp) min_sp <= cpu.rf.regs[2];
        end
    end

    // save each number shown, the blanks in between are skipped
    always @(physical_leds) begin
        $display("%0d us  LEDs = %0d", $time / 1000, physical_leds);
        if (physical_leds != 16'd0 && cnt < 6'd32) begin
            seq[cnt] = physical_leds;
            cnt = cnt + 1;
        end
    end

    initial begin
        // n = 5, hold reset for 2 CPU clocks
        physical_sw = 16'd5;
        #2500 pbin = 1'b0;

        // lui x7, 16 runs at PC 12, then addi makes 0xFFFF
        #8000;
        if (cpu.rf.regs[7] == 32'h0000FFFF) begin pass = pass + 1; $display("PASS lui x7, 16 then addi x7, x7, -1: x7 = %h", cpu.rf.regs[7]); end
        else begin fail = fail + 1; $display("FAIL x7 = %h", cpu.rf.regs[7]); end

        // one round of n = 5 is about 2.75 + 5 x 3.3 ms
        #22000000;
        if (cnt >= 6'd5 && seq[0] == 16'd1 && seq[1] == 16'd1 && seq[2] == 16'd2 && seq[3] == 16'd3 && seq[4] == 16'd5) begin
            pass = pass + 1; $display("PASS n = 5: %0d %0d %0d %0d %0d", seq[0], seq[1], seq[2], seq[3], seq[4]);
        end
        else begin fail = fail + 1; $display("FAIL n = 5: %0d %0d %0d %0d %0d (cnt %0d)", seq[0], seq[1], seq[2], seq[3], seq[4], cnt); end

        // n = 12, reset the CPU so the sequence starts from 1 again
        physical_sw = 16'd12;
        pbin = 1'b1; #2500 cnt = 6'd0; pbin = 1'b0;
        #60000000;
        if (cnt >= 6'd12 && seq[5] == 16'd8 && seq[9] == 16'd55 && seq[11] == 16'd144) begin
            pass = pass + 1; $display("PASS n = 12: ... %0d %0d %0d %0d", seq[8], seq[9], seq[10], seq[11]);
        end
        else begin fail = fail + 1; $display("FAIL n = 12: seq[11] = %0d (cnt %0d)", seq[11], cnt); end

        // n >= 25: bge taken, all LEDs on
        physical_sw = 16'd30;
        pbin = 1'b1; #2500 cnt = 6'd0; pbin = 1'b0;
        #100000;
        if (physical_leds == 16'hFFFF) begin pass = pass + 1; $display("PASS n = 30 too big: LEDs = FFFF"); end
        else begin fail = fail + 1; $display("FAIL n = 30: LEDs = %h", physical_leds); end

        // n = 0: nothing to show, LEDs stay off
        physical_sw = 16'd0;
        pbin = 1'b1; #2500 cnt = 6'd0; pbin = 1'b0;
        #10000000;
        if (cnt == 6'd0 && physical_leds == 16'd0) begin pass = pass + 1; $display("PASS n = 0: LEDs stay off"); end
        else begin fail = fail + 1; $display("FAIL n = 0: cnt %0d LEDs %0d", cnt, physical_leds); end

        $display("blt taken %0d, not taken %0d | bge taken %0d, not taken %0d", blt_taken, blt_not, bge_taken, bge_not);
        $display("lowest sp = %0d", min_sp);
        $display("%0d passed, %0d failed", pass, fail);
        $finish;
    end

endmodule
