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
    CMP["Comparison & Control Logic"]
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
    SW --> CMP
    CD --> CMP
    LAP --> DISP
    CMP --> DISP
    CMP --> ALARM
    DISP --> DEC
    DEC --> OUT
```
 
*Note: This is the preliminary architecture. Module interfaces and signal connections will be finalized during system design.*

---

 
## 🧩 Design Modules
 
The RTL implementation will be divided into independent modules.
 
| Module             | Responsibility                               |
| :----------------- | :------------------------------------------- |
| Clock Divider      | Generate a slower timing enable signal       |
| Stopwatch          | Maintain elapsed time                        |
| Countdown Timer    | Maintain and decrement configured time       |
| Lap Capture        | Store captured lap information               |
| Control Unit       | Manage operating modes and transitions       |
| Display Controller | Select digits and coordinate display updates |
| 7-Segment Decoder  | Convert digit values into segment patterns   |
 
## 🔄 Development & Verification Workflow
 
Each module will be developed and verified independently before system integration.
 
```mermaid
flowchart TD
    A["Module Specification"]
    B["RTL Design<br/>(Verilog-2001)"]
    C["Testbench Development"]
    D["Compile with Icarus Verilog"]
    E["Functional Simulation"]
    F["Waveform Analysis<br/>(GTKWave)"]
    G{"All Tests Passed?"}
    H["Debug & Modify RTL"]
    I["Module Verified"]
    J["System Integration"]
    K["Final System Verification"]
 
    A --> B --> C --> D --> E --> F --> G
    G -- No --> H --> D
    G -- Yes --> I --> J --> K
```

---
