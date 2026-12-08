VERILATOR ?= verilator
VFLAGS    := --cc --exe -Wall -Irtl -CFLAGS "-I$(CURDIR)/tb -O1"

# $(call vrun,<top>,<verilog files>,<tb cpp>,<extra flags>)
define vrun
	@mkdir -p obj_dir/$(1)
	$(VERILATOR) $(VFLAGS) $(4) --top-module $(1) --Mdir obj_dir/$(1) $(2) $(CURDIR)/$(3)
	$(MAKE) -s -C obj_dir/$(1) -f V$(1).mk V$(1)
	./obj_dir/$(1)/V$(1)
endef

RTL := rtl

.PHONY: all fifo spv route arb alloc xbar inunit router network gen clean

all: fifo spv route arb alloc xbar inunit router network

gen:
	python3 scripts/gen_spv.py 12 1 5 rtl/spv_rom.v

spv:
	$(call vrun,spv_rom,$(RTL)/spv_rom.v,tb/tb_spv.cpp,)

route:
	$(call vrun,tb_route_top,tb/tb_route_top.v $(RTL)/route_comp.v $(RTL)/spv_rom.v,tb/tb_route.cpp,)

clean:
	rm -rf obj_dir
