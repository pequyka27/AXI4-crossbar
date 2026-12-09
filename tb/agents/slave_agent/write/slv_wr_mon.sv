`ifndef SLV_WR_MON_SV
`define SLV_WR_MON_SV

class slv_wr_mon extends uvm_monitor;
    `uvm_component_utils(slv_wr_mon)

    uvm_analysis_port #(slv_wr_item) port;

    protected virtual axi_if vif;
    protected xbar_cfg cfg;
    protected int agent_id;

    protected slv_wr_item aw_q [$];
    protected slv_wr_item w_q [$];
    protected slv_wr_item b_pending [bit [M_ID_WIDTH-1:0]][$];

    function new (string name = "slv_wr_mon", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        port = new("port", this);

        if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF", "virtual axi_if not found")
        end
        if (!uvm_config_db #(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
        if (!uvm_config_db#(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end
    endfunction

    virtual task run_phase (uvm_phase phase);
        wait (!vif.rst);
        fork
            forever begin
                aw_channel();
            end
            forever begin
                w_channel();
            end
            forever begin
                b_channel();
            end
        join
    endtask

    task aw_channel ();
        slv_wr_item aw_item;

        do begin
            @(vif.slv_mon_cb);
        end while (vif.slv_mon_cb.m_axi_awready !== 1'b1 || 
                   vif.slv_mon_cb.m_axi_awvalid !== 1'b1);

        aw_item = slv_wr_item::type_id::create("aw_item");

        aw_item.awid     = vif.slv_mon_cb.m_axi_awid;
        aw_item.awaddr   = vif.slv_mon_cb.m_axi_awaddr;
        aw_item.awlen    = vif.slv_mon_cb.m_axi_awlen;
        aw_item.awsize   = vif.slv_mon_cb.m_axi_awsize;
        aw_item.awburst  = vif.slv_mon_cb.m_axi_awburst;
        aw_item.awcache  = vif.slv_mon_cb.m_axi_awcache;
        aw_item.awprot   = vif.slv_mon_cb.m_axi_awprot;
        aw_item.awqos    = vif.slv_mon_cb.m_axi_awqos;
        aw_item.awuser   = vif.slv_mon_cb.m_axi_awuser;
        aw_item.awlock   = vif.slv_mon_cb.m_axi_awlock;
        aw_item.awregion = vif.slv_mon_cb.m_axi_awregion;

        aw_q.push_back(aw_item);
        match_item();
    endtask

    task w_channel ();
        slv_wr_item w_item;
        logic [ DATA_WIDTH-1:0] wdata_q  [$];
        logic [ STRB_WIDTH-1:0] wstrb_q  [$];
        logic [WUSER_WIDTH-1:0] wuser_q  [$];

        do begin
            @(vif.slv_mon_cb);
            
            if (vif.slv_mon_cb.m_axi_wready && vif.slv_mon_cb.m_axi_wvalid) begin
                wdata_q.push_back(vif.slv_mon_cb.m_axi_wdata);
                wstrb_q.push_back(vif.slv_mon_cb.m_axi_wstrb);
                wuser_q.push_back(vif.slv_mon_cb.m_axi_wuser);
            end
        end while (vif.slv_mon_cb.m_axi_wlast  !== 1'b1 ||
                   vif.slv_mon_cb.m_axi_wready !== 1'b1 ||
                   vif.slv_mon_cb.m_axi_wvalid !== 1'b1);

        w_item = slv_wr_item::type_id::create("w_item");
        w_item.wdata = new[wdata_q.size()];
        w_item.wstrb = new[wstrb_q.size()];
        w_item.wuser = new[wuser_q.size()];

        foreach (w_item.wdata[i]) begin
            w_item.wdata[i] = wdata_q[i];
            w_item.wstrb[i] = wstrb_q[i];
            w_item.wuser[i] = wuser_q[i];
        end

        w_q.push_back(w_item);
        match_item();
    endtask

    task b_channel ();
        bit [M_ID_WIDTH-1:0] bid;
        slv_wr_item item;

        do begin
            @(vif.slv_mon_cb);
        end while (vif.slv_mon_cb.m_axi_bvalid !== 1'b1 ||
                   vif.slv_mon_cb.m_axi_bready !== 1'b1);
        bid = vif.slv_mon_cb.m_axi_bid;

        if (b_pending.exists(bid) && b_pending[bid].size() > 0) begin
            item = b_pending[bid].pop_front();
            if (b_pending[bid].size() == 0) begin
                b_pending.delete(bid);
            end

            item.bid   = bid;
            item.bresp  = vif.slv_mon_cb.m_axi_bresp;
            item.buser  = vif.slv_mon_cb.m_axi_buser;

            item.slv_id = agent_id;
            port.write(item);
        end 
        else begin
            `uvm_error("BUS", "bid nonexistant in b_pending")
        end
    endtask

    function void match_item ();
        slv_wr_item aw_item;
        slv_wr_item w_item;
        if (aw_q.size() > 0 && w_q.size() > 0) begin
            aw_item = aw_q.pop_front();
            w_item  = w_q.pop_front();

            if (w_item.wdata.size() != aw_item.awlen+1) begin
                `uvm_error("MON", "burst length mismatch between aw and w item")
            end

            aw_item.wdata = w_item.wdata;
            aw_item.wstrb = w_item.wstrb;
            aw_item.wuser = w_item.wuser;
            aw_item.wlast = 1'b1;

            b_pending[aw_item.awid].push_back(aw_item);
        end
    endfunction

endclass

`endif
