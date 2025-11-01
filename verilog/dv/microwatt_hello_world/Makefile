# --- DEFAULT TARGET ---
all: microwatt_hello_world

# --- C Compilation ---
PREFIX = powerpc64le-linux-gnu-
CC = $(PREFIX)gcc
OBJCOPY = $(PREFIX)objcopy
CFLAGS = -O2 -g -nostdlib -fno-builtin -T linker.ld -static

hello_world.elf: hello_world.c linker.ld
	$(CC) $(CFLAGS) -o $@ $<

hello_world.bin: hello_world.elf
	$(OBJCOPY) -O binary $< $@

hello_world.hex: hello_world.bin
	od -An -t x4 -w4 $< | sed -e 's/ //g' > $@

clean:
	rm -f *.elf *.bin *.hex *.vvp *.vcd uart_output.log

# --- Simulation Targets ---
vvp: hello_world.hex
	iverilog -g2012 -o microwatt_hello_world.vvp -s microwatt_hello_world_tb \
		-I $(CARAVEL_VERILOG_PATH)/rtl \
		-I $(CARAVEL_VERILOG_PATH)/rtl/defines \
		-I $(CORE_VERILOG_PATH)/rtl \
		-I $(PDK_ROOT)/sky130A/libs.v \
		$(CARAVEL_VERILOG_PATH)/rtl/defines.v \
		$(CARAVEL_VERILOG_PATH)/rtl/caravel.v \
		$(CARAVEL_VERILOG_PATH)/rtl/caravel_core.v \
		$(CARAVEL_VERILOG_PATH)/rtl/housekeeping.v \
		$(CORE_VERILOG_PATH)/rtl/mgmt_core_wrapper.v \
		$(CORE_VERILOG_PATH)/rtl/mgmt_core.v \
		$(PDK_ROOT)/sky130A/libs.v/sky130_fd_sc_hd.v \
		$(PDK_ROOT)/sky130A/libs.v/sky130_fd_io.v \
		$(PDK_ROOT)/sky130A/libs.v/sky130_sram_macros.v \
		../../../ip/CF_SRAM_1024x32_wb_wrapper/verilog/ram_controller_wb.v \
		../../../ip/CF_SRAM_1024x32_wb_wrapper/verilog/CF_SRAM_1024x32.v \
		../../../ip/CF_SRAM_1024x32_wb_wrapper/verilog/CF_SRAM_1024x32_wb_wrapper.v \
		microwatt_hello_world_tb.v \
		+verilog-ext+.v \
		+ghdl+../../../vhdl/microwatt/common.vhd \
		+ghdl+../../../vhdl/microwatt/wishbone_types.vhd \
		+ghdl+../../../vhdl/microwatt/core.vhd \
		+ghdl+../../../vhdl/microwatt/logging.vhd \
		+ghdl+../../../vhdl/microwatt/fetch1.vhd \
		+ghdl+../../../vhdl/microwatt/icache.vhd \
		+ghdl+../../../vhdl/microwatt/decode.vhd \
		+ghdl+../../../vhdl/microwatt/decode1.vhd \
		+ghdl+../../../vhdl/microwatt/decode2.vhd \
		+ghdl+../../../vhdl/microwatt/register_file.vhd \
		+ghdl+../../../vhdl/microwatt/cr_file.vhd \
		+ghdl+../../../vhdl/microwatt/execute1.vhd \
		+ghdl+../../../vhdl/microwatt/loadstore1.vhd \
		+ghdl+../../../vhdl/microwatt/mmu.vhd \
		+ghdl+../../../vhdl/microwatt/dcache.vhd \
		+ghdl+../../../vhdl/microwatt/writeback.vhd \
		+ghdl+../../../vhdl/microwatt/fpu_common.vhd \
		+ghdl+../../../vhdl/microwatt/fpu_fsm.vhd \
		+ghdl+../../../vhdl/microwatt/fpu.vhd \
		+ghdl+../../../vhdl/microwatt/core_debug.vhd \
		+ghdl+../../../vhdl/microwatt/wishbone_debug_master.vhd \
		+ghdl+../../../vhdl/microwatt/dmi_dtm.vhd \
		+ghdl+../../../vhdl/microwatt/divider.vhd \
		+ghdl+../../../vhdl/microwatt/multiply.vhd \
		+ghdl+../../../vhdl/microwatt/plru.vhd

microwatt_hello_world: vvp
	vvp microwatt_hello_world.vvp
