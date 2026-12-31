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

## 📌 Overview

The **Programmable Digital Stopwatch & Countdown Timer System** is a modular digital hardware design project developed using **Verilog HDL (Verilog-2001)**.

The project combines fundamental digital electronics concepts, including combinational logic, sequential circuits, registers, counters, multiplexers, and finite state machines (FSMs), into a practical digital timing system.

The design will be developed, simulated, and verified using open-source simulation tools without requiring a physical FPGA board.

## ✨ Planned Features

| Feature | Description |
|---|---|
| ⏱️ Stopwatch | Start, pause, resume, and reset operations |
| ⏳ Countdown Timer | Configurable countdown functionality |
| 📍 Lap Capture | Capture and store lap values |
| 🔔 Alarm | Alert generation when countdown reaches zero |
| 🔢 7-Segment Display | Digit decoding and display multiplexing |
| 🎛️ Control Unit | FSM-based coordination of system operations |

---

## 🏗️ System Architecture

### High-Level Architecture

```mermaid
flowchart TB
    INPUT["User Control Inputs"]
    CTRL["Control Unit<br/>(Finite State Machine)"]
    CLK["Clock Divider"]
    SW["Stopwatch Module"]
    CD["Countdown Module"]
    LAP["Lap Capture Module"]
    DISP["Display Controller"]
    DEC["7-Segment Decoder"]
    OUT["Display Segment Outputs"]
    ALARM["Alarm Output"]

    INPUT --> CTRL
    CLK --> SW
    CLK --> CD
    CTRL --> SW
    CTRL --> CD
    SW --> LAP
    LAP --> DISP
    SW --> DISP
    CD --> DISP
    CD --> ALARM
    DISP --> DEC
    DEC --> OUT
```

---

