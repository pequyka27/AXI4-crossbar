`ifndef SLV_AGENT_PKG_SV
`define SLV_AGENT_PKG_SV

package slv_agent_pkg;
    import uvm_pkg::*;
    
    import xbar_config_pkg::*;
    `include "uvm_macros.svh"

    // `include "slv_mem.sv"

    `include "read/slv_rd_item.sv"
    `include "read/slv_rd_drv.sv"
    `include "read/slv_rd_mon.sv"

    `include "write/slv_wr_item.sv"
    `include "write/slv_wr_drv.sv"
    `include "write/slv_wr_mon.sv"
    
    `include "slv_agent.sv"
endpackage

`endif
