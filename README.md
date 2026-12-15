# Bread Machine Controller in VHDL

A bread-making machine controller written in **VHDL** and implemented on an **Intel/Altera Cyclone IV FPGA** (Terasic **DE2-115** board) with **Quartus Prime**.

The machine runs a complete bread programme: kneading, rising and baking. It counts down each step on the 7-segment displays. You can pause it at any time, delay the start so the bread is ready at a chosen time, and add extra baking time at the end.

> Final project for the *Digital Systems Laboratory* (Laboratório de Sistemas Digitais) course, University of Aveiro, 2022/23.

## Features

- **Two bread programmes**, selected with switches:

  | Programme | Display | Knead | Rise | Bake |
  |---|---|---|---|---|
  | Homemade (*caseiro*) | `c` | 10 s | 4 s | 10 s |
  | Rustic (*rústico*) | `r` | 15 s | 8 s | 10 s |

- **Live countdown** of the current step on two 7-segment digits.
- **Pause/resume** at any point with a single key. The start/stop key acts as a toggle.
- **Delayed start ("finish at")**: the total programme time is shown, and each key press adds 10 s of waiting before the programme starts, up to a 90 s total.
- **Extra baking time**: from 0 to 5 s, chosen after the main bake.
- **Global reset** and a 2-second end-of-programme indication before returning to the initial state.
- **Debounced push buttons** and fully synchronous design: one 50 MHz clock domain, with edge detection done on registered signals.

## Architecture

The top-level entity `Proj9` is purely structural:

```mermaid
flowchart LR
    KEY[KEY 0..2] --> DEB[Debouncer ×3]
    SW[SW 0..1] --> IR[inputRegister]
    DEB -- KEY0: increment --> IR
    DEB -- KEY1: start/stop --> SS[startstopControl]
    DEB -- KEY2: reset --> FSM
    SS -- run/pause --> FSM[controlFSM<br/>11 states]
    SS --> PG[pulseGen<br/>1 Hz tick]
    IR -- step times,<br/>wait & extra time --> FSM
    FSM -- time to load --> CNT[counterDown4]
    PG --> CNT
    CNT -- timer, finished --> FSM
    CNT --> DSP[Display]
    FSM -- display state --> DSP
    FSM --> LED[LEDR0: working]
    DSP --> HEX[HEX0/1, HEX4/5]
```

| Entity | Role |
|---|---|
| `Proj9` | Structural top level; wires every block to the DE2-115 I/O |
| `controlFSM` | Main 11-state machine that sequences the programme |
| `inputRegister` | Latches the selected programme times and the user-adjustable wait/extra time |
| `startstopControl` | Turns the start/stop push button into a toggle; the FSM can force it on or off |
| `pulseGen` | Generates a 1 Hz enable pulse from the 50 MHz clock and halts while paused |
| `counterDown4` | Loadable down-counter for each step; signals `timerFinished` |
| `Display` | Binary to two-digit decimal conversion and 7-segment encoding of time and status characters |
| `Debouncer` | Push-button debouncer that outputs a single clean pulse |

### State machine

```mermaid
stateDiagram-v2
    [*] --> S0
    S0: S0 · idle / reset
    S1: S1 · homemade selected
    S2: S2 · rustic selected
    S3: S3 · set finish time
    S4: S4 · delayed-start wait
    S5: S5 · knead
    S6: S6 · rise
    S7: S7 · bake
    S8: S8 · set extra bake time
    S9: S9 · extra bake
    S10: S10 · done (2 s)
    S0 --> S1: SW0
    S0 --> S2: SW1
    S1 --> S2: SW1
    S2 --> S1: SW0
    S1 --> S3: start
    S2 --> S3: start
    S3 --> S4: start, wait > 0
    S3 --> S5: start, no wait
    S4 --> S5: timer done
    S5 --> S6: timer done
    S6 --> S7: timer done
    S7 --> S8: timer done
    S8 --> S9: start, extra > 0
    S8 --> S10: start, no extra
    S9 --> S10: timer done
    S10 --> S0
```

## Board I/O (DE2-115)

| Signal | Board resource | Function |
|---|---|---|
| `CLOCK_50` | 50 MHz oscillator | System clock |
| `SW[0]` | Slide switch | Select homemade bread |
| `SW[1]` | Slide switch | Select rustic bread |
| `KEY[0]` | Push button | Increment the finish time (+10 s) or the extra bake time (+1 s) |
| `KEY[1]` | Push button | Start / pause / confirm |
| `KEY[2]` | Push button | Global reset |
| `HEX1 HEX0` | 7-segment | Countdown of the current step, `c` / `r` for the selected programme, `=` when idle or paused |
| `HEX5 HEX4` | 7-segment | Value being set by the user: total time until finish, or extra bake time |
| `LEDR[0]` | Red LED | On while a step is running |

The full pin assignment is in [`bread-machine-controller/Proj9.qsf`](bread-machine-controller/Proj9.qsf). The target device is `EP4CE115F29C7`.

## How to use

1. Select the bread type with `SW[0]` or `SW[1]`, then press `KEY[1]`.
2. `HEX5/HEX4` show the total time until the bread is ready. Press `KEY[0]` to delay the start in steps of 10 s, then press `KEY[1]` to start.
3. The machine kneads, rises and bakes while `HEX1/HEX0` count down each step. Press `KEY[1]` at any time to pause or resume.
4. After baking, `HEX4` lights up. Use `KEY[0]` to add up to 5 s of extra baking, then press `KEY[1]`.
5. At the end, `=` is shown for 2 s and the machine returns to the initial state.

## Building

Requirements: **Quartus Prime Lite** (the project was created with 17.1; newer versions open it as well) and a DE2-115 board.

1. Open `bread-machine-controller/Proj9.qpf` in Quartus Prime.
2. Run **Processing → Start Compilation**.
3. Program the board with **Tools → Programmer** using `output_files/Proj9.sof` over USB-Blaster.

You can simulate individual entities in ModelSim-Intel or Questa: compile the `.vhd` files in the `work` library and drive the inputs from a testbench or with `force` commands. For simulation, reduce the generic `F` of `pulseGen` and `kHzClkFreq` of `Debouncer`; otherwise a 1 Hz tick takes 50 million clock cycles.

## Authors

- André Brito
- Tiago Cepa
