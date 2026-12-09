`ifndef WR_COMPARATOR_SV
`define WR_COMPARATOR_SV

class wr_comparator extends uvm_component;
    `uvm_component_utils(wr_comparator)

    uvm_tlm_analysis_fifo #(mst_wr_item) act_mst, exp_mst;
    uvm_tlm_analysis_fifo #(slv_wr_item) act_slv, exp_slv;

    function new (string name = "wr_comparator", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        act_mst = new("act_mst", this);
        act_slv = new("act_slv", this);
        exp_mst = new("exp_mst", this);
        exp_slv = new("exp_slv", this);
    endfunction

    virtual task run_phase (uvm_phase phase);

    endtask

endclass

`endif
