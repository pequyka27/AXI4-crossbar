`ifndef MST_WR_MON_SV
`define MST_WR_MON_SV

class mst_wr_mon extends uvm_monitor;
    `uvm_component_utils(mst_wr_mon)

    uvm_analysis_port #(mst_wr_item) port;

    protected int agent_id;
    protected virtual axi_if vif;

    function new (string name = "mst_wr_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        port = new("port", this);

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
