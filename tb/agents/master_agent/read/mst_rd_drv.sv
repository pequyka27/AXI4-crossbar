`ifndef MST_RD_DRV_SV
`define MST_RD_DRV_SV

class mst_rd_drv extends uvm_driver #(mst_rd_item);
    `uvm_component_utils(mst_rd_drv)

    int agent_id;
    virtual axi_if vif;


    function new (string name = "mst_rd_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end
        if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF", "virtual axi_if not found")
        end
    endfunction

    virtual task run_phase (uvm_phase phase);

    endtask

endclass

`endif