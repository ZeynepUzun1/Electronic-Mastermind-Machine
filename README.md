# Electronic-Mastermind-Machine

# FPGA-Based Mastermind Game (Verilog)

Designed and implemented a hardware-based version of the Mastermind code-breaking game using Verilog. The system is realized as a finite state machine (FSM) and deployed on an FPGA, handling user input, timing, game logic, and visual feedback entirely in hardware.

## Overview
Mastermind is a two-player code-breaking game where one player sets a secret code and the other attempts to guess it within a limited number of attempts. This project implements the full game logic using synchronous digital design principles.

## Features
- Fully hardware-based implementation using Verilog
- Finite State Machine (FSM) controlling game flow
- Separate roles for code maker and code breaker
- Input handling via FPGA buttons and switches
- Visual feedback using LEDs and 7-segment displays
- Timing and wait states implemented via clock division

## System Architecture
- **FSM Controller:** Manages game states including code entry, guessing, evaluation, and role switching
- **Input Logic:** Captures player inputs from switches and buttons
- **Evaluation Logic:** Compares guesses against the secret code and computes correctness feedback
- **Display Logic:** Drives LEDs and 7-segment displays to reflect game status and results
- **Clock Divider:** Generates slower clocks for human-interaction timing

## FPGA Integration
The design was synthesized and deployed on an FPGA board, with pin mappings configured for:
- Push buttons (player confirmation and reset)
- Switches (code and guess inputs)
- LEDs (feedback indicators)
- 7-segment displays (game state and counters)

## Verification
- Verified functionality through simulation using testbenches
- Validated FSM transitions and timing behavior via waveform analysis
- Successfully demonstrated correct behavior on FPGA hardware

## Tech Stack
- Verilog HDL
- FPGA Design & Synthesis
- Finite State Machines (FSM)
- Digital Logic Design

## Motivation
This project was built to gain hands-on experience with hardware description languages, synchronous digital design, and FPGA-based system integration.
