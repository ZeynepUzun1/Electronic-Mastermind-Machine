module top_module(
    input clk,           // Clock (Pin 52)
    input [3:0] btn,     // Buttons (0, 1, 2, 3)
    input [3:0] sw,      // Switches (0, 1, 2, 3)
    
    output [7:0] led,    // LEDs (0-7)
    output [7:0] seven,  // Segments (A-G + Dot)
    output [3:0] segment // Anodes (Digit Select)
);

    // ==========================================
    // 1. PIN MAPPING
    // ==========================================
    // Mapping generic constraint names to project signals:
    // enterA   = BTN3
    // enterB   = BTN0
    // reset    = BTN2
    // letterIn = SW2, SW1, SW0
    
    wire rst_raw    = btn[2];
    wire enterA_raw = btn[3];
    wire enterB_raw = btn[0];
    wire [2:0] letterIn = sw[2:0];

    // ==========================================
    // 2. CLOCK GENERATION (50Hz)
    // ==========================================
    wire clk_50Hz;
    clk_divider u_clk_div (
        .clk_in(clk),
        .divided_clk(clk_50Hz)
    );

    // ==========================================
    // 3. INPUT DEBOUNCING
    // ==========================================
    wire clean_enterA;
    wire clean_enterB;

    // Buttons are Active Low (0 when pressed).
    // Debouncers expect Active High inputs/resets for internal logic.
    // We invert them here (~rst_raw, ~enterA_raw).
    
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

    // ==========================================
    // 4. GAME LOGIC INSTANTIATION
    // ==========================================
    wire [7:0] led_logic;
    wire [6:0] ssd3_logic, ssd2_logic, ssd1_logic, ssd0_logic;

    mastermind u_game (
        .clk(clk_50Hz),
        .rst(rst_raw),          // Mastermind uses negedge rst (Active Low)
        .enterA(clean_enterA),
        .enterB(clean_enterB),
        .letterIn(letterIn),
        .LEDX(led_logic),
        .SSD3(ssd3_logic),
        .SSD2(ssd2_logic),
        .SSD1(ssd1_logic),
        .SSD0(ssd0_logic)
    );

    // ==========================================
    // 5. OUTPUT ADAPTERS
    // ==========================================
    
    // LEDs are Active Low (0 is ON). Logic 1 means "Light Up".
    // So we invert the logic signal:
    assign led = ~led_logic;

    // SSD Driver
    // Mastermind outputs 7 segments (g..a). 
    // ssd.v expects 8 bits (p, g..a).
    // We append 1'b1 to the MSB to keep the Decimal Point (p) OFF.
    ssd u_display (
        .clk(clk), // Driver uses the high-speed system clock for multiplexing
        .disp0({1'b1, ssd0_logic}),
        .disp1({1'b1, ssd1_logic}),
        .disp2({1'b1, ssd2_logic}),
        .disp3({1'b1, ssd3_logic}),
        .seven(seven),
        .segment(segment)
    );

endmodule
