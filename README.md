Contributors: [Free-95 (Tejas Patel)](https://github.com/Free-95), [ChikkiPikki (Tanay Shah)](https://github.com/ChikkiPikki/)
___
# Project Description
>Edge AI SoC for predictive maintenance using MicroWatt, Caravel fabric, ChipFoundry SRAM, and TinyML running on the RISC V based core of MicroWatt for real-time sensor analysis.
## **AI-Accelerated Predictive Maintenance SoC**

### 1. Problem Statement

In critical industries like manufacturing, energy, and aerospace, the unexpected failure of machinery leads to costly downtime, production loss, and safety hazards. Current maintenance strategies are often inefficient:

- **Reactive Maintenance:** Fixing equipment only after it breaks.  
- **Scheduled Maintenance:** Replacing parts on a fixed schedule, which is wasteful if the parts are still healthy.  

While cloud-based AI analysis of sensor data is an improvement, it suffers from significant drawbacks: it requires constant, high-bandwidth network connectivity, incurs high data transmission and storage costs, and introduces latency that can be too slow for immediate action.

#### **The Solution: Edge AI SoC**

This SoC solves the problem by performing the entire AI workflow—from data acquisition to final analysis—directly on the device. It processes continuous streams of sensor data (vibration, acoustic, temperature) in real-time. Instead of sending gigabytes of raw data to the cloud, it sends only tiny, actionable alerts (e.g., "Bearing failure probability: 85%"). This makes it faster, cheaper, more reliable, and more secure.

___
### 2. System Architecture

The SoC is a heterogeneous computing system that combines a flexible CPU with specialized hardware accelerators, all connected via the **Caravel Wishbone bus fabric** from ChipFoundry.

- **CPU Core (64-bit MicroWatt, OpenPOWER):** Runs the operating system, manages hardware blocks, and executes the final application logic. Supports Micropython and Tiny ML.  
- **Caravel Wishbone Bus Fabric:** Proven open-source communication backbone, used in ChipFoundry’s reference SoCs.  
- **Memory System:**  
  - **On-chip SRAM:** Replace generic models with **ChipFoundry Commercial SRAM macros**, validated for Sky130.  
  - **External Flash/RAM:** Connected through Caravel-supported controllers (QSPI/SPI, LPDDR if available).  
- **Sensor Interface Unit:** Implemented using **Caravel GPIO and analog interface blocks**, combined with a custom DMA.  
- **DSP/FFT Accelerator:** Custom accelerator or open-source FFT core wrapped with Caravel Wishbone interfaces.  
- **TinyML on RISC V:** Use the RISC V core to run a custom model for the problem statement using Tiny ML.  
- **GPIOs:** Use Caravel GPIOs for network controllers (WiFi, Bluetooth).  

___
# Proposal
### Implementation Roadmap for a Custom Chip
### **Stage 0: Training the Machine Learning Model for TinyML**

**Objective:** Develop and optimize a lightweight machine learning model that can run efficiently on the TinyML accelerator.

- **Step 0.1: Dataset Preparation**  
  - Collect representative sensor datasets (vibration, acoustic, temperature).  
  - Preprocess into time-series and frequency-domain features (FFT, spectrograms).  

- **Step 0.2: Model Design & Training**  
  - Use TensorFlow Lite Micro or Apache TVM to design compact models (e.g., 1D-CNN, RNN, or anomaly detection models).  
  - Train models offline using Python frameworks, ensuring they are small enough for edge inference.  

- **Step 0.3: Model Quantization & Optimization**  
  - Quantize to 8-bit integers to reduce memory and compute cost.  
  - Apply pruning and knowledge distillation to further optimize performance.  

- **Step 0.4: Hardware-Aware Compilation**  
  - Compile the model with **TensorFlow Lite for Microcontrollers** or **TVM** targeting the TinyML accelerator.  
  - Validate correctness and accuracy of the compiled model.  

- **Step 0.5: Verification in Simulation**  
  - Run the model on a software simulator of the TinyML accelerator.  
  - Ensure the outputs match expected classifications from the Python-trained model.  

**Deliverable:** A compact, quantized TinyML model binary, verified in simulation, ready to be integrated with the hardware accelerator in later stages.

### **Stage 1: The Minimal Core System**

**Objective:** Create a verified, synthesizable netlist of the basic SoC where the CPU can execute code from on-chip memory.

- **Step 1.1: RTL Acquisition & Setup**  
  - Acquire the **MicroWatt CPU core (VHDL)**, which has a Wishbone master interface.  
  - Use **ChipFoundry Commercial SRAM** macros for instruction/data memory.  
  - Environment: ChipFoundry-supported EDA flow with LibreLane/OpenLane2 for synthesis.  

- **Step 1.2: Top-Level SoC Design (RTL)**  
  - Build around the **Caravel harness**, using its Wishbone interconnect.  
  - Instantiate the CPU, **ChipFoundry SRAM**, and Caravel UART.  
  - Use Caravel’s built-in address decoder to manage the memory map.  

- **Step 1.3: Verification**  
  - Write a testbench pre-loading ChipFoundry SRAM with a test program.  
  - Perform RTL simulation to confirm that the CPU can write to the Caravel UART registers.  
  - Post-synthesis gate-level simulations ensure correctness.  

- **Step 1.4: "Hello, World!" and Synthesis**  
  - Run a simple C test program via the MicroWatt cross-compiler.  
  - Synthesize with **Sky130 standard cell libraries** through ChipFoundry’s flow.  
  - **Deliverable:** Verified gate-level netlist of the minimal SoC.  

---

### **Stage 2: Integrating Memory and Storage**

**Objective:** Add controllers for external RAM and flash, leveraging Caravel-supported IP.

- **Step 2.1: Acquire ChipFoundry-Compatible Memory Controllers**  
  - Use Caravel-supported **SPI/QSPI flash controller** and **external RAM interface** (if available in OpenFrame).  

- **Step 2.2: RTL Integration**  
  - Instantiate controllers within the Caravel fabric.  
  - If an AXI-based controller is required, integrate via a **Wishbone-to-AXI bridge**.  

- **Step 2.3: System-Level Verification**  
  - Test external memory access using bus functional models (BFMs) for flash/RAM.  
  - Run a `memory_test.c` program on the simulated SoC.  

- **Deliverable:** Verified netlist with memory and flash controllers integrated.  

---

### **Stage 3: Building the Data Ingestion Path**

**Objective:** Add a custom Wishbone DMA controller for high-speed sensor data capture.

- **Step 3.1: RTL Design**  
  - Design a **Wishbone DMA controller** with:  
    - Slave port for CPU configuration.  
    - Master port to write sensor data into SRAM or external RAM.  
    - FIFO input for data from sensors.  
  - Wrap sensor inputs with **Caravel GPIO/analog blocks**.  

- **Step 3.2: RTL Integration**  
  - Connect the DMA and sensor wrapper to the Caravel fabric.  
  - Update memory map for DMA registers.  

- **Step 3.3: Verification**  
  - Create a sensor BFM to simulate ADC input.  
  - Run `dma_test.c` to confirm DMA transfers into memory.  

- **Deliverable:** Verified SoC with custom DMA and sensor ingestion path.  

---

### **Stage 4: Integrating the Accelerators**

**Objective:** Integrate FFT and TinyML accelerators with Caravel Wishbone compatibility.

- **Step 4.1: RTL Design**  
  - FFT Core: Use an open-source FFT core, wrapped with Caravel Wishbone slave/master ports.  
  - TinyML Engine: Custom lightweight ML accelerator with Wishbone interfaces.  

- **Step 4.2: RTL Integration**  
  - Instantiate both accelerators into Caravel.  
  - Assign memory-mapped control registers.  

- **Step 4.3: Full-Chip Verification**  
  - Write an application to run the end-to-end flow:  
    1. Load test sensor data into memory.  
    2. Trigger FFT accelerator.  
    3. Pass results into TinyML model running on the CPU.  
    4. Retrieve final classification result.  

- **Deliverable:** Fully verified, tape-out-ready gate-level netlist of the AI SoC.  

___
## Resources and References

#### **CPU Core & Bus**
- **MicroWatt (OpenPOWER):** [https://github.com/antonblanchard/microwatt](https://github.com/antonblanchard/microwatt)  
- **Caravel SoC Framework:** [https://github.com/chipfoundry/caravel_user_project](https://github.com/chipfoundry/caravel_user_project)  
- **Wishbone Spec:** [https://opencores.org/documents/wishbone_b4.pdf](https://opencores.org/documents/wishbone_b4.pdf)  

#### **Memory & Peripherals**
- **Commercial SRAM (ChipFoundry):** [https://chipfoundry.io/commercial-sram](https://chipfoundry.io/commercial-sram)  
- **Caravel Analog/IO Blocks:** [https://github.com/chipfoundry/caravel_user_project_analog](https://github.com/chipfoundry/caravel_user_project_analog)  
- **OpenFrame Reference:** [https://github.com/chipfoundry/openframe_user_project](https://github.com/chipfoundry/openframe_user_project)  

#### **Accelerators & Software**
- **OpenOFDM FFT Core:** [https://github.com/laforest/OpenOFDM/blob/master/fpga/ofdm_tx/fft.v](https://github.com/laforest/OpenOFDM/blob/master/fpga/ofdm_tx/fft.v)  
- **TensorFlow Lite for Microcontrollers:** [https://www.tensorflow.org/lite/microcontrollers](https://www.tensorflow.org/lite/microcontrollers)  

#### **Tools & Flows**
- **LibreLane/OpenLane2:** [https://librelane.readthedocs.io/en/latest](https://librelane.readthedocs.io/en/latest)  
- **SkyWater PDK:** [https://skywater-pdk.readthedocs.io/en/main](https://skywater-pdk.readthedocs.io/en/main)  
- **ChipFoundry Knowledge Base:** [https://chipfoundry.io/knowledge-base](https://chipfoundry.io/knowledge-base)  

#### **AI tools**
- **Gemini**: [‎Gemini - Microwatt SoC Project Ideas](https://gemini.google.com/share/5ac232619397)
- The prompt output was later edited to use ChipFoundry's tools and components.
---
