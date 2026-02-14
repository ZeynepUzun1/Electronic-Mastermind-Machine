module top_module(
    input clk,
    input enterB,
    input rst,
    input enterA,
    input [2:0] letterIn,
    input sw3, // Switch 3 for single player mode
    output [7:0] led,
    output a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out,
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

    // 4. RNG MODULE
    wire rng_bit;
    rng_module u_rng (
        .clk(clk),
        .rst(rst_raw),
        .rng_out(rng_bit)
    );

    // 5. GAME LOGIC INSTANTIATION
    wire [7:0] led_logic;
    wire [6:0] ssd3_logic, ssd2_logic, ssd1_logic, ssd0_logic;

    mastermind u_game (
        .clk(clk_50Hz),
        .rst(rst_raw),          
        .enterA(clean_enterA),
        .enterB(clean_enterB),
        .letterIn(letterIn),
        .single_player_mode(sw3),
        .rng_bit(rng_bit),
        .LEDX(led_logic),
        .SSD3(ssd3_logic),
        .SSD2(ssd2_logic),
        .SSD1(ssd1_logic),
        .SSD0(ssd0_logic)
    );

    // 6. OUTPUT ADAPTERS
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
    
    // Map seven[7:0] to individual segment outputs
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