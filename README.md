# PIC16F84A Project (VHDL)
# Kaiyuan Jiang, last modified: 03/06/2025



-- Structure of the repository?

This repository contains three folders: simulations/, synthesis/ and vhdl/. 

simulations/ is responsible for the test bench simulation. synthesis/ is the address where the synthesis flow is carried. vhdl/ is the folder containing the entities and top file. But I found something wrong when referring this folder in `synthesis/configure`. So another buffer source folder `synthesis/vhdl` is created which also contains these files.

And there are two more independent files: ELEC_E9540_Study_Diary.pdf & README.md. 




-- How to run the main test simulation?

simulations/ is the address where the simulation is executed. Normally, the main test simulation for this PIC project should be run with `make TESTBENCH=PIC`. But in the Makefile I have already defined the testbench name as `PIC` as follows:
`TESTBENCH ?= PIC`
So in this case, it is enough to simply run with `make` in the simulations/ address.




-- How to do the synthesis flow?

The synthesis flow is carried in synthesis/ foler. There are two steps for this:
1. Run the configure file. It defines the design specific parameters used by the synthesis flow. Running configure creates variable file `synthesize.tcl` which is the actual synthesis script that is executable. Just simply run this in terminal:
`./configure`

2. After this, run the synthesis script as follows:
`genus -common_ui -batch -files synthesize.tcl`

The script `synthesize.tcl` actually integrates all the related commands to be executed in the flow. If possible, I suggest to run every single command line by line, by which we could understand the progress of the flow more deeply.

