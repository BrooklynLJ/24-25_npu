# 24-25_npu
This repo contains a project that can slot into the Efabless Caravel user space as a hardware accelerator and I/O manager. This user space is specifically meant to accelerate neuron calculations using the lookup table method described [here](https://www.sciencedirect.com/science/article/abs/pii/S0165027018303017).
> [!TIP]
> If multiple people will be working together on this repo, ensure the same version of Vivado is used to prevent incompatibility issues. We recommend using Vivado 2019.2 or newer.

### Helpful Links:
- Userspace toplevel pulled from https://github.com/efabless/caravel/blob/main/verilog/rtl/__user_project_wrapper.v
- Wishbone B4 https://cdn.opencores.org/downloads/wbspec_b4.pdf
- Wishbone B3 https://wishbone-interconnect.readthedocs.io/en/latest/01_introduction.html


## Process Flow
1. Install Vivado
> [!NOTE]
> This project was made using Vivado 2019.2, please use this or a newer version to access the project
2. Clone this repo into the Xilinx folder created during installation.
3. In Vivado, open the project at [NPU_Userspace/NPU_Userspace.xpr](NPU_Userspace/NPU_Userspace.xpr)
4. Ensure `Toplevel.v` is selected as the toplevel design file and `Toplevel_tb.v` is selected as the toplevel simulation file.
5. In the left panel, right-click `Simulation` and select `Run Simulation`


## Userspace Explanation
### Toplevel
The Toplevel file contains the connections for all modules. This toplevel can be directly inserted into the caravel user project wrapper with wire names directly passed through.
- Testbench found [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/TopLevel_tb.v)

### Memory Module - Base Address = 0x30000000
- The src files should be in bram_wb/ folder
- The wait time for wb3/wb4 interfaces is currently 1 cycle since the memory IP has a delay of 2 cycles on reads
      Should be a way to bring the read delay down to 1
      May need to change IP block for that
- Testbenches found [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/imports/Memory/tb_memory_intf.v) and [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/DMA_MemFull_tb.v)

### DMA Module - Base Address = 0x30400000
- Altered from https://github.com/ZipCPU/zipcpu/tree/master/rtl/zipdma
- Changed peripheral side to work with Wishbone B3 instead of Wishbone B4
- Testbenches found [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/DMA_SD_tb.v) and [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/DMA_LUT_tb.v)

### LUT Module - Base Address = 0x30500000
- Designed from scratch.
- Operates on 32-bit floating point numbers
- Some FP operations based on https://github.com/nishthaparashar/Floating-Point-ALU-in-Verilog/tree/master/ALU
- Testbench found [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/DMA_LUT_tb.v)
![LUT Addresses](doc/LUT_Address.PNG)

### Synaptic Module - Base Address = 0x30600000
- TODO

### SD Interface Module - Base Address = 0x30700000
- Altered from https://github.com/ZipCPU/sdspi
- Full documentation found [here](doc/sdspi.pdf)
- Variable output timing set INITIAL_CLKDIV in header found [here](NPU_Userspace/NPU_Userspace.srcs/sources_1/imports/SD_Card_Interface_Module/sdspi.v)
- Changed acknowledge timing to work with DMA module
- Testbench found [here](NPU_Userspace/NPU_Userspace.srcs/sim_1/new/DMA_SD_tb.v)


## TODOs
- [ ] Complete Synaptic Module
- [ ] Ensure interrupts function correctly
- [ ] Complete documentation
