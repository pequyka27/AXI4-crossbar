`ifndef MST_AGENT_PKG_SV
`define MST_AGENT_PKG_SV

package mst_agent_pkg;
    import uvm_pkg::*;
    
    import xbar_config_pkg::*;
    `include "uvm_macros.svh"

    `include "read/mst_rd_item.sv"
    `include "read/seq/mst_rd_base_seq.sv"
    `include "read/mst_rd_sqr.sv"
    `include "read/mst_rd_drv.sv"
    `include "read/mst_rd_mon.sv"

    `include "write/mst_wr_item.sv"

    `include "write/seq/mst_wr_base_seq.sv"

    `include "write/mst_wr_sqr.sv"
    `include "write/mst_wr_drv.sv"
    `include "write/mst_wr_mon.sv"
    
    `include "mst_agent.sv"
endpackage

`endif
