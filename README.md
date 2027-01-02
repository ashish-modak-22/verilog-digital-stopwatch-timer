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

<p align="center">
  <a href="#-overview">Overview</a> •
  <a href="#️-system-architecture">Architecture</a> •
  <a href="#-rtl-modules">RTL Modules</a> •
  <a href="#-getting-started">Getting Started</a> •
  <a href="#-verification">Verification</a> •
  <a href="#-known-limitations">Limitations</a>
</p>

---

## 📌 Overview

The **Programmable Digital Stopwatch & Countdown Timer System** is a modular digital hardware design project developed using **Verilog HDL (Verilog-2001)**.

The project combines fundamental digital electronics concepts, including combinational logic, sequential circuits, registers, counters, multiplexers, and finite state machines (FSMs), into a practical digital timing system.

The design will be developed, simulated, and verified using open-source simulation tools without requiring a physical FPGA board.

## ✨ Planned Features

<table>
  <tr>
    <td align="center" width="33%">
      <h3>⏱️</h3>
      <b>Stopwatch</b><br/>
      <sub>Start, pause, resume, and reset operations</sub>
    </td>
    <td align="center" width="33%">
      <h3>⏳</h3>
      <b>Countdown Timer</b><br/>
      <sub>Configurable countdown functionality</sub>
    </td>
    <td align="center" width="33%">
      <h3>📍</h3>
      <b>Lap Capture</b><br/>
      <sub>Capture and store lap values</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <h3>🔔</h3>
      <b>Alarm</b><br/>
      <sub>Alert generation when countdown reaches zero</sub>
    </td>
    <td align="center" width="33%">
      <h3>🔢</h3>
      <b>7-Segment Display</b><br/>
      <sub>Digit decoding and display multiplexing</sub>
    </td>
    <td align="center" width="33%">
      <h3>🎛️</h3>
      <b>Control Unit</b><br/>
      <sub>FSM-based coordination of system operations</sub>
    </td>
  </tr>
</table>
 
---

## 🏗️ System Architecture
 
The system will follow a modular architecture in which individual functional blocks communicate with the central control and display logic.
 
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
 
    classDef io fill:#0ea5e9,stroke:#0369a1,color:#fff,stroke-width:2px
    classDef ctrl fill:#8b5cf6,stroke:#5b21b6,color:#fff,stroke-width:2px
    classDef core fill:#10b981,stroke:#047857,color:#fff,stroke-width:2px
    classDef disp fill:#f59e0b,stroke:#b45309,color:#111,stroke-width:2px
    classDef alert fill:#ef4444,stroke:#991b1b,color:#fff,stroke-width:2px
 
    class INPUT,OUT io
    class CTRL,CLK ctrl
    class SW,CD,LAP,CMP core
    class DISP,DEC disp
    class ALARM alert
```
 
> [!NOTE]
> This is the preliminary architecture. Module interfaces and signal connections will be f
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
 
    classDef build fill:#3b82f6,stroke:#1d4ed8,color:#fff,stroke-width:2px
    classDef test fill:#8b5cf6,stroke:#5b21b6,color:#fff,stroke-width:2px
    classDef check fill:#f59e0b,stroke:#b45309,color:#111,stroke-width:2px
    classDef fix fill:#ef4444,stroke:#991b1b,color:#fff,stroke-width:2px
    classDef done fill:#10b981,stroke:#047857,color:#fff,stroke-width:2px
 
    class A,B,C build
    class D,E,F test
    class G check
    class H fix
    class I,J,K done
```
 
### Verification Strategy
 
- Individual module-level testbenches.
- Normal operating condition verification.
- Reset and boundary-condition testing.
- Counter rollover and timing verification.
- FSM transition verification.
- Integrated system simulation.
- GTKWave waveform inspection.
 
---

## 🛠️ Technology Stack
 
| Technology         | Purpose                               |
| :----------------- | :------------------------------------ |
| Verilog-2001       | RTL hardware description              |
| Visual Studio Code | Development environment               |
| Icarus Verilog     | RTL compilation and simulation        |
| GTKWave            | Digital waveform visualization        |
| Git                | Version control                       |
| GitHub             | Source code hosting and documentation |
| Mermaid            | Architecture and workflow diagrams    |
 
## 📁 Repository Structure
 
<details>
<summary><b>📂 Click to view the folder tree</b></summary>
 
```text
Verilog-Digital-Stopwatch-Timer/
│
├── docs/
│   ├── architecture/
│   ├── block-diagrams/
│   └── simulation-evidence/
│
├── rtl/
│   ├── clock/
│   ├── stopwatch/
│   ├── countdown/
│   ├── lap/
│   ├── control/
│   └── display/
│
├── testbench/
│   ├── clock/
│   ├── stopwatch/
│   ├── countdown/
│   ├── lap/
│   ├── control/
│   └── display/
│
├── simulation/
├── waveforms/
│
├── README.md
└── .gitignore
```
 
</details>
 
---

## 🚀 Getting Started
 
### Prerequisites
 
Install the following tools:
 
- [Visual Studio Code](https://code.visualstudio.com/)
- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [GTKWave](https://gtkwave.sourceforge.net/)
 
### Simulation
 
The project will use Icarus Verilog for compilation and simulation.
 
Example command:
 
```bash
iverilog -o simulation/output.vvp rtl/module.v testbench/tb_module.v
vvp simulation/output.vvp
gtkwave waveform.vcd
```
 
> [!IMPORTANT]
> The commands above illustrate the intended workflow. Actual source paths and filenames will be added as modules are implemented.

---

## 📈 Development Roadmap
 
**Progress:** `██░░░░░░░░░░░` 9 of 13 milestones
 
- [x] Repository initialization
- [x] Project directory structure
- [x] System requirements and specifications
- [x] Detailed system architecture
- [x] Clock generation module
- [x] Stopwatch implementation
- [x] Countdown timer implementation
- [x] Lap capture implementation
- [x] Control unit and FSM
- [ ] 7-segment display logic
- [ ] Module-level verification
- [ ] Complete system integration
- [ ] Final verification and documentation
 
## 🎯 Project Objectives
 
1. Apply digital electronics concepts to a practical RTL design.
2. Develop modular and reusable Verilog hardware components.
3. Understand the integration of combinational and sequential circuits.
4. Gain practical experience in RTL simulation and debugging.
5. Develop systematic verification and documentation practices.
 
## 🔮 Future Scope
 
The current development scope is simulation-first and does not require physical FPGA hardware.
 
The RTL design will follow FPGA-friendly coding practices so that physical implementation on a compatible FPGA development board can be explored in the future.
 
---
 
<p align="center">
  <strong>Designed with Verilog HDL | Simulated with Icarus Verilog | Verified with GTKWave</strong>
</p>
 
<p align="center">
  <em>Learning digital hardware design by building a complete system.</em>
</p>

 ---
