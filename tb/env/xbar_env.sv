`ifndef XBAR_ENV_SV
`define XBAR_ENV_SV

class xbar_env extends uvm_env;
    `uvm_component_utils(xbar_env)

    protected xbar_cfg cfg;

    mst_agent mst [S_COUNT];
    slv_agent slv [M_COUNT];
    
    xbar_vsqr vsqr;

    // rd_scoreboard rd_sb;
    wr_scoreboard wr_sb;

    function new (string name = "xbar_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end

        uvm_config_db #(xbar_cfg)::set(this, "*", "cfg", cfg);

        for (int i = 0; i < S_COUNT; i++) begin
            string agent_name = $sformatf("mst_%0d", i);
            mst[i] = mst_agent::type_id::create(agent_name, this);
            
            uvm_config_db #(int)::set(this, agent_name, "agent_id", i);
        end
        for (int i = 0; i < M_COUNT; i++) begin
            string agent_name = $sformatf("slv_%0d", i);
            slv[i] = slv_agent::type_id::create(agent_name, this);
            
            uvm_config_db #(int)::set(this, agent_name, "agent_id", i);
        end

        vsqr  = xbar_vsqr::type_id::create("vsqr", this);
        wr_sb = wr_scoreboard::type_id::create("wr_sb", this);
    endfunction

    virtual function void connect_phase (uvm_phase phase);
        super.connect_phase(phase);

        
        for (int i = 0; i < S_COUNT; i++) begin
            if (cfg.is_active_mst[i] == UVM_ACTIVE) begin
                vsqr.rd_sqr[i] = mst[i].rd_sqr;
                vsqr.wr_sqr[i] = mst[i].wr_sqr;
            end
            // mst[i].rd_out.connect(rd_sb.mst_in);
            mst[i].wr_out.connect(wr_sb.mst_in);
        end
        for (int i = 0; i < M_COUNT; i++) begin
            // slv[i].rd_out.connect(rd_sb.slv_in);
            slv[i].wr_out.connect(wr_sb.slv_in);
        end
    endfunction

endclass

`endif
