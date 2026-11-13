`ifndef MST_WR_MON_SV
`define MST_WR_MON_SV

class mst_wr_mon extends uvm_monitor;
    `uvm_component_utils(mst_wr_mon)

    function new (string name = "mst_wr_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);
    endfunction

    virtual task run_phase ();
    
    endtask

endclass

`endif
