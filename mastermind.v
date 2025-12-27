module mastermind(

    input clk,
    input rst,
    
    input enterA,
    input enterB,
    input [2:0] letterIn,			
   
    output reg [7:0] LEDX,
    output reg [6:0] SSD3,
    output reg [6:0] SSD2,
    output reg [6:0] SSD1,
    output reg [6:0] SSD0 
    
    );

    localparam S0_INIT = 4'd0;
    localparam S1_ASSIGN_ROLE = 4'd1;
    localparam S2_SHOW_SCORE = 4'd2;
    localparam S3_SHOW_PLAYER = 4'd3;
    localparam S4_ENTER_CODE = 4'd4;
    localparam S5_STORE_SECRET = 4'd5;
    localparam S6_DISPLAY_LIVES = 4'd6;
    localparam S7_STORE_GUESS = 4'd7; // Wait for button after showing LEDs
    localparam S8_GUESS_COMPLETE = 4'd8; // Round over processing
    localparam S9_COMPARE = 4'd9; // One player reached 2 wins
    localparam S10_INC_BREAKER_SCORE = 4'd10 ;
    localparam S11_INC_MAKER_SCORE = 4'd11 ;
    localparam S12_DISPLAY_CORRECT_CODE = 4'd12 ;
    localparam S13_ROLE_SWAP = 4'd13 ;
    localparam S14_GAME_OVER = 4'd14 ;


    // timer : 2 seconds at 50Hz = 100 cycles
    localparam TIME_2SEC = 8'd100;


    // 7-segment Patterns (gfedcba active high assumption - invert if board is common anode)
    // 0:0111111, 1:0000110, 2:1011011, 3:1001111, 4:1100110, 5:1101101, 6:1111101, 7:0000111, 8:1111111, 9:1101111
    // Letters: A, b, C, E, F, H, L, P, U, -
    localparam SEG_0 = 7'b0111111; 
    localparam SEG_1 = 7'b0000110; // For score
    localparam SEG_2 = 7'b1011011; // For score/lives
    localparam SEG_3 = 7'b1001111; // For score/lives
    localparam SEG_A = 7'b1110111;
    localparam SEG_b = 7'b1111100;
    localparam SEG_C = 7'b0111001;
    localparam SEG_E = 7'b1111001;
    localparam SEG_F = 7'b1110001;
    localparam SEG_H = 7'b1110110;
    localparam SEG_L = 7'b0111000;
    localparam SEG_P = 7'b1110011;
    localparam SEG_U = 7'b0111110;
    localparam SEG_DASH = 7'b1000000;
    localparam SEG_OFF  = 7'b0000000;


    reg [3:0] current_state;
    reg [2:0] secre_code [3:0];     // Stores the 4 hidden letters
    reg [2:0] guess [3:0];  // Stores the 4 guess letters
    reg [1:0] scoreA;               // Max 2
    reg [1:0] scoreB;               // Max 2
    reg [1:0] lives;                // Starts at 3
    reg active_player;               // 0=A, 1=B (Current Maker)

    reg [1:0] CNT;            // 0..3 counter inputting letters
    reg [7:0] COUNT;            // Counter for timer
    reg [7:0] flash_cnt;            // Counter for blinking LEDs
    reg round_win_detected;         // Flag if code was broken

    reg start_timer ;
    wire time_up ;

    assign time_up = (timer_cnt >= TIME_LIMIT);

    
    
   
    
    
endmodule
