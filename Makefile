IVERILOG=iverilog
VVP=vvp
SIM=SIM/fifo_sim

.PHONY: all sim wave clean
all: sim
sim:
	mkdir -p SIM
	$(IVERILOG) -g2012 -Wall -o $(SIM) RTL/sync_fifo.v TB/tb_sync_fifo.v
	$(VVP) $(SIM)
wave: sim
	gtkwave SIM/sync_fifo.vcd
clean:
	rm -f $(SIM) SIM/*.vcd
