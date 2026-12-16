IVERILOG ?= iverilog
VVP ?= vvp
RTL ?= rtl/rr_arbiter.sv
PORTS ?= 1 2 3 5
SEEDS ?= 11 47 157

.PHONY: test
test:
	@set -eu; d=$$(mktemp -d); trap 'rm -rf "$$d"' EXIT; \
	for n in $(PORTS); do \
	  $(IVERILOG) -g2012 -s rr_arbiter_tb -Prr_arbiter_tb.PORTS=$$n -o "$$d/tb" $(RTL) tb/rr_arbiter_tb.sv; \
	  for s in $(SEEDS); do $(VVP) "$$d/tb" +seed=$$s; done; \
	done
