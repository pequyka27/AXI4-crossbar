`ifndef XBAR_TEST_PKG_SV
`define XBAR_TEST_PKG_SV

package xbar_test_pkg;
    import uvm_pkg::*;

    import xbar_config_pkg::*;
    import mst_agent_pkg::*;
    import slv_agent_pkg::*;
    import xbar_env_pkg::*;
    import xbar_seq_pkg::*;

    localparam TIMEOUT = 1ms;

    `include "uvm_macros.svh"

    `include "base_test.sv"
    // `include "mixed/mixed_test.sv"
    // `include "read/read_test.sv"
    // `include "write/write_test.sv"

endpackage

`endif
