`ifndef XBAR_VSQR
`define XBAR_VSQR

class xbar_vsqr extends uvm_sequencer;
    `uvm_component_utils(xbar_vsqr)
    
    mst_rd_sqr rd_sqr [S_COUNT];
    mst_wr_sqr wr_sqr [S_COUNT];

    function new (string name = "xbar_vsqr", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif
