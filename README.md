# Direct-Mapped Cache Controller Simulation

A hardware-accurate Verilog simulation model of a **Direct-Mapped Cache Controller Subsystem**. This design implements a lightweight memory hierarchy mapping a 32-byte main memory array into a fast, 4-line cache array using continuous bit-slice field evaluation.

## 📌 Architectural Specifications

* **Main Memory (RAM):** 32 Blocks (32 Bytes total data space, addressed via `[4:0]`)
* **Cache Memory:** 4 Lines (4 Bytes total capacity, addressed via `[1:0]`)
* **Block/Line Size:** 1 Word (1 Byte per slot; no offset slice needed)
* **Mapping Strategy:** Direct-Mapping Layout
* **Write Policy:** Synchronous Write-Through with Write-Allocate

### Memory Address Field Slices
The 5-bit master memory address line is split directly by the hardware decoder logic into two distinct logical fields:

```text
  Bit Position:   [4]      [3]      [2]   |   [1]      [0]
  Field Mapping:  <---- Tag (3 bits) ----> | <--- Index (2 bits) --->
```

## 🚀 Compilation and Simulation Guide
This workspace is fully optimized for VS Code utilizing the Icarus Verilog (iverilog) compiler toolchain and GTKWave for visual waveform debugging.

**Prerequisites**
Ensure you have the simulation binaries installed on your system terminal:

```text 
    # Verify installations
    iverilog -v
    vvp -v
```
## 💻Execution Steps
1. **Open your Terminal at the root project directory** 
1. **Compile the Design Modules Together**
2. **Execute the Compiled Binary**
4. **Analyze the Output Waveform**

```text
# 1. Compile the Verilog module and testbench together from the root directory
iverilog -o sim_out.vvp rtl_design/direct_mapping.v testbench/testbench.v

# 2. Run the simulation binary (runs the test sequences and creates the dump file)
vvp sim_out.vvp

# 3. View the timing diagrams and look at the hits/misses visually in GTKWave
gtkwave waveform/testbench.vcd
```