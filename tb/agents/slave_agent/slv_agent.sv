`ifndef SLV_AGENT_SV
`define SLV_AGENT_SV

class slv_agent extends uvm_agent;
    `uvm_component_utils(slv_agent)

    protected int agent_id;
    protected xbar_cfg cfg;

    uvm_analysis_port #(slv_rd_item) rd_out;
    uvm_analysis_port #(slv_wr_item) wr_out;

    slv_mem mem;
    slv_rd_drv rd_drv;
    slv_rd_mon rd_mon;
    slv_wr_drv wr_drv;
    slv_wr_mon wr_mon;

    function new (string name = "slv_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
        if (!uvm_config_db #(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end

        uvm_config_db #(xbar_cfg)::set(this, "*", "cfg", cfg);
        uvm_config_db #(int)::set(this, "*", "agent_id", agent_id);

        rd_out = new("rd_out", this);
        wr_out = new("wr_out", this);

        rd_mon = slv_rd_mon::type_id::create("rd_mon", this);
        wr_mon = slv_wr_mon::type_id::create("wr_mon", this);

        if (cfg.is_active_slv[agent_id] == UVM_ACTIVE) begin
            mem = slv_mem::type_id::create("mem");
            uvm_config_db #(slv_mem)::set(this, "*", "mem", mem);  

            rd_drv = slv_rd_drv::type_id::create("rd_drv", this);
            wr_drv = slv_wr_drv::type_id::create("wr_drv", this);         
        end
    endfunction

    virtual function void connect_phase (uvm_phase phase);
        super.connect_phase(phase);

        rd_mon.port.connect(rd_out);
        wr_mon.port.connect(wr_out);

    endfunction

endclass

`endif
