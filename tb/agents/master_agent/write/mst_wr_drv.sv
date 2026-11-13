`ifndef MST_WR_DRV_SV
`define MST_WR_DRV_SV

class mst_wr_drv extends uvm_driver #(mst_wr_item);
    `uvm_component_utils("mst_wr_drv")

    axi_if vif;
    
    fucntion new (string name = "mst_wr_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);
    endfunction

    virtual task run_phase ();
    
    endtask

endclass

`endif
