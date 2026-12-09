`ifndef XBAR_ENV_PKG_SV
`define XBAR_ENV_PKG_SV

package xbar_env_pkg;
    import uvm_pkg::*;

    import xbar_config_pkg::*;
    import mst_agent_pkg::*;
    import slv_agent_pkg::*;

    `include "uvm_macros.svh"

    `include "xbar_vsqr.sv"

    `include "wr_sb/wr_predictor.sv"
    `include "wr_sb/wr_comparator.sv"
    `include "wr_sb/wr_scoreboard.sv"

    // `include "rd_comparator.sv"
    // `include "wr_comparator.sv"
    // `include "wr_scoreboard.sv"

    `include "xbar_env.sv"
endpackage

`endif
