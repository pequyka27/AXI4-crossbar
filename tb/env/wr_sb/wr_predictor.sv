`ifndef WR_PREDICTOR_SV
`define WR_PREDICTOR_SV

`uvm_analysis_imp_decl(_mst)
`uvm_analysis_imp_decl(_slv)

class wr_predictor extends uvm_component;
    `uvm_component_utils(wr_predictor)

    uvm_analysis_imp_mst #(mst_wr_item, wr_predictor) mst_in;
    uvm_analysis_imp_slv #(slv_wr_item, wr_predictor) slv_in;

    uvm_analysis_port #(mst_wr_item) act_mst;
    uvm_analysis_port #(slv_wr_item) act_slv;
    uvm_analysis_port #(mst_wr_item) exp_mst;
    uvm_analysis_port #(slv_wr_item) exp_slv;

    function new (string name = "wr_predictor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        mst_in  = new("mst_in", this);
        slv_in  = new("slv_in", this);

        act_mst = new("act_mst", this);
        act_slv = new("act_slv", this);
        exp_mst = new("exp_mst", this);
        exp_slv = new("exp_slv", this);
    endfunction

    function void write_mst (mst_wr_item item);
        act_mst.write(item);
    endfunction

    function void write_slv (slv_wr_item item);
        act_slv.write(item);
    endfunction

endclass

`endif
