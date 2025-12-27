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

    parameter S0_INIT = 4'd0;
    parameter S1_ASSIGN_ROLE = 4'd1;
    parameter S2_SHOW_SCORE = 4'd2;
    parameter S3_SHOW_PLAYER = 4'd3;
    parameter S4_ENTER_CODE = 4'd4;
    parameter S5_STORE_SECRET = 4'd5;
    parameter S6_DISPLAY_LIVES = 4'd6;
    parameter S7_STORE_GUESS = 4'd7; // Wait for button after showing LEDs
    parameter S8_GUESS_COMPLETE = 4'd8; // Round over processing
    parameter S9_COMPARE = 4'd9; // One player reached 2 wins
    parameter S10_INC_BREAKER_SCORE = 4'd10 ;
    parameter S11_INC_MAKER_SCORE = 4'd11 ;
    parameter S12_DISPLAY_CORRECT_CODE = 4'd12 ;
    parameter S13_ROLE_SWAP = 4'd13 ;
    parameter S14_GAME_OVER = 4'd14 ;

    // timer : 2 seconds at 50Hz = 100 cycles
    parameter TIME_2SEC = 8'd100;

    // 7-segment Patterns (gfedcba active high assumption - invert if board is common anode)
    // 0:0111111, 1:0000110, 2:1011011, 3:1001111, 4:1100110, 5:1101101, 6:1111101, 7:0000111, 8:1111111, 9:1101111
    // Letters: A, b, C, E, F, H, L, P, U, -
    parameter SEG_0 = 7'b0111111; 
    parameter SEG_1 = 7'b0000110; // For score
    parameter SEG_2 = 7'b1011011; // For score/lives
    parameter SEG_3 = 7'b1001111; // For score/lives
    parameter SEG_A = 7'b1110111;
    parameter SEG_b = 7'b1111100;
    parameter SEG_C = 7'b0111001;
    parameter SEG_E = 7'b1111001;
    parameter SEG_F = 7'b1110001;
    parameter SEG_H = 7'b1110110;
    parameter SEG_L = 7'b0111000;
    parameter SEG_P = 7'b1110011;
    parameter SEG_U = 7'b0111110;
    parameter SEG_DASH = 7'b1000000;
    parameter SEG_OFF  = 7'b0000000;

    reg [3:0] current_state;
    reg [2:0] secret_code [3:0];     // Stores the 4 hidden letters
    reg [2:0] guess [3:0];           // Stores the 4 guess letters
    reg [1:0] scoreA;                // Max 2
    reg [1:0] scoreB;                // Max 2
    reg [1:0] lives;                 // Starts at 3
    reg active_player;               // 0=A, 1=B (Current Maker)

    reg [1:0] CNT;                   // 0..3 counter inputting letters
    reg [7:0] COUNT;                 // Counter for timer
    reg [7:0] flash_cnt;             // Counter for blinking LEDs
    reg round_win_detected;          // Flag if code was broken

    reg start_timer;
    wire time_up;

    timer T1 (.clk(clk), .rst(rst), .start(start_timer), .time_up(time_up));

    always @ (posedge clk or posedge rst)
    begin
        if (rst)
        begin
            // Reset forces FSM to S0_INIT
            current_state <= S0_INIT;
        end
        else
        begin
            current_state <= next_state;
        end
    end

    always @(*) begin
        
        next_state  = current_state;
        start_timer = 1'b0;

        // Initial SSD values, automatically off
        SSD3 = SEG_OFF;
        SSD2 = SEG_OFF;
        SSD1 = SEG_OFF;
        SSD0 = SEG_OFF;

        case (current_state)
            // S0_INIT : Show A - b
            // scoreA ← 0, scoreB ← 0
            // CNT ← 0, Count ← 0
            // start_timer ← 0
            S0_INIT: begin
                
                // SHOW:  A - b
                SSD3 = SEG_A;
                SSD2 = SEG_DASH;
                SSD1 = SEG_b;
                SSD0 = SEG_OFF;

                // Initialization happens in S0
                scoreA = 2'd0;
                scoreB = 2'd0;

                CNT = 0;
                COUNT = 0;

                start_timer = 1'b0;

                if (enterA || enterB)
                    next_state = S1_ASSIGN_ROLE;
            end

            // S1_ASSIGN_ROLE : decide maker
            S1_ASSIGN_ROLE:
            begin
                if (enterA) active_player = 1'b0;
                else if (enterB)
                begin
                    active_player = 1'b1;
                end
                else
                begin
                    next_state = S0_INIT; // Neither BTN3 or BTN0
                end
                next_state = S2_SHOW_SCORE;
            end
            default:
            begin
                next_state = current_state;
            end
        endcase
    end



endmodule

module timer (
    input clk,
    input rst,
    input start,
    output reg time_up
);

    reg state;
    reg [7:0] CNT;

    parameter IDLE  = 1'b0;
    parameter COUNT = 1'b1;
    parameter LIMIT = 8'd100;

    always @ (posedge clk or posedge rst)
    begin
        if (rst)
        begin
            state <= IDLE;
            CNT   <= 0;
        end
        else
        begin
            case (state)
                IDLE:
                begin
                    CNT <= 0;
                    if (start) state <= COUNT;
                end

                COUNT:
                begin
                    CNT <= CNT + 1;
                    if (time_up) state <= IDLE;
                end

                default:
                begin
                    state <= IDLE;
                    CNT <= 0;
                end
            endcase
        end
    end

    always @ (*)
    begin
        case (state)
            COUNT:
                if (CNT == LIMIT) time_up = 1'b1;
                else time_up = 1'b0;
            default:
                time_up = 1'b0;
        endcase
    end

endmodule
