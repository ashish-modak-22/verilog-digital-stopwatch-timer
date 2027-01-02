README
 · MD
<h1 align="center">⏱️ Programmable Digital Stopwatch &amp; Countdown Timer</h1>
 
<p align="center"><strong>A modular digital system designed in Verilog HDL and verified by simulation</strong></p>
 
<p align="center">
  <img src="https://img.shields.io/badge/HDL-Verilog--2001-blue?style=for-the-badge" alt="Verilog-2001" />
  <img src="https://img.shields.io/badge/Simulation-Icarus%20Verilog-orange?style=for-the-badge" alt="Icarus Verilog" />
  <img src="https://img.shields.io/badge/Waveform-GTKWave-green?style=for-the-badge" alt="GTKWave" />
  <img src="https://img.shields.io/badge/RTL%20Modules-8-purple?style=for-the-badge" alt="8 RTL modules" />
</p>

---

## 📑 Table of Contents
 
<details>
<summary><b>Click to expand</b></summary>
 
- [Overview](#-overview)
- [Features](#-features)
- [Concepts You Will Learn](#-concepts-you-will-learn)
- [System Architecture](#️-system-architecture)
- [RTL Modules](#-rtl-modules)
- [How to Operate the System](#-how-to-operate-the-system)
- [Repository Structure](#-repository-structure)
- [Getting Started](#-getting-started)
- [Verification](#-verification)
- [Real-World Applications](#-real-world-applications)
- [Known Limitations](#-known-limitations)
- [Future Scope](#-future-scope)
- [Contributing](#-contributing)
- [Author](#-author)
 
</details>
 
---
 
## 📌 Overview
 
This project is a **stopwatch and programmable countdown timer** built from small, independent Verilog modules. A finite state machine (FSM) decides what the system is doing, counters keep the time, and a multiplexed four-digit seven-segment interface shows it in **MM:SS** format.
 
It is **simulation-first**: you need no FPGA board, only free tools.

### Screenshots
 
![Project screenshot 1](screenshots/Screenshot 2027-01-02 215407.png)
  
---
 
---

## ✨ Features
 
| | Feature | Description |
|:-:|---|---|
| ⏱️ | **Stopwatch** | Start, pause, resume and stop; counts 00:00 to 99:59, then wraps |
| ⏳ | **Countdown timer** | Loadable preset in minutes and seconds |
| 📍 | **Lap capture** | Stores the most recent lap while the stopwatch runs |
| 🔔 | **Alarm** | Raised when the countdown reaches zero |
| 🔢 | **Display** | Four-digit multiplexed, active-low seven-segment output |
| 🎛️ | **Control unit** | Six-state FSM |
 
---
 
## 🎓 Concepts You Will Learn
 
| Concept | Where to see it |
|---|---|
| Parameterised design | `clock_tick_generator` |
| Clock enable instead of a derived clock | `tick_1s` |
| Synchronous reset and priority logic | `stopwatch`, `countdown_timer` |
| Finite state machines | `control_unit` |
| Registers with load enable | `lap_capture` |
| Time-division multiplexing | `display_controller` |
| Combinational decoding | `seven_segment_decoder` |
| Structural (hierarchical) design | `stopwatch_timer_system` |
 
---
 
## 🏗️ System Architecture
 
### Block diagram
 
```mermaid
flowchart LR
    IN(["User inputs"]) --> CU["control_unit<br/>FSM"]
    CLK(["clk"]) --> TG["clock_tick_generator"]
 
    TG -->|tick_1s| SW["stopwatch"]
    TG -->|tick_1s| CD["countdown_timer"]
    CU -->|stopwatch_enable| SW
    CU -->|countdown_enable| CD
    CU -->|lap_enable| LAP["lap_capture"]
    CD -->|countdown_done| CU
 
    SW --> LAP
    SW --> MUX{{"Display select"}}
    CD --> MUX
    LAP --> MUX
    MUX --> DC["display_controller"]
    DC -->|digit_value| DEC["seven_segment_decoder"]
 
    DEC --> SEG(["segment"])
    DC --> EN(["digit_enable"])
    CD --> AL(["alarm"])
    CU --> DONE(["system_complete"])
 
    classDef io fill:#0ea5e9,stroke:#0369a1,color:#fff
    classDef ctrl fill:#8b5cf6,stroke:#5b21b6,color:#fff
    classDef core fill:#10b981,stroke:#047857,color:#fff
    classDef disp fill:#f59e0b,stroke:#b45309,color:#111
    class IN,CLK,SEG,EN,AL,DONE io
    class CU,TG ctrl
    class SW,CD,LAP core
    class MUX,DC,DEC disp
```
 
The user inputs `clear`, `countdown_load`, `preset_*`, `lap_request` and `show_lap` go directly to the datapath, not through the FSM. The clock and `reset` reach every sequential block.

### Module hierarchy
 
```mermaid
flowchart TD
    TOP["stopwatch_timer_system"]
    TOP --> A["clock_unit<br/>clock_tick_generator"]
    TOP --> B["control_unit_inst<br/>control_unit"]
    TOP --> C["stopwatch_inst<br/>stopwatch"]
    TOP --> D["countdown_inst<br/>countdown_timer"]
    TOP --> E["lap_inst<br/>lap_capture"]
    TOP --> F["display_inst<br/>display_controller"]
    TOP --> G["decoder_inst<br/>seven_segment_decoder"]
```
 
---
 
## 🧩 RTL Modules
 
| # | Module | File | Logic type |
|:-:|---|---|---|
| 1 | [`stopwatch_timer_system`](#1-stopwatch_timer_system-top-level) | `rtl/stopwatch_timer_system.v` | Structural |
| 2 | [`clock_tick_generator`](#2-clock_tick_generator) | `rtl/clock/clock_tick_generator.v` | Sequential |
| 3 | [`control_unit`](#3-control_unit) | `rtl/control/control_unit.v` | FSM |
| 4 | [`stopwatch`](#4-stopwatch) | `rtl/stopwatch/stopwatch.v` | Sequential |
| 5 | [`countdown_timer`](#5-countdown_timer) | `rtl/countdown/countdown_timer.v` | Sequential |
| 6 | [`lap_capture`](#6-lap_capture) | `rtl/lap/lap_capture.v` | Sequential |
| 7 | [`display_controller`](#7-display_controller) | `rtl/display/display_controller.v` | Sequential + combinational |
| 8 | [`seven_segment_decoder`](#8-seven_segment_decoder) | `rtl/display/seven_segment_decoder.v` | Combinational |
 
---
 
### 1. `stopwatch_timer_system` (top level)
 
**Purpose:** connects all other modules and chooses which time is displayed.
 
**Parameter:** `CLK_FREQ_HZ` (default `50000000`), the input clock frequency.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk` | in | 1 | System clock |
| `reset` | in | 1 | Synchronous reset of the whole system |
| `clear` | in | 1 | Zeroes stopwatch, countdown and lap values |
| `start` | in | 1 | Starts the selected mode from idle |
| `mode_select` | in | 1 | 0 = stopwatch, 1 = countdown |
| `pause`, `resume`, `stop` | in | 1 | Run control |
| `acknowledge` | in | 1 | Leaves the complete state |
| `countdown_load` | in | 1 | Loads the preset |
| `preset_minutes` | in | 7 | Countdown minutes |
| `preset_seconds` | in | 6 | Countdown seconds (use 0 to 59) |
| `lap_request` | in | 1 | Captures a lap |
| `show_lap` | in | 1 | Displays the stored lap |
| `segment` | out | 7 | Segments `{a,b,c,d,e,f,g}`, active low |
| `digit_select` | out | 2 | Index of the scanned digit |
| `digit_value` | out | 4 | Value of the scanned digit |
| `digit_enable` | out | 4 | Digit enables, active low |
| `alarm` | out | 1 | Countdown finished |
| `system_complete` | out | 1 | FSM is in `COMPLETE` |
 
**Display priority**
 
```mermaid
flowchart TD
    A{"show_lap?"} -->|Yes| L["Lap time"]
    A -->|No| B{"mode_select?"}
    B -->|1| C["Countdown time"]
    B -->|0| S["Stopwatch time"]
```
 
---

 
### 2. `clock_tick_generator`
 
**Purpose:** produces `tick_1s`, a pulse one clock cycle wide, once every `CLK_FREQ_HZ` cycles.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk` | in | 1 | System clock |
| `reset` | in | 1 | Clears the counter and tick |
| `tick_1s` | out | 1 | One-cycle enable pulse |
 
**How it works:** a 32-bit counter counts from 0 to `CLK_FREQ_HZ - 1`, then wraps and raises the tick.
 
```verilog
if (counter == CLK_FREQ_HZ - 1) begin
    counter <= 0;
    tick_1s <= 1;
end
```
 
> [!TIP]
> The tick is used as a **clock enable**, so every register stays on one clock. Override the parameter with a small number to make simulations fast.
 
---
 
### 3. `control_unit`
 
**Purpose:** the brain of the system. It turns button inputs into enable signals.
 
| Port | Dir | Description |
|---|:-:|---|
| `clk`, `reset` | in | Clock and synchronous reset |
| `start`, `mode_select` | in | Start request and mode |
| `pause`, `resume`, `stop` | in | Run control |
| `countdown_done` | in | From the countdown timer |
| `acknowledge` | in | Confirms completion |
| `stopwatch_enable` | out | Lets the stopwatch count |
| `countdown_enable` | out | Lets the countdown count |
| `lap_enable` | out | Permits lap capture |
| `system_complete` | out | Countdown has completed |
 
**State diagram**
 
```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> STOPWATCH_RUN: start, mode 0
    IDLE --> COUNTDOWN_RUN: start, mode 1
    STOPWATCH_RUN --> STOPWATCH_PAUSE: pause
    STOPWATCH_PAUSE --> STOPWATCH_RUN: resume
    STOPWATCH_RUN --> IDLE: stop
    STOPWATCH_PAUSE --> IDLE: stop
    COUNTDOWN_RUN --> COUNTDOWN_PAUSE: pause
    COUNTDOWN_PAUSE --> COUNTDOWN_RUN: resume
    COUNTDOWN_RUN --> COMPLETE: countdown_done
    COUNTDOWN_RUN --> IDLE: stop
    COUNTDOWN_PAUSE --> IDLE: stop
    COMPLETE --> IDLE: acknowledge
```
 
| State | Code | Active output |
|---|:-:|---|
| `IDLE` | `000` | none |
| `STOPWATCH_RUN` | `001` | `stopwatch_enable`, `lap_enable` |
| `STOPWATCH_PAUSE` | `010` | none |
| `COUNTDOWN_RUN` | `011` | `countdown_enable` |
| `COUNTDOWN_PAUSE` | `100` | none |
| `COMPLETE` | `101` | `system_complete` |
 
**Design style:** three blocks (state register, next-state logic, output logic). Default assignments prevent unintended latches. It is a Moore machine, because outputs depend only on the state.
 
**Input priority:** `stop` wins over everything else. While counting down, `countdown_done` wins over `pause`.
 
---

### 4. `stopwatch`
 
**Purpose:** counts elapsed time.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk`, `reset`, `clear` | in | 1 | Clock, reset, clear |
| `enable` | in | 1 | From the FSM |
| `tick_1s` | in | 1 | Time base |
| `minutes` | out | 7 | 0 to 99 |
| `seconds` | out | 6 | 0 to 59 |
 
**Priority:** `reset` → `clear` → count (`enable && tick_1s`).
 
```mermaid
flowchart TD
    T["enable and tick_1s"] --> S{"seconds = 59?"}
    S -->|No| A["seconds + 1"]
    S -->|Yes| B["seconds = 0"] --> M{"minutes = 99?"}
    M -->|No| C["minutes + 1"]
    M -->|Yes| D["minutes = 0"]
```
 
> [!NOTE]
> `stop` returns the FSM to idle but keeps the displayed time. Starting again continues from it. Use `clear` to begin from 00:00.
 
---
 
### 5. `countdown_timer`
 
**Purpose:** counts down from a preset and raises the alarm at zero.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk`, `reset`, `clear` | in | 1 | Clock, reset, clear |
| `load` | in | 1 | Loads the preset |
| `enable`, `tick_1s` | in | 1 | Count control |
| `preset_minutes` | in | 7 | Preset minutes |
| `preset_seconds` | in | 6 | Preset seconds |
| `minutes`, `seconds` | out | 7, 6 | Time remaining |
| `alarm` | out | 1 | Alarm flag |
| `done` | out | 1 | Completion flag sent to the FSM |
 
**Priority:** `reset` → `clear` → `load` → count (`enable && tick_1s && !done`).
 
```mermaid
flowchart TD
    T["Count tick"] --> A{"00:01?"}
    A -->|Yes| B["00:00<br/>done = 1, alarm = 1"]
    A -->|No| C{"seconds = 0?"}
    C -->|Yes| D["seconds = 59<br/>minutes - 1"]
    C -->|No| E["seconds - 1"]
```
 
Loading `00:00` sets `done` and `alarm` immediately. Both flags stay set until `reset`, `clear` or a new non-zero `load`; `acknowledge` does not clear them.
 
> [!WARNING]
> Load a preset **before** starting a countdown. Starting from 00:00 after `reset` or `clear` makes the counter wrap to 127:59.
 
---

### 6. `lap_capture`
 
**Purpose:** a register that takes a snapshot of the stopwatch.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk`, `reset`, `clear` | in | 1 | Clock, reset, clear |
| `lap_capture` | in | 1 | Capture strobe |
| `stopwatch_minutes`, `stopwatch_seconds` | in | 7, 6 | Live time |
| `lap_minutes`, `lap_seconds` | out | 7, 6 | Stored time |
 
In the top level the strobe is `lap_request && lap_enable`, so laps are captured only while the stopwatch runs. Each capture overwrites the previous one, and the stopwatch keeps counting.
 
---
 
### 7. `display_controller`
 
**Purpose:** drives four digits through shared segment lines by selecting one digit at a time.
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `clk`, `reset` | in | 1 | Clock and reset |
| `minutes`, `seconds` | in | 7, 6 | Time to show |
| `digit_select` | out | 2 | Scan counter |
| `digit_value` | out | 4 | Selected decimal digit |
| `digit_enable` | out | 4 | Active-low enable |
 
| `digit_select` | Digit | `digit_value` | `digit_enable` |
|:-:|---|---|:-:|
| `00` | Minutes tens | `(minutes/10) % 10` | `1110` |
| `01` | Minutes units | `minutes % 10` | `1101` |
| `10` | Seconds tens | `(seconds/10) % 10` | `1011` |
| `11` | Seconds units | `seconds % 10` | `0111` |
 
The scan counter advances on **every clock cycle**.
 
---
 
### 8. `seven_segment_decoder`
 
**Purpose:** converts a digit into a segment pattern. It is purely combinational and **active low** (0 turns a segment on).
 
| Port | Dir | Width | Description |
|---|:-:|:-:|---|
| `digit_value` | in | 4 | Digit 0 to 9 |
| `segment` | out | 7 | `{a,b,c,d,e,f,g}` |
 
```text
     ─a─
   f│   │b
     ─g─
   e│   │c
     ─d─
```
 
| Digit | `segment` | Digit | `segment` |
|:-:|:-:|:-:|:-:|
| 0 | `0000001` | 5 | `0100100` |
| 1 | `1001111` | 6 | `0100000` |
| 2 | `0010010` | 7 | `0001111` |
| 3 | `0000110` | 8 | `0000000` |
| 4 | `1001100` | 9 | `0000100` |
 
Values 10 to 15 blank the display (`1111111`).
 
---

## 🎮 How to Operate the System
 
Inputs are sampled on the rising clock edge. `mode_select` and `show_lap` are levels; pulse the other controls.
 
| Task | Steps |
|---|---|
| Run the stopwatch | `mode_select = 0`, pulse `start` |
| Save and view a lap | Pulse `lap_request` while running, then set `show_lap = 1` |
| Run a countdown | Set presets, pulse `countdown_load`, set `mode_select = 1`, pulse `start` |
| Finish a countdown | Pulse `acknowledge`, then `clear` to silence the alarm |
 
### Countdown sequence
 
```mermaid
sequenceDiagram
    actor User
    participant FSM as control_unit
    participant CD as countdown_timer
    User->>CD: preset + countdown_load
    User->>FSM: start (mode_select = 1)
    FSM->>CD: countdown_enable
    loop Every tick_1s
        CD->>CD: Decrement time
    end
    CD-->>FSM: countdown_done
    CD-->>User: alarm
    FSM-->>User: system_complete
    User->>FSM: acknowledge
    User->>CD: clear
```
 
---
 
## 📁 Repository Structure
 
```text
Verilog-stopwatch-countdown-timer/
├── docs/                  # Roadmap and documentation folders
├── rtl/                   # Design source
│   ├── clock/
│   ├── control/
│   ├── countdown/
│   ├── display/
│   ├── lap/
│   ├── stopwatch/
│   └── stopwatch_timer_system.v
├── testbench/             # One per module, plus the system test
├── simulation/            # Compiled simulation files
├── waveforms/             # VCD waveform dumps
└── README.md
```
 
---
 
## 🚀 Getting Started
 
### Prerequisites
 
- [Git](https://git-scm.com/)
- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/)
- [Visual Studio Code](https://code.visualstudio.com/) (optional)

### Clone
 
```bash
git clone https://github.com/ashish-modak-22/Verilog-stopwatch-countdown-timer.git
cd Verilog-stopwatch-countdown-timer
```
 
Check the tools:
 
```bash
iverilog -V
vvp -V
```
 
### Run the full system test
 
Run all commands from the project root, because the testbenches write to `waveforms/`.
 
```bash
iverilog -g2001 -o simulation/system_test rtl/stopwatch_timer_system.v rtl/clock/clock_tick_generator.v rtl/control/control_unit.v rtl/stopwatch/stopwatch.v rtl/countdown/countdown_timer.v rtl/lap/lap_capture.v rtl/display/display_controller.v rtl/display/seven_segment_decoder.v testbench/tb_stopwatch_timer_system.v
vvp simulation/system_test
gtkwave waveforms/stopwatch_timer_system.vcd
```
 
<details>
<summary><b>Run each module test separately</b></summary>
 
```bash
# Clock tick generator
iverilog -g2001 -o simulation/clock_tick_test rtl/clock/clock_tick_generator.v testbench/clock/tb_clock_tick_generator.v
vvp simulation/clock_tick_test
 
# Control unit
iverilog -g2001 -o simulation/control_test rtl/control/control_unit.v testbench/control/tb_control_unit.v
vvp simulation/control_test
 
# Stopwatch
iverilog -g2001 -o simulation/stopwatch_test rtl/stopwatch/stopwatch.v testbench/stopwatch/tb_stopwatch.v
vvp simulation/stopwatch_test
 
# Countdown timer
iverilog -g2001 -o simulation/countdown_test rtl/countdown/countdown_timer.v testbench/countdown/tb_countdown_timer.v
vvp simulation/countdown_test
 
# Lap capture
iverilog -g2001 -o simulation/lap_test rtl/lap/lap_capture.v testbench/lap/tb_lap_capture.v
vvp simulation/lap_test
 
# Display controller
iverilog -g2001 -o simulation/display_test rtl/display/display_controller.v testbench/display/tb_display_controller.v
vvp simulation/display_test
 
# Seven-segment decoder
iverilog -g2001 -o simulation/seven_segment_test rtl/display/seven_segment_decoder.v testbench/display/tb_seven_segment_decoder.v
vvp simulation/seven_segment_test
```
 
</details>
 
---

## ✅ Verification
 
Each module has its own testbench, and the top level has an integration test.
 
```mermaid
flowchart LR
    A["RTL design"] --> B["Testbench"] --> C["iverilog"] --> D["vvp"] --> E["GTKWave"]
    E --> F{"Correct?"}
    F -->|No| A
    F -->|Yes| G["System integration"]
```
 
| Testbench | Verifies |
|---|---|
| `tb_clock_tick_generator` | Tick generation |
| `tb_control_unit` | FSM transitions |
| `tb_stopwatch` | Counting and clearing |
| `tb_countdown_timer` | Loading, counting and alarm |
| `tb_lap_capture` | Capture and clear |
| `tb_display_controller` | Digit scanning |
| `tb_seven_segment_decoder` | Patterns for all 16 inputs (inspect the output) |
| `tb_stopwatch_timer_system` | Integrated behaviour |
 
---
 
## 🌍 Real-World Applications
 
The same building blocks appear in sports timers, laboratory interval timers, kitchen and microwave timers, examination countdowns, and industrial process timing.
 
---
 
## ⚠ Known Limitations
 
- **Countdown from 00:00:** starting without a loaded preset wraps to 127:59.
- **Alarm:** stays high after `acknowledge` until `clear`, `reset` or a new load.
- **Preset range:** values are not checked. Seconds above 59 are accepted, and minutes above 99 show only the last two digits.
- **Buttons:** there is no synchroniser or debouncer, which real hardware needs.
- **Display refresh:** scanning at the full clock rate is too fast for a physical display; add a refresh divider.
- **Tick phase:** the tick generator runs continuously, so the first second after start or resume can be short.
- **Hardware:** verified in simulation only; not synthesised or tested on an FPGA.
 
---
 
## 🔮 Future Scope
 
- [ ] Fix the countdown underflow and clear the alarm on acknowledge
- [ ] Add input synchronisers and debouncing
- [ ] Add a display refresh divider
- [ ] Store multiple laps
- [ ] Make all testbenches fully self-checking
- [ ] Synthesise and test on an FPGA board
 
---
 
## 🤝 Contributing
 
1. Fork the repository.
2. Create a branch: `git checkout -b feature/my-feature`
3. Make your change and run the testbenches.
4. Commit, push and open a pull request.
 
---
 
## 👤 Author
 
**ASHISH MODAK**
GitHub: [@ashish-modak-22](https://github.com/ashish-modak-22)
 
<p align="center"><b>Designed with Verilog HDL | Simulated with Icarus Verilog | Verified with GTKWave</b><br/>⭐ Star this repository if it helps you learn.</p>

---
