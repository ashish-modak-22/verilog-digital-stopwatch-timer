# ⏱️Programmable Digital Stopwatch & Countdown Timer System 

<p align="center">  
  <strong> A Modular Digital System Designed Using Verilog HDL</strong> 
<p align="center">
  
<p align="center"> 
  <img src="https://img.shields.io/badge/HDL-Verilog--2001-blue?style=for-the-badge" />  
 <img src="https://img.shields.io/badge/Simulation-Icarus%20Verilog-orange?style=for-the-badge" />  
 <img src="https://img.shields.io/badge/Waveform-GTKWave-green?style=for-the-badge" />   
<img src="https://img.shields.io/badge/Status-In%20Development-yellow?style=for-the-badge" /> 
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
