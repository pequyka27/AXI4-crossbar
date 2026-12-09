`ifndef WR_SCOREBOARD_SV
`define WR_SCOREBOARD_SV

class wr_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(wr_scoreboard)

    uvm_analysis_export #(mst_wr_item) mst_in;
    uvm_analysis_export #(slv_wr_item) slv_in;

    wr_predictor  predictor;
    wr_comparator comparator;

    function new (string name = "wr_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        mst_in     = new("mst_in", this);
        slv_in     = new("slv_in", this);

        predictor  = wr_predictor::type_id::create("predictor", this);
        comparator = wr_comparator::type_id::create("comparator", this);
    endfunction

    virtual function void connect_phase (uvm_phase phase);
        super.connect_phase(phase);
        // get item from agents' monitor into predictor
        mst_in.connect(predictor.mst_in);
        slv_in.connect(predictor.slv_in);
        // forward actual items from predictor to comparator
        predictor.act_mst.connect(comparator.act_mst.analysis_export);
        predictor.act_slv.connect(comparator.act_slv.analysis_export);
        // push expected values from predictor to comparator
        predictor.exp_mst.connect(comparator.exp_mst.analysis_export);
        predictor.exp_slv.connect(comparator.exp_slv.analysis_export);
    endfunction

    virtual function void check_phase (uvm_phase phase);
        super.check_phase(phase);
    endfunction

    virtual function void report_phase (uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("TEST", "Reached report phase", UVM_MEDIUM)
    endfunction

endclass

`endif
