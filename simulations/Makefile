# Makefile for running the GHDL simulation and analyze the resulting signals with GTKWave

# the path of the vhdl directory relative to the Makefile
VHDL_PATH = ../vhdl/
SIM_PATH = ../simulations/
TESTBENCH ?= PIC

# the vhdl files you want to compile
FILES = $(VHDL_PATH)alu_pkg.vhd \
	$(VHDL_PATH)instruction_decoder_pkg.vhd \
	$(VHDL_PATH)DECODER.vhd \
	$(VHDL_PATH)ALU.vhd \
	$(VHDL_PATH)MEMORY.vhd \
	$(VHDL_PATH)W_REGISTER.vhd \
	$(VHDL_PATH)STACK.vhd \
	$(VHDL_PATH)MUX.vhd \
	$(VHDL_PATH)INSTRUCTION_REGISTER.vhd \
	$(VHDL_PATH)TOP.vhd \
	$(VHDL_PATH)PIC.vhd

# testbench parameters
WORKDIR = work

# GHDL config
GHDL_CMD 	= ghdl
GHDL_FLAGS 	= --std=08 --workdir=$(WORKDIR)

# wave viewer config
WAVEFORM_VIEWER = gtkwave

all: clean make run view

make:
ifeq ($(strip $(TESTBENCH)),)
	echo "TESTBENCH missing. Call with TESTBENCH=<tb_entity_name>."
	exit 1
endif

	mkdir -p $(WORKDIR)
	$(GHDL_CMD) -a $(GHDL_FLAGS) $(FILES)
	$(GHDL_CMD) -e $(GHDL_FLAGS) $(TESTBENCH)

run:
	$(GHDL_CMD) -r $(GHDL_FLAGS) --workdir=$(WORKDIR) $(TESTBENCH) --vcd=$(TESTBENCH).vcd 
	mv $(TESTBENCH).vcd $(WORKDIR)/

view:
	$(WAVEFORM_VIEWER) --dump=$(WORKDIR)/$(TESTBENCH).vcd

clean:
	rm -rf $(WORKDIR)
