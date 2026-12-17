--single-unit
--lint-only
--ignore-unknown-modules
--allow-use-before-declare
--timescale=1ns/100ps
-DUVM_NO_DPI
-Wno-empty-body
-Wno-unused

-I E:/Altera/questa_fse/verilog_src/uvm-1.2/src
-I rtl
-I tb/if
-I tb/config
-I tb/agents/master_agent
-I tb/agents/slave_agent
-I tb/env
-I tb/seq
-I tb/tests

E:/Altera/questa_fse/verilog_src/uvm-1.2/src/uvm_pkg.sv
tb/config/xbar_config_pkg.sv
tb/if/axi_if.sv
tb/if/axi4_sva.sv
tb/agents/master_agent/mst_agent_pkg.sv
tb/agents/slave_agent/slv_agent_pkg.sv
tb/env/xbar_env_pkg.sv
tb/seq/xbar_seq_pkg.sv
tb/tests/xbar_test_pkg.sv
.vscode/slang_prelude.sv
