`ifndef MST_AGENT_SV
`define MST_AGENT_SV

class mst_agent extends uvm_agent;
    `uvm_component_utils(mst_agent)

    uvm_analysis_port #(mst_rd_item) rd_out;
    uvm_analysis_port #(mst_wr_item) wr_out;

    protected xbar_cfg cfg;
    protected int agent_id;

    mst_rd_sqr rd_sqr;
    mst_rd_drv rd_drv;
    mst_rd_mon rd_mon;

    mst_wr_sqr wr_sqr;
    mst_wr_drv wr_drv;
    mst_wr_mon wr_mon;

    function new (string name = "mst_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
        if (!uvm_config_db#(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end

        uvm_config_db#(xbar_cfg)::set(this, "*", "cfg", cfg);
        uvm_config_db#(int)::set(this, "*", "agent_id", agent_id);

        rd_out = new("rd_out", this);
        wr_out = new("wr_out", this);

        rd_mon = mst_rd_mon::type_id::create("rd_mon", this);
        wr_mon = mst_wr_mon::type_id::create("wr_mon", this);

        if (cfg.is_active_mst[agent_id] == UVM_ACTIVE) begin
            rd_drv = mst_rd_drv::type_id::create("rd_drv", this);
            rd_sqr = mst_rd_sqr::type_id::create("rd_sqr", this);
            wr_drv = mst_wr_drv::type_id::create("wr_drv", this);
            wr_sqr = mst_wr_sqr::type_id::create("wr_sqr", this);           
        end
    endfunction

    virtual function void connect_phase (uvm_phase phase);
        super.connect_phase(phase);

        rd_mon.port.connect(rd_out);
        wr_mon.port.connect(wr_out);

        if (cfg.is_active_mst[agent_id] == UVM_ACTIVE) begin
            rd_drv.seq_item_port.connect(rd_sqr.seq_item_export);
            wr_drv.seq_item_port.connect(wr_sqr.seq_item_export);
        end
    endfunction

endclass

`endif
