-i ../rtl
-i ../tb/if
-i ../tb/config
-i ../tb/agents/master_agent
-i ../tb/agents/slave_agent
-i ../tb/env
-i ../tb/seq
-i ../tb/tests

../rtl/priority_encoder.v
../rtl/arbiter.v
../rtl/axi_register_rd.v
../rtl/axi_register_wr.v
../rtl/axi_crossbar_addr.v
../rtl/axi_crossbar_rd.v
../rtl/axi_crossbar_wr.v
../rtl/axi_crossbar.v

../tb/config/xbar_config_pkg.sv
../tb/if/axi_if.sv
../tb/if/axi4_sva.sv
../tb/agents/master_agent/mst_agent_pkg.sv
../tb/agents/slave_agent/slv_agent_pkg.sv
../tb/env/xbar_env_pkg.sv
../tb/seq/xbar_seq_pkg.sv
../tb/tests/xbar_test_pkg.sv
../tb/top/tb_top.sv
