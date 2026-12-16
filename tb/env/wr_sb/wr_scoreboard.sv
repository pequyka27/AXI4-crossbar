`ifndef WR_SCOREBOARD_SV
`define WR_SCOREBOARD_SV

class wr_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(wr_scoreboard)

    uvm_analysis_export #(mst_wr_item) mst_in;
    uvm_analysis_export #(slv_wr_item) slv_in;

    wr_predictor  predictor;
    wr_comparator comparator;

    int unsigned slv_match_cnt, mst_match_cnt, slv_err_cnt, mst_err_cnt;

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

     virtual function void report_phase (uvm_phase phase);
        super.report_phase(phase);

        slv_match_cnt = comparator.slv_match_cnt;
        slv_err_cnt   = comparator.slv_err_cnt;
        mst_match_cnt = comparator.mst_match_cnt;
        mst_err_cnt   = comparator.mst_err_cnt;

        `uvm_info("SCOREBOARD", "==================================================", UVM_NONE)
        `uvm_info("SCOREBOARD", "             SCOREBOARD WRITE REPORT              ", UVM_NONE)
        `uvm_info("SCOREBOARD", "==================================================", UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("    TOTAL MATCH     : %0d", slv_match_cnt+mst_match_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("    TOTAL ERROR     : %0d", slv_err_cnt+mst_err_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("     SLV MATCH      : %0d", slv_match_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("     SLV ERROR      : %0d", slv_err_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("     MST MATCH      : %0d", mst_match_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", $sformatf("     MST ERROR      : %0d", mst_err_cnt), UVM_NONE)
        `uvm_info("SCOREBOARD", "--------------------------------------------------", UVM_NONE)
        if (comparator.slv_err_cnt == 0 &&
              comparator.mst_err_cnt == 0 && 
              comparator.is_leftover === 1'b0)
            begin
                `uvm_info("SCOREBOARD", "  >>> STATUS: [TEST PASSED] ALL DATA MATCHED! <<< ", UVM_NONE)
            end 
        else begin
            `uvm_error("SCOREBOARD", "  >>> STATUS: [TEST FAILED] SIMULATION HAS ERRORS! <<<")
        end
        `uvm_info("SCOREBOARD", "==================================================", UVM_NONE)
    endfunction

endclass

`endif
