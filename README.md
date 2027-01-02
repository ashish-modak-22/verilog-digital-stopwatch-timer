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
