module top_module(
    input clk,           // Clock (Pin 52)
    input enterB,        // Button 0 (Pin 77)
    input rst,           // Button 2 (Pin 75)
    input enterA,        // Button 3 (Pin 74)
    input [2:0] letterIn, // Switches (Pin 73, 72, 71)
    
    output [7:0] led,    // LEDs (0-7)
    output a_out,
    output b_out,
    output c_out, 
    output d_out,
    output e_out,
    output f_out, 
    output g_out, 
    output p_out,
    output [3:0] an
);

    // 1. PIN MAPPING
    wire rst_raw    = rst;
    wire enterA_raw = enterA;
    wire enterB_raw = enterB;

    // 2. CLOCK GENERATION 
    wire clk_50Hz;
    clk_divider u_clk_div (
        .clk_in(clk),
        .divided_clk(clk_50Hz)
    );

    // 3. INPUT DEBOUNCING
    wire clean_enterA;
    wire clean_enterB;

    
    debouncer db_A (
        .clk(clk_50Hz),
        .rst(~rst_raw),
        .noisy_in(~enterA_raw),
        .clean_out(clean_enterA)
    );

    debouncer db_B (
        .clk(clk_50Hz),
        .rst(~rst_raw),
        .noisy_in(~enterB_raw),
        .clean_out(clean_enterB)
    );

    // 4. GAME LOGIC INSTANTIATION
    wire [7:0] led_logic;
    wire [6:0] ssd3_logic, ssd2_logic, ssd1_logic, ssd0_logic;

    mastermind u_game (
        .clk(clk_50Hz),
        .rst(rst_raw),          
        .enterA(clean_enterA),
        .enterB(clean_enterB),
        .letterIn(letterIn),
        .LEDX(led_logic),
        .SSD3(ssd3_logic),
        .SSD2(ssd2_logic),
        .SSD1(ssd1_logic),
        .SSD0(ssd0_logic)
    );
    
    assign led = led_logic;

    // SSD Driver
    wire [7:0] seven_wire;
    wire [3:0] segment_wire;
    
    ssd u_display (
        .clk(clk), 
        .disp0(~{1'b1, ssd0_logic}),
        .disp1(~{1'b1, ssd1_logic}),
        .disp2(~{1'b1, ssd2_logic}),
        .disp3(~{1'b1, ssd3_logic}),
        .seven(seven_wire),
        .segment(segment_wire)
    );
    
    assign a_out = seven_wire[0];
    assign b_out = seven_wire[1];
    assign c_out = seven_wire[2];
    assign d_out = seven_wire[3];
    assign e_out = seven_wire[4];
    assign f_out = seven_wire[5];
    assign g_out = seven_wire[6];
    assign p_out = seven_wire[7];
    
    assign an = segment_wire;

endmodule
