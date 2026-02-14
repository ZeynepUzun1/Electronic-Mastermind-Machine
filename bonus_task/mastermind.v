module mastermind(
    input clk,
    input rst,
    input enterA,
    input enterB,
    input [2:0] letterIn,
    input single_player_mode,
    input rng_bit,
    output reg [7:0] LEDX,
    output reg [6:0] SSD3,
    output reg [6:0] SSD2,
    output reg [6:0] SSD1,
    output reg [6:0] SSD0
);

    parameter S0_INIT           = 4'd0;
    parameter S1_ASSIGN_ROLE    = 4'd1;
    parameter S2_SHOW_SCORE     = 4'd2;
    parameter S3_SHOW_PLAYER    = 4'd3;
    parameter S4_ENTER_CODE     = 4'd4;
    parameter S5_STORE_SECRET   = 4'd5;
    parameter S6_DISPLAY_LIVES  = 4'd6;
    parameter S7_STORE_GUESS    = 4'd7;
    parameter S8_GUESS_COMPLETE = 4'd8;
    parameter S9_COMPARE        = 4'd9;
    parameter S10_INC_BREAKER   = 4'd10;
    parameter S11_INC_MAKER     = 4'd11;
    parameter S12_SHOW_CODE     = 4'd12;
    parameter S13_ROLE_SWAP     = 4'd13;
    parameter S14_GAME_OVER     = 4'd14;
    parameter S15_SINGLE_PLAYER = 4'd15;

    parameter [6:0] CHAR_0 = 7'b1000000;
    parameter [6:0] CHAR_1 = 7'b1111001;
    parameter [6:0] CHAR_2 = 7'b0100100;
    parameter [6:0] CHAR_3 = 7'b0110000;
    parameter [6:0] CHAR_A = 7'b0001000;
    parameter [6:0] CHAR_b = 7'b0000011;
    parameter [6:0] CHAR_C = 7'b1000110;
    parameter [6:0] CHAR_E = 7'b0000110;
    parameter [6:0] CHAR_F = 7'b0001110;
    parameter [6:0] CHAR_H = 7'b0001001;
    parameter [6:0] CHAR_L = 7'b1000111;
    parameter [6:0] CHAR_P = 7'b0001100;
    parameter [6:0] CHAR_U = 7'b1000001;
    parameter [6:0] CHAR_DASH = 7'b0111111;
    parameter [6:0] SEG_OFF   = 7'b1111111;

    reg [3:0] current_state, next_state;
    reg [2:0] secret_code0, secret_code1, secret_code2, secret_code3;
    reg [2:0] guess0, guess1, guess2, guess3;

    reg [1:0] scoreA, scoreB;
    reg [1:0] lives;
    reg [1:0] CNT;
    reg [7:0] timer_cnt;

    reg active_maker; 
    reg is_single_player;
    reg [7:0] rng_collect;

    reg start_timer;
    wire time_up;

    reg maker_enter;
    reg breaker_enter;

    wire [2:0] letter = letterIn;
    wire valid_letter = (letterIn != 3'b000);

    reg [1:0] match0, match1, match2, match3;
    reg all_correct;

    reg [2:0] mux_data3, mux_data2, mux_data1, mux_data0;
    reg [6:0] dec_out3, dec_out2, dec_out1, dec_out0;

    always @(*) begin
        if (is_single_player) begin
            maker_enter   = 1'b0;
            breaker_enter = enterA;
        end
        else if (active_maker == 1'b0) begin
            maker_enter   = enterA;
            breaker_enter = enterB;
        end
        else begin
            maker_enter   = enterB;
            breaker_enter = enterA;
        end
    end

    always @(*) begin
        match0 = 0; match1 = 0; match2 = 0; match3 = 0;
        all_correct = 1;

        if (guess0 != secret_code0) all_correct = 0;
        if (guess1 != secret_code1) all_correct = 0;
        if (guess2 != secret_code2) all_correct = 0;
        if (guess3 != secret_code3) all_correct = 0;

        if (guess0 == secret_code0) match0 = 2'b11;
        else if (guess0 == secret_code1 || guess0 == secret_code2 || guess0 == secret_code3) match0 = 2'b01;

        if (guess1 == secret_code1) match1 = 2'b11;
        else if (guess1 == secret_code0 || guess1 == secret_code2 || guess1 == secret_code3) match1 = 2'b01;

        if (guess2 == secret_code2) match2 = 2'b11;
        else if (guess2 == secret_code0 || guess2 == secret_code1 || guess2 == secret_code3) match2 = 2'b01;

        if (guess3 == secret_code3) match3 = 2'b11;
        else if (guess3 == secret_code0 || guess3 == secret_code1 || guess3 == secret_code2) match3 = 2'b01;
    end

    always @(posedge clk or negedge rst) begin
        if (~rst) begin
            current_state <= S0_INIT;
            scoreA <= 0; scoreB <= 0;
            lives <= 3;
            CNT <= 0;
            active_maker <= 0;
            is_single_player <= 0;
            secret_code0 <= 0; secret_code1 <= 0; secret_code2 <= 0; secret_code3 <= 0;
            guess0 <= 0; guess1 <= 0; guess2 <= 0; guess3 <= 0;
            rng_collect <= 0;
        end
        else begin
            current_state <= next_state;
            rng_collect <= {rng_collect[6:0], rng_bit};

            case(current_state)
                S0_INIT: begin
                    scoreA <= 0; scoreB <= 0;
                    lives <= 3; CNT <= 0;
                    is_single_player <= 0;
                    if (single_player_mode && enterA) begin
                        is_single_player <= 1;
                        active_maker <= 0;
                    end
                    else if (enterA) active_maker <= 0;
                    else if (enterB) active_maker <= 1;
                end
                
                S1_ASSIGN_ROLE: begin
                    if (enterA) active_maker <= 0;
                    else if (enterB) active_maker <= 1;
                end
                
                S15_SINGLE_PLAYER: begin
                    if (rng_collect[7:6] == 2'b00) secret_code3 <= 3'b001;
                    else
                        secret_code3 <= {1'b0, rng_collect[7:6]} + 3'b001;
                    if (rng_collect[5:4] == 2'b00) secret_code2 <= 3'b001;
                    else 
                        secret_code2 <= {1'b0, rng_collect[5:4]} + 3'b001;
                    if (rng_collect[3:2] == 2'b00) secret_code1 <= 3'b001;
                    else 
                        secret_code1 <= {1'b0, rng_collect[3:2]} + 3'b001;
                    if (rng_collect[1:0] == 2'b00) secret_code0 <= 3'b001;
                    else 
                        secret_code0 <= {1'b0, rng_collect[1:0]} + 3'b001;

                    lives <= 3;
                    CNT <= 0;
                end
                
                S3_SHOW_PLAYER: begin
                    lives <= 3; CNT <= 0;
                end
                
                S5_STORE_SECRET: begin
                    if (maker_enter && valid_letter) begin
                        case(CNT)
                            0: secret_code3 <= letter; 
                            1: secret_code2 <= letter;
                            2: secret_code1 <= letter;
                            3: secret_code0 <= letter;
                        endcase
                        if (CNT != 3) CNT <= CNT + 1;
                    end
                end
                
                S6_DISPLAY_LIVES: begin
                    CNT <= 0;
                end
                
                S7_STORE_GUESS: begin
                    if (breaker_enter && valid_letter) begin
                        case(CNT)
                            0: guess3 <= letter;
                            1: guess2 <= letter;
                            2: guess1 <= letter;
                            3: guess0 <= letter;
                        endcase
                        if (CNT != 3) CNT <= CNT + 1;
                    end
                end
                
                S9_COMPARE: begin
                    if (breaker_enter && (all_correct == 0)) begin
                        if (lives > 0) lives <= lives - 1;
                    end
                end
                
                S10_INC_BREAKER: begin
                    if (active_maker == 0) scoreB <= scoreB + 1;
                    else scoreA <= scoreA + 1;
                end
                
                S11_INC_MAKER: begin
                    if (active_maker == 0) scoreA <= scoreA + 1;
                    else scoreB <= scoreB + 1;
                end
                
                S13_ROLE_SWAP: begin
                    active_maker <= ~active_maker;
                    lives <= 3; CNT <= 0;
                end
            endcase
        end
    end
    always @(*) begin
        next_state = current_state;
        start_timer = 0;
        LEDX = 8'h00;
        SSD3 = SEG_OFF; SSD2 = SEG_OFF; SSD1 = SEG_OFF; SSD0 = SEG_OFF;
        mux_data3 = 0; mux_data2 = 0; mux_data1 = 0; mux_data0 = 0;

        case(current_state)
            S0_INIT: begin
                SSD3 = CHAR_A; SSD2 = CHAR_DASH; SSD1 = CHAR_b; SSD0 = SEG_OFF;
                if (single_player_mode && enterA) next_state = S15_SINGLE_PLAYER;
                else if (enterA || enterB) next_state = S2_SHOW_SCORE;
            end

            S1_ASSIGN_ROLE: begin
                if (enterA || enterB) next_state = S2_SHOW_SCORE;
            end
            
            S15_SINGLE_PLAYER: begin
                SSD3 = CHAR_P; SSD2 = CHAR_DASH; SSD1 = CHAR_A; SSD0 = SEG_OFF;
                start_timer = 1;
                if (time_up) next_state = S6_DISPLAY_LIVES;
            end

            S2_SHOW_SCORE: begin
                case(scoreA)
                    0: SSD3 = CHAR_0; 1: SSD3 = CHAR_1; 2: SSD3 = CHAR_2; 3: SSD3 = CHAR_3; default: SSD3 = SEG_OFF;
                endcase
                SSD2 = CHAR_DASH;
                case(scoreB)
                    0: SSD1 = CHAR_0; 1: SSD1 = CHAR_1; 2: SSD1 = CHAR_2; 3: SSD1 = CHAR_3; default: SSD1 = SEG_OFF;
                endcase
                SSD0 = SEG_OFF;
                start_timer = 1;
                if (time_up) next_state = S3_SHOW_PLAYER;
            end

            S3_SHOW_PLAYER: begin
                SSD3 = CHAR_P; SSD2 = CHAR_DASH; 
                if (active_maker == 0) SSD1 = CHAR_A; else SSD1 = CHAR_b;
                SSD0 = SEG_OFF;
                start_timer = 1;
                if (time_up) next_state = S5_STORE_SECRET;
            end

            S4_ENTER_CODE: begin
                 SSD3 = CHAR_DASH; SSD2 = CHAR_DASH; SSD1 = CHAR_DASH; SSD0 = CHAR_DASH;
                 if (maker_enter && valid_letter) next_state = S5_STORE_SECRET;
            end

            S5_STORE_SECRET: begin
                mux_data3=letter; mux_data2=letter; mux_data1=letter; mux_data0=letter;
                case(CNT)
                    0: begin SSD3 = dec_out3; SSD2=CHAR_DASH; SSD1=CHAR_DASH; SSD0=CHAR_DASH; end
                    1: begin SSD3 = CHAR_DASH; SSD2=dec_out2; SSD1=CHAR_DASH; SSD0=CHAR_DASH; end
                    2: begin SSD3 = CHAR_DASH; SSD2=CHAR_DASH; SSD1=dec_out1; SSD0=CHAR_DASH; end
                    3: begin SSD3 = CHAR_DASH; SSD2=CHAR_DASH; SSD1=CHAR_DASH; SSD0=dec_out0; end
                endcase
                if (maker_enter && valid_letter) begin
                    if (CNT == 3) next_state = S6_DISPLAY_LIVES;
                end
            end

            S6_DISPLAY_LIVES: begin
                SSD3 = CHAR_L; SSD2 = CHAR_DASH; 
                case(lives)
                    0: SSD1 = CHAR_0;
                    1: SSD1 = CHAR_1;
                    2: SSD1 = CHAR_2;
                    3: SSD1 = CHAR_3;
                    default: SSD1 = SEG_OFF;
                endcase
                SSD0 = SEG_OFF;
                start_timer = 1;
                if (time_up) next_state = S7_STORE_GUESS;
            end

            S7_STORE_GUESS: begin
                mux_data3 = guess3; mux_data2 = guess2; mux_data1 = guess1; mux_data0 = guess0;
                
                if (CNT == 0) mux_data3 = letter;
                if (CNT == 1) mux_data2 = letter;
                if (CNT == 2) mux_data1 = letter;
                if (CNT == 3) mux_data0 = letter;

                case (CNT)
                    0: begin
                        SSD3 = dec_out3; SSD2 = CHAR_DASH; SSD1 = CHAR_DASH; SSD0 = CHAR_DASH;
                    end
                    1: begin
                        SSD3 = dec_out3; SSD2 = dec_out2;  SSD1 = CHAR_DASH; SSD0 = CHAR_DASH;
                    end
                    2: begin 
                        SSD3 = dec_out3; SSD2 = dec_out2;  SSD1 = dec_out1;  SSD0 = CHAR_DASH;
                    end
                    3: begin
                        SSD3 = dec_out3; SSD2 = dec_out2;  SSD1 = dec_out1;  SSD0 = dec_out0;
                    end
                endcase
                
                if (breaker_enter && valid_letter) begin
                    if (CNT == 3) next_state = S8_GUESS_COMPLETE;
                end
            end

            S8_GUESS_COMPLETE: begin
                next_state = S9_COMPARE;
            end

            S9_COMPARE: begin
                LEDX = {match3, match2, match1, match0};
                mux_data3 = guess3;
                mux_data2 = guess2;
                mux_data1 = guess1;
                mux_data0 = guess0;
                SSD3 = dec_out3;
                SSD2 = dec_out2;
                SSD1 = dec_out1;
                SSD0 = dec_out0;
                
                if (breaker_enter) begin
                    if (all_correct) begin
                        if (is_single_player) next_state = S14_GAME_OVER;
                        else next_state = S10_INC_BREAKER;
                    end
                    else if (lives == 1) begin
                        if (is_single_player) next_state = S12_SHOW_CODE;
                        else next_state = S11_INC_MAKER;
                    end
                    else next_state = S6_DISPLAY_LIVES;
                end
            end

            S10_INC_BREAKER: begin
                if (active_maker == 0) begin 
                    if (scoreB == 1) next_state = S14_GAME_OVER;
                    else next_state = S13_ROLE_SWAP;
                end
                else begin 
                    if (scoreA == 1) next_state = S14_GAME_OVER;
                    else next_state = S13_ROLE_SWAP;
                end
            end

            S11_INC_MAKER:   next_state = S12_SHOW_CODE;

            S12_SHOW_CODE: begin
                mux_data3 = secret_code3; mux_data2 = secret_code2; 
                mux_data1 = secret_code1; mux_data0 = secret_code0;
                SSD3 = dec_out3; SSD2 = dec_out2; SSD1 = dec_out1; SSD0 = dec_out0;
                start_timer = 1;
                if (time_up) begin 
                    if (is_single_player) next_state = S14_GAME_OVER;
                    else begin
                        if ((active_maker == 0 && scoreA == 2) || (active_maker == 1 && scoreB == 2))
                            next_state = S14_GAME_OVER;
                        else
                            next_state = S13_ROLE_SWAP;
                    end
                end
            end

            S13_ROLE_SWAP: next_state = S2_SHOW_SCORE;
            
            S14_GAME_OVER: begin
                LEDX = 8'hFF; 
                if (is_single_player) begin
                    SSD3 = CHAR_P; SSD2 = CHAR_DASH; SSD1 = CHAR_A; SSD0 = SEG_OFF;
                end
                else begin
                    case(scoreA)
                        0: SSD3 = CHAR_0;
                        1: SSD3 = CHAR_1;
                        2: SSD3 = CHAR_2;
                        3: SSD3 = CHAR_3;
                        default: SSD3 = SEG_OFF;
                    endcase
                    SSD2 = CHAR_DASH;
                    case(scoreB)
                        0: SSD1 = CHAR_0;
                        1: SSD1 = CHAR_1;
                        2: SSD1 = CHAR_2;
                        3: SSD1 = CHAR_3;
                        default: SSD1 = SEG_OFF;
                    endcase
                    SSD0 = SEG_OFF;
                end
                if (enterA || enterB) next_state = S0_INIT;
            end
        endcase
    end

    always @(*) begin
        case(mux_data3)
            3'b000:
                dec_out3 = CHAR_DASH; 
            3'b001:
                dec_out3 = CHAR_A;
            3'b010:
                dec_out3 = CHAR_C;
            3'b011:
                dec_out3 = CHAR_E;
            3'b100:
                dec_out3 = CHAR_F; 
            3'b101:
                dec_out3 = CHAR_H; 
            3'b110:
                dec_out3 = CHAR_L;
            3'b111:
                dec_out3 = CHAR_U;
            default: dec_out3 = SEG_OFF;
        endcase
    end

    always @(*) begin
        case(mux_data2)
            3'b000:
                dec_out2 = CHAR_DASH; 
            3'b001:
                dec_out2 = CHAR_A;
            3'b010:
                dec_out2 = CHAR_C;
            3'b011:
                dec_out2 = CHAR_E;
            3'b100:
                dec_out2 = CHAR_F; 
            3'b101:
                dec_out2 = CHAR_H; 
            3'b110:
                dec_out2 = CHAR_L;
            3'b111:
                dec_out2 = CHAR_U;
            default: dec_out2 = SEG_OFF;
        endcase
    end

    always @(*) begin
        case(mux_data1)
            3'b000:
                dec_out1 = CHAR_DASH; 
            3'b001:
                dec_out1 = CHAR_A;
            3'b010:
                dec_out1 = CHAR_C;
            3'b011:
                dec_out1 = CHAR_E;
            3'b100:
                dec_out1 = CHAR_F; 
            3'b101:
                dec_out1 = CHAR_H; 
            3'b110:
                dec_out1 = CHAR_L;
            3'b111:
                dec_out1 = CHAR_U;
            default: dec_out1 = SEG_OFF;
        endcase
    end

    always @(*) begin
        case(mux_data0)
            3'b000:
                dec_out0 = CHAR_DASH; 
            3'b001:
                dec_out0 = CHAR_A;
            3'b010:
                dec_out0 = CHAR_C;
            3'b011:
                dec_out0 = CHAR_E;
            3'b100:
                dec_out0 = CHAR_F; 
            3'b101:
                dec_out0 = CHAR_H; 
            3'b110:
                dec_out0 = CHAR_L;
            3'b111:
                dec_out0 = CHAR_U;
            default: dec_out0 = SEG_OFF;
        endcase
    end
    always @(posedge clk or negedge rst) begin
        if (~rst) begin
            timer_cnt <= 0;
        end
        else begin
            if (current_state != next_state) begin
                timer_cnt <= 0;
            end
            else if (start_timer) begin
                if (timer_cnt < 120) 
                    timer_cnt <= timer_cnt + 1;
            end
            else begin
                timer_cnt <= 0;
            end
        end
    end

    assign time_up = (timer_cnt >= 100);
endmodule