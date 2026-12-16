`ifndef WR_COMPARATOR_SV
`define WR_COMPARATOR_SV

class wr_comparator extends uvm_component;
    `uvm_component_utils(wr_comparator)

    uvm_tlm_analysis_fifo #(mst_wr_item) act_mst, exp_mst;
    uvm_tlm_analysis_fifo #(slv_wr_item) act_slv, exp_slv;

    slv_wr_item exp_slv_q [bit [M_ID_WIDTH-1:0]][$];
    slv_wr_item act_slv_q [bit [M_ID_WIDTH-1:0]][$];
    mst_wr_item exp_mst_q [bit [M_ID_WIDTH-1:0]][$];
    mst_wr_item act_mst_q [bit [M_ID_WIDTH-1:0]][$];

    int unsigned slv_match_cnt, mst_match_cnt, slv_err_cnt, mst_err_cnt;
    bit is_leftover;

    function new (string name = "wr_comparator", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        act_mst = new("act_mst", this);
        act_slv = new("act_slv", this);
        exp_mst = new("exp_mst", this);
        exp_slv = new("exp_slv", this);

        slv_match_cnt = 0;
        slv_err_cnt   = 0;
        mst_match_cnt = 0;
        mst_err_cnt   = 0;
        is_leftover   = 1'b1;
    endfunction

    virtual task run_phase (uvm_phase phase);
        fork
            forever begin : act_slv_get
                slv_wr_item item;
                act_slv.get(item);
                act_slv_q[item.awid].push_back(item);
                _match_slv(item.awid);
            end
            forever begin : exp_slv_get
                slv_wr_item item;
                exp_slv.get(item);
                exp_slv_q[item.awid].push_back(item);
                _match_slv(item.awid);
            end
            forever begin : exp_mst_get
                mst_wr_item item;
                bit [M_ID_WIDTH-1:0] key;
                exp_mst.get(item);
                key = {item.mst_id[(M_ID_WIDTH-S_ID_WIDTH)-1:0], item.bid};

                exp_mst_q[key].push_back(item);
                _match_mst(key);
            end
            forever begin : act_mst_get
                mst_wr_item item;
                bit [M_ID_WIDTH-1:0] key;
                act_mst.get(item);
                key = {item.mst_id[(M_ID_WIDTH-S_ID_WIDTH)-1:0], item.bid};

                act_mst_q[key].push_back(item);
                _match_mst(key);
            end
        join
    endtask

    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        
        if (!(exp_slv_q.size() == 0 &&
            act_slv_q.size() == 0 &&
            exp_mst_q.size() == 0 &&
            act_mst_q.size() == 0 &&
            exp_slv.is_empty() &&
            act_slv.is_empty() &&
            exp_mst.is_empty() &&
            act_mst.is_empty()))
            begin
                `uvm_error("LEFTOVER", $sformatf("FIFO has leftover item."))
                is_leftover = 1'b1;
            end
            else begin
                is_leftover = 1'b0;
            end 

    endfunction

    function void _match_slv (bit [M_ID_WIDTH-1:0] id);
        slv_wr_item exp, act;

        if (exp_slv_q.exists(id) && exp_slv_q[id].size > 0 &&
            act_slv_q.exists(id) && act_slv_q[id].size > 0) begin
            
            exp = exp_slv_q[id].pop_front();
            if (exp_slv_q[id].size == 0) exp_slv_q.delete(id);

            act = act_slv_q[id].pop_front();
            if (act_slv_q[id].size == 0) act_slv_q.delete(id);
    
            if (exp.slv_id   === act.slv_id &&
                  exp.awid     === act.awid   &&
                  exp.awaddr   === act.awaddr &&
                  exp.awlen    === act.awlen &&
                  exp.awsize   === act.awsize &&
                  exp.awburst  === act.awburst &&
                  exp.awcache  === act.awcache &&
                  exp.awprot   === act.awprot &&
                  exp.awqos    === act.awqos &&
                  exp.awuser   === act.awuser &&
                  exp.awlock   === act.awlock &&
                  exp.awregion === act.awregion &&
                  exp.wdata.size() === act.wdata.size() &&
                  exp.wstrb.size() === act.wstrb.size() &&
                  exp.wuser.size() === act.wuser.size())
                begin
                    for (int i = 0; i < exp.wdata.size(); i++) begin
                        if (!(exp.wdata[i] === act.wdata[i] &&
                              exp.wstrb[i] === act.wstrb[i] &&
                              exp.wuser[i] === act.wuser[i]))
                            begin
                                slv_err_cnt++;
                                `uvm_error("MISMATCH", $sformatf("slave write mismatch!\nEXP: %s\nACT: %s", exp.sprint(), act.sprint()))
                                return;
                            end
                    end
                    slv_match_cnt++;
                end
            else begin
                slv_err_cnt++;    
                `uvm_error("MISMATCH", $sformatf("slave write mismatch!\nEXP: %s\nACT: %s", exp.sprint(), act.sprint()))
            end
        end
    endfunction

    function void _match_mst (bit [M_ID_WIDTH-1:0] id);
        mst_wr_item exp, act;
        
        if (exp_mst_q.exists(id) && exp_mst_q[id].size > 0 &&
            act_mst_q.exists(id) && act_mst_q[id].size > 0) begin
            
            exp = exp_mst_q[id].pop_front();
            if (exp_mst_q[id].size == 0) exp_mst_q.delete(id);

            act = act_mst_q[id].pop_front();
            if (act_mst_q[id].size == 0) act_mst_q.delete(id);
    
            if (!(exp.mst_id === act.mst_id &&
                  exp.bid    === act.bid &&
                  exp.bresp  === act.bresp &&
                  exp.buser  === act.buser)) begin
                mst_err_cnt++;
                `uvm_error("MISMATCH", $sformatf("master write mismatch!\nEXP: %s\nACT: %s", exp.sprint(), act.sprint()))
            end
            else begin
                mst_match_cnt++;    
            end
        end
    endfunction

endclass

`endif
