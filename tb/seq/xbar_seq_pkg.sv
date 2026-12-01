`ifndef XBAR_SEQ_PKG_SV
`define XBAR_SEQ_PKG_SV

package xbar_seq_pkg;
    import uvm_pkg::*;
    import xbar_config_pkg::*;
    import mst_agent_pkg::*;
    import xbar_env_pkg::*;

    `include "uvm_macros.svh"

    `include "xbar_vseq.sv"
    
endpackage

`endif