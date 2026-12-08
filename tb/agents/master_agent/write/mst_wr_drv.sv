`ifndef MST_WR_DRV_SV
`define MST_WR_DRV_SV

class mst_wr_drv extends uvm_driver #(mst_wr_item);
    `uvm_component_utils(mst_wr_drv)

    protected virtual axi_if vif;
    xbar_cfg cfg;
    int agent_id;

    protected mst_wr_item aw_q [$];
    protected mst_wr_item w_q [$];
    protected mst_wr_item b_pending [bit [S_ID_WIDTH-1:0]][$];

    protected int unsigned outstanding_cnt;
    
    function new (string name = "mst_wr_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF", "virtual axi_if not found")
        end
        if (!uvm_config_db #(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
        if (!uvm_config_db#(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end

        outstanding_cnt = 0;
    endfunction

    virtual task run_phase (uvm_phase phase);
        vif.mst_drv_cb.s_axi_awvalid <= 1'b0;
        vif.mst_drv_cb.s_axi_wvalid  <= 1'b0;
        vif.mst_drv_cb.s_axi_bready  <= 1'b0;
        wait (!vif.rst);

        fork
            forever begin
                get_item();
            end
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
    
    task get_item ();
        mst_wr_item item;
        seq_item_port.get_next_item(req);
        $cast(item, req);

        wait (outstanding_cnt < MAX_WR_OUTSTANDING);

        aw_q.push_back(item);
        w_q.push_back(item);
        b_pending[item.awid].push_back(item);

        outstanding_cnt++;

        seq_item_port.item_done();
        @(vif.mst_drv_cb);
    endtask

    task aw_channel ();
        mst_wr_item aw_item;
        wait (aw_q.size()!=0);

        aw_item = aw_q.pop_front();

        repeat (aw_item.awdelay) @(vif.mst_drv_cb);
        vif.mst_drv_cb.s_axi_awid    <= aw_item.awid;
        vif.mst_drv_cb.s_axi_awaddr  <= aw_item.awaddr;
        vif.mst_drv_cb.s_axi_awlen   <= aw_item.awlen;
        vif.mst_drv_cb.s_axi_awsize  <= aw_item.awsize;
        vif.mst_drv_cb.s_axi_awburst <= aw_item.awburst;
        vif.mst_drv_cb.s_axi_awcache <= aw_item.awcache;
        vif.mst_drv_cb.s_axi_awprot  <= aw_item.awprot;
        vif.mst_drv_cb.s_axi_awqos   <= aw_item.awqos;
        vif.mst_drv_cb.s_axi_awuser  <= aw_item.awuser;
        vif.mst_drv_cb.s_axi_awlock  <= aw_item.awlock;

        vif.mst_drv_cb.s_axi_awvalid <= 1'b1;
        do begin
            @(vif.mst_drv_cb);
        end while (vif.mst_drv_cb.s_axi_awready !== 1'b1);

        if (aw_q.size() > 0 && aw_q[0].awdelay == 0) begin
            vif.mst_drv_cb.s_axi_awvalid <= 1'b1;
        end
        else begin
            vif.mst_drv_cb.s_axi_awvalid <= 1'b0;  
        end
    endtask

    task w_channel ();
        mst_wr_item w_item;
        int i;
        wait (w_q.size()!=0);

        w_item = w_q.pop_front();

        for (i = 0; i < w_item.awlen+1; i++) begin
            if (w_item.wdelay[i] > 0) begin
                vif.mst_drv_cb.s_axi_wvalid <= 1'b0;
                repeat (w_item.wdelay[i]) @(vif.mst_drv_cb);
            end
            

            vif.mst_drv_cb.s_axi_wstrb  <= w_item.wstrb[i];
            vif.mst_drv_cb.s_axi_wuser  <= w_item.wuser[i];
            vif.mst_drv_cb.s_axi_wdata  <= w_item.wdata[i];
            vif.mst_drv_cb.s_axi_wlast  <= (i == w_item.awlen);
            vif.mst_drv_cb.s_axi_wvalid <= 1'b1;
            do begin
                @(vif.mst_drv_cb);
            end while (vif.mst_drv_cb.s_axi_wready !== 1'b1);   
        end

        if (w_q.size() > 0 && w_q[0].wdelay[0] == 0) begin
            vif.mst_drv_cb.s_axi_wvalid <= 1'b1;
        end
        else begin
            vif.mst_drv_cb.s_axi_wvalid <= 1'b0;
        end

        vif.mst_drv_cb.s_axi_wlast <= 1'b0; 
    endtask

    task b_channel ();
        bit [S_ID_WIDTH-1:0] bid;
        mst_wr_item b_item;
        bready_mode_e mode;

        mode = cfg.mst_bready_mode[agent_id];
        if (mode == B_RAND) begin
            mode = ($urandom_range(0,1) == 0) ? B_PROACTIVE:B_REACTIVE;
        end
        vif.mst_drv_cb.s_axi_bready <= (mode == B_PROACTIVE) ? 1'b1:1'b0;

        do begin
            @(vif.mst_drv_cb);
        end while (vif.mst_drv_cb.s_axi_bvalid !== 1'b1);  
        
        bid = vif.mst_drv_cb.s_axi_bid;
        if (b_pending.exists(bid)) begin
            b_item = b_pending[bid].pop_front();
            
            if (mode == B_REACTIVE) begin
                repeat (b_item.bdelay) @(vif.mst_drv_cb);

                vif.mst_drv_cb.s_axi_bready <= 1'b1;
                @(vif.mst_drv_cb);
            end 
            
            b_item.bresp = vif.mst_drv_cb.s_axi_bresp;
            b_item.buser = vif.mst_drv_cb.s_axi_buser;

            if (b_pending[bid].size == 0) begin
                b_pending.delete(bid);
            end
            
            outstanding_cnt--;
            seq_item_port.put_response(b_item);
        end
        else begin
            `uvm_error("BUS", "bid nonexistant in b_pending")
            vif.mst_drv_cb.s_axi_bready <= 1'b0;
        end
    endtask

endclass

`endif
