`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Navidia
// Engineer: ZaiNaveed

// Testbench for TopLevelProcessor at 1 MHz running the Lab 10 program: wait, countdown start and reset.

module TopLevelProcessor_tb;

    reg clk = 1'b0;
    reg pbin = 1'b1;
    reg btn = 1'b0;
    reg [15:0] physical_sw = 16'd0;
    wire [15:0] physical_leds;

    TopLevelProcessor cpu (
        .clk(clk), .pbin(pbin), .btn(btn),
        .physical_sw(physical_sw), .physical_leds(physical_leds)
    );

    // 100 MHz board clock, the CPU clock inside is 1 MHz
    always #5 clk = ~clk;

    initial begin
        $monitor("%0t PC=%0d instruction=%h LEDs=%0d", $time, cpu.PC, cpu.instruction, physical_leds);

        // hold reset for 2 CPU clocks
        #2500 pbin = 1'b0;

        // switches are 0, so the program keeps waiting
        #30000;

        // switches = 5, countdown starts and LEDs show 5
        physical_sw = 16'd5;
        #50000;

        // press the program reset button, LEDs go back to 0
        btn = 1'b1;
        #30000;
        $finish;
    end

endmodule
