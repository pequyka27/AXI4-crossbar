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

    xbar_cfg cfg;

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

        if (!uvm_config_db#(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
    endfunction

    function void write_mst (mst_wr_item item);
        slv_wr_item exp_s;
        mst_wr_item exp_m;

        int target_id = -1;
        for (int i = 0; i < M_COUNT; i++) begin
            if (item.awaddr inside {[cfg.slv_base_addr[i]: cfg.slv_high_addr[i]]}) begin
                target_id = i;
                break;
            end
        end

        if (target_id >= 0) begin
            exp_s = slv_wr_item::type_id::create("exp_s");
            exp_s.slv_id = target_id;

            exp_s.awid     = {item.mst_id[(M_ID_WIDTH-S_ID_WIDTH)-1:0], item.awid};
            exp_s.awaddr   = item.awaddr;                 
            exp_s.awlen    = item.awlen;                  
            exp_s.awsize   = item.awsize;                 
            exp_s.awburst  = item.awburst;                
            exp_s.awcache  = item.awcache;                
            exp_s.awprot   = item.awprot;                 
            exp_s.awqos    = item.awqos;         
            exp_s.awregion = '0;         
            exp_s.awuser   = '0;
            exp_s.awlock   = item.awlock;  

            exp_s.wdata    = item.wdata;                  
            exp_s.wstrb    = item.wstrb;    
            exp_s.wuser    = new[item.wdata.size()];        
            foreach (exp_s.wuser[i]) exp_s.wuser[i] = '0;        
            exp_s.wlast    = 1'b1;    
            
            exp_slv.write(exp_s);
        end
        else begin
            exp_m = mst_wr_item::type_id::create("exp_m");

            exp_m.mst_id = item.mst_id;
            exp_m.bid    = item.awid;
            exp_m.bresp  = 2'b11;
            exp_m.buser  = '0;

            exp_mst.write(exp_m);
        end

        act_mst.write(item);
    endfunction

    function void write_slv (slv_wr_item item);
        mst_wr_item exp_m;
        exp_m = mst_wr_item::type_id::create("exp_m");

        exp_m.mst_id = item.bid[M_ID_WIDTH-1:S_ID_WIDTH];
        exp_m.bid    = item.bid[S_ID_WIDTH-1:0];
        exp_m.bresp  = item.bresp;
        exp_m.buser  = '0;

        exp_mst.write(exp_m);
        act_slv.write(item);
    endfunction

endclass

`endif
