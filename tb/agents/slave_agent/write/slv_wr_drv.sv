`ifndef SLV_WR_DRV_SV
`define SLV_WR_DRV_SV

class slv_wr_drv extends uvm_driver #(slv_wr_item);
    `uvm_component_utils(slv_wr_drv)

    protected virtual axi_if vif;
    protected xbar_cfg cfg;
    protected int agent_id;
    protected slv_mem mem;

    protected slv_wr_item aw_q [$];
    protected slv_wr_item w_q [$];
    protected slv_wr_item b_pending[bit [M_ID_WIDTH-1:0]][$];
    protected int unsigned b_cnt;


    function new (string name = "slv_wr_drv", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual axi_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("VIF", "virtual axi_if not found")
        end
        if (!uvm_config_db#(xbar_cfg)::get(this, "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
        if (!uvm_config_db#(int)::get(this, "", "agent_id", agent_id)) begin
            `uvm_fatal("CFG", "agent_id not found")
        end
        if (!uvm_config_db#(slv_mem)::get(this, "", "mem", mem)) begin
            `uvm_fatal("VIF", "slv_mem not found")
        end

        b_cnt = 0;
    endfunction

    virtual task run_phase (uvm_phase phase);
        vif.slv_drv_cb.m_axi_awready <= 1'b0;
        vif.slv_drv_cb.m_axi_wready  <= 1'b0;
        vif.slv_drv_cb.m_axi_bid     <= '0;
        vif.slv_drv_cb.m_axi_bresp   <= 2'b00;
        vif.slv_drv_cb.m_axi_buser   <= '0;
        vif.slv_drv_cb.m_axi_bvalid  <= 1'b0;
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
            forever begin
                process_write();
            end
        join
    endtask

    task aw_channel ();
        slv_wr_item aw_item;

        if (aw_q.size() >= MAX_WR_OUTSTANDING) begin
            vif.slv_drv_cb.m_axi_awready <= 1'b0;
            wait (aw_q.size() < MAX_WR_OUTSTANDING);
        end
        vif.slv_drv_cb.m_axi_awready <= 1'b1;

        do begin
            @(vif.slv_drv_cb);
        end while (vif.slv_drv_cb.m_axi_awvalid !== 1'b1 ||
                   vif.slv_drv_cb.m_axi_awready !== 1'b1);
        aw_item = slv_wr_item::type_id::create("aw_item");

        aw_item.awid     = vif.slv_drv_cb.m_axi_awid;
        aw_item.awaddr   = vif.slv_drv_cb.m_axi_awaddr;
        aw_item.awlen    = vif.slv_drv_cb.m_axi_awlen;
        aw_item.awsize   = vif.slv_drv_cb.m_axi_awsize;  
        aw_item.awburst  = vif.slv_drv_cb.m_axi_awburst; 
        aw_item.awcache  = vif.slv_drv_cb.m_axi_awcache;
        aw_item.awprot   = vif.slv_drv_cb.m_axi_awprot;
        aw_item.awqos    = vif.slv_drv_cb.m_axi_awqos;
        aw_item.awuser   = vif.slv_drv_cb.m_axi_awuser;  
        aw_item.awregion = vif.slv_drv_cb.m_axi_awregion;  
        aw_item.awlock   = vif.slv_drv_cb.m_axi_awlock;

        aw_q.push_back(aw_item);
    endtask

    task w_channel ();
        slv_wr_item w_item;
        int i;
        logic [ DATA_WIDTH-1:0] wdata_q  [$];
        logic [ STRB_WIDTH-1:0] wstrb_q  [$];
        logic [WUSER_WIDTH-1:0] wuser_q  [$];

        vif.slv_drv_cb.m_axi_wready <= 1'b1;
        do begin
            @(vif.slv_drv_cb);
            
            if (vif.slv_drv_cb.m_axi_wvalid && vif.slv_drv_cb.m_axi_wready) begin
                wdata_q.push_back(vif.slv_drv_cb.m_axi_wdata);
                wstrb_q.push_back(vif.slv_drv_cb.m_axi_wstrb);
                wuser_q.push_back(vif.slv_drv_cb.m_axi_wuser);
            end
        end while (vif.slv_drv_cb.m_axi_wlast  !== 1'b1 ||
                   vif.slv_drv_cb.m_axi_wvalid !== 1'b1 || 
                   vif.slv_drv_cb.m_axi_wready !== 1'b1);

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
    endtask

    task process_write ();
        slv_wr_item aw_item, w_item, b_item;
        bit [ADDR_WIDTH-1:0] start_aligned;
        bit [ADDR_WIDTH-1:0] lower_bound;
        int unsigned num_bytes;
        int unsigned total_bytes;

        wait (aw_q.size() > 0 && w_q.size() > 0);
        b_item = slv_wr_item::type_id::create("b_item");

        aw_item = aw_q.pop_front();
        w_item = w_q.pop_front();

        if (w_item.wdata.size() != aw_item.awlen+1) begin
            `uvm_error("DRV", "burst length mismatch between aw and w item")
        end

        start_aligned = (aw_item.awaddr >> aw_item.awsize) << aw_item.awsize;
        num_bytes = 1 << aw_item.awsize;
        total_bytes = (aw_item.awlen+1) * num_bytes;
        for (int i = 0; i<aw_item.awlen+1; i++) begin
            bit [ADDR_WIDTH-1:0] beat_addr;

            case (aw_item.awburst)
                BURST_FIXED: begin
                    beat_addr = aw_item.awaddr;
                end
                BURST_INCR: begin
                    beat_addr = (i==0) ? aw_item.awaddr : start_aligned + i*num_bytes;
                end
                BURST_WRAP: begin
                    lower_bound = ( aw_item.awaddr / total_bytes) * total_bytes;
                    beat_addr = aw_item.awaddr + i*num_bytes;

                    if (beat_addr >= lower_bound+total_bytes) begin
                        beat_addr = beat_addr-total_bytes;
                    end
                end
                default: begin
                    `uvm_error("BUS", "Illigal awburst = 2'b11")
                    beat_addr = aw_item.awaddr;
                end
            endcase
            if (!(beat_addr inside {[cfg.slv_base_addr[agent_id] : cfg.slv_high_addr[agent_id]]})) begin
                `uvm_error("SLV", "beat_addr not belong to this slave agent")
            end

            mem.write_word(beat_addr, w_item.wdata[i], w_item.wstrb[i]);    
        end

        b_item.bid   = aw_item.awid;
        b_item.bresp = 2'b00;
        b_item.buser = '0;

        b_pending[b_item.bid].push_back(b_item);
        b_cnt++;
    endtask

    task b_channel ();
        slv_wr_item b_item;
        bit [M_ID_WIDTH-1:0] id_list [$];
        bit [M_ID_WIDTH-1:0] id_pick;

        wait (b_cnt > 0);
        id_list.delete();

        foreach (b_pending[i]) id_list.push_back(i);
        
        id_pick = id_list[$urandom_range(0, id_list.size()-1)];
        b_item = b_pending[id_pick].pop_front();

        if (b_pending[id_pick].size == 0) begin
            b_pending.delete(id_pick);
        end
        b_cnt--;

        vif.slv_drv_cb.m_axi_bid    <= b_item.bid;
        vif.slv_drv_cb.m_axi_bresp  <= b_item.bresp;
        vif.slv_drv_cb.m_axi_buser  <= b_item.buser;
        vif.slv_drv_cb.m_axi_bvalid <= 1'b1;
         
        do begin
            @(vif.slv_drv_cb);
        end while (vif.slv_drv_cb.m_axi_bready !== 1'b1);
        if (b_cnt == 0) begin
            vif.slv_drv_cb.m_axi_bvalid <= 1'b0;
        end
    endtask

endclass

`endif
