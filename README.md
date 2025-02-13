# 24-25_npu
NeuroProcessor Userspace



# Current TODOs
- complete top level interconnections
- top level test bench
- fix configuration for Zedboard
- define wishbone better, does it work as an inout or seperate input and output lines as shown by user_wrapper definition
    - listed as MPRJ_IO_PADS
- Create temp definitions of IO to finish connections
- Define SD card/Synaptic Module GPIO Interconnects


# Temp Documentation
- connections to userspace pulled from https://github.com/efabless/caravel/blob/main/verilog/rtl/__user_project_wrapper.v

-Wishbone B4 https://cdn.opencores.org/downloads/wbspec_b4.pdf


# Memory Module ReadME
- The src files should be in bram_wb/ folder
- The wait time for wb3/wb4 interfaces is currently 1 cycle since the memory IP has a delay of 2 cycles on reads
      Should be a way to bring the read delay down to 1
      May need to change IP block for that
  


