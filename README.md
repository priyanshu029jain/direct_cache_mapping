# 🧭 Direct-Mapped Cache Controller Simulation

parameterized, synthesizable **direct-Mapped Cache Controller** implemented in Verilog. This module bridges the CPU data bus and main memory, optimizing data retrieval speeds through targeted line index mapping. It includes a robust synchronous reset routine and an integrated valid status array to eliminate cold-boot data hazards.

## 📂 Repository File Structure

```text
direct_cache_mapping/
├── .gitignore              # Specifies untracked compilation & simulation artifacts
├── README.md               # Main architecture overview, port specs, and documentation
├── direct_mapping.v        # Synthesizable RTL implementation of the direct-mapped cache
├── testbench.v             # Comprehensive verification suite and regression simulation
├── direct_mapping.md       # Auto-generated module register documentation export
└── second_simulation.png   # Verified waveform output analysis capturing cache execution
```

## 📌 Architectural Specifications
In this direct-mapped configuration, the physical memory space is chopped cleanly into blocks. Each memory block maps to exactly one assigned slot inside the cache array using a modulo addressing scheme ($Index = Block \pmod{Lines}$).

### Address Space Partitioning
The incoming target memory address is sliced dynamically based on your parameters:

* **Tag Bits ($3\text{ bits}$):** Validates whether the cached block corresponds to the requested upper main memory segment.
* **Index Bits ($2\text{ bits}$):** Points directly to one of the 4 dedicated cache lines.
* **Offset Bits ($2\text{ bits}$):** Selects the target 8-bit data byte from the fetched multi-word cache block.

## 🛠️ Design Features
* **Parameterized Geometry:** Easily adjust block sizes, cache line counts, and memory depth directly via top-level module instantiations.
* **Boot-Up Hazard Protection:** Implements an explicit valid register bitmask across all lines to isolate and prevent power-on transistor garbage value read-hits.
* **Write-Through Protocol:** Ensures data consistency by immediately propagating CPU write operations simultaneously to both the fast cache line and the slower background main memory array.
* **Write-Allocate Policy:** On a cache write-miss, the target block location is instantly initialized, assigned its tag, and mapped directly into the cache structure.


### Memory Address Field Slices
The 5-bit master memory address line is split directly by the hardware decoder logic into two distinct logical fields:

```text
Bit Position:    [6]       [5]       [4]   |       [3]       [2]   |   [1]       [0]
 Field Mapping:  <---- Tag (3 bits) ---->  |  <- Index (2 bits) -> |  <- Offset (2 bits) ->
```

## 🛠️ Toolchain & EDA Tools
This project was developed, simulated, and documented using the following industrial and open-source hardware engineering tool suite:

* **Design & IDE:** [VS Code](https://code.visualstudio.com/) — Integrated development environment used for writing synthesizable RTL code.
* **Documentation Engine:** [TerosHDL](https://teroshdl.github.io/teroSHDL/) — Used for real-time code parsing, block diagram schematic generation, and automated markdown documentation formatting.
* **Simulation & Synthesis Compiler:** [Icarus Verilog (iVerilog)](http://iverilog.icarus.com/) — Open-source Verilog simulation and synthesis tool used to compile the RTL design and testbench.
* **Waveform Viewer:** [GTKWave](https://gtkwave.sourceforge.net/) — Fully featured wave viewer used to open and analyze the compiled `.vcd` (Value Change Dump) simulation files to verify the controller's state machine transitions.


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
    #bash cmd
    iverilog -o sim_out.vvp rtl_design/direct_mapping.v testbench/testbench.v
    vvp sim_out.vvp
    gtkwave waveform/testbench.vcd
```