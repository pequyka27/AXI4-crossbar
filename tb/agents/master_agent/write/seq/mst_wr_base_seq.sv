`ifndef MST_WR_BASE_SEQ_SV
`define MST_WR_BASE_SEQ_SV

class mst_wr_base_seq extends uvm_sequence #(mst_wr_item);
    `uvm_object_utils(mst_wr_base_seq)

    protected xbar_cfg cfg;

    rand int unsigned         num_item;
    rand id_mode_e            id_mode;
    rand bit [S_ID_WIDTH-1:0] min_id, max_id;
    rand addr_mode_e          addr_mode;
    rand int unsigned         target_slv;
    rand bit [ADDR_WIDTH-1:0] min_addr, max_addr;
    rand bit                  force_aligned;
    rand bit [7:0]            min_len, max_len;
    rand size_mode_e          size_mode;
    rand burst_mode_e         burst_mode;
    rand strb_mode_e          strb_mode;
    rand data_mode_e          data_mode;
    rand bit [DATA_WIDTH-1:0] fixed_data;
    rand skew_mode_e          skew_mode;
    rand int unsigned         max_skew;
    rand int unsigned         min_delay, max_delay;

    constraint c_default {
        num_item   inside {[1:100]};
        target_slv < M_COUNT;
        min_id     <= max_id;
        min_len    <= max_len;
        min_addr   <= max_addr;
        max_skew   inside {[1:10]};
        max_delay  inside {[min_delay:20]};

        soft num_item      == 10;
        soft id_mode       == ID_RAND;
        soft min_id        == 0;
        soft max_id        == 5;
        soft addr_mode     == ADDR_RAND_SLV;
        soft force_aligned == 1'b1;
        soft min_len       == 0;
        soft max_len       == 9;
        soft size_mode     == SIZE_RAND;
        soft burst_mode    == BURST_RAND;
        soft strb_mode     == STRB_NONZERO;
        soft data_mode     == DATA_RAND;
        soft skew_mode     == SKEW_RAND;
        soft max_skew      == 5;
        soft min_delay     == 0;
        soft max_delay     == 5;
    }
    
    protected bit [S_ID_WIDTH-1:0] cur_id;
    protected bit [DATA_WIDTH-1:0] cur_data;

    protected int unsigned send_cnt, rsp_cnt;
    protected bit          gen_done;
    protected event        seq_sync_ev;

    function new (string name = "mst_wr_base_seq");
        super.new(name);
    endfunction

    virtual task pre_start ();
        super.pre_start();

        set_response_queue_depth(32);

        if (!uvm_config_db#(xbar_cfg)::get(get_sequencer(), "", "cfg", cfg)) begin
            `uvm_fatal("CFG", "xbar_cfg not found")
        end
    endtask

    virtual task body();
        send_cnt = 0;
        gen_done = 0;

        cur_id = min_id;
        cur_data = fixed_data;
        
        fork
            begin
                generate_items();

                gen_done = 1;
                -> seq_sync_ev;
            end
            begin
                collect_responses();
            end
        join
    endtask

    task collect_responses ();
        mst_wr_item rsp;
        rsp_cnt = 0;

        while (!(gen_done && rsp_cnt==send_cnt)) begin
            if (rsp_cnt < send_cnt) begin
                get_response(rsp);
                rsp_cnt++;
            end
            else begin
                @(seq_sync_ev);
            end
        end        
    endtask

    virtual task generate_items ();
        repeat (num_item) begin
            send_one_item();
        end
    endtask

    task send_one_item ();
        mst_wr_item item;
        item = mst_wr_item::type_id::create("item");

        start_item(item);
        randomize_item(item);

        send_cnt++;
        -> seq_sync_ev;

        finish_item(item);
    endtask

    virtual function void randomize_item (mst_wr_item item);
        int unsigned slv_idx = (addr_mode == ADDR_TARGET_SLV) ? target_slv : $urandom_range(0, M_COUNT - 1);
        bit [ADDR_WIDTH-1:0] slv_lo = cfg.slv_base_addr[slv_idx];
        bit [ADDR_WIDTH-1:0] slv_hi = cfg.slv_high_addr[slv_idx];
        bit [ADDR_WIDTH-1:0] decerr_lo = '0;

        foreach (cfg.slv_high_addr[i]) begin
            if (cfg.slv_high_addr[i] >= decerr_lo)
                decerr_lo = cfg.slv_high_addr[i] + 1'b1;
        end

        if (!item.randomize() with {
            //id
            if (id_mode == ID_POOL) {
                awid inside {[min_id : max_id]};
            } else if (id_mode == ID_INCR) {
                awid == cur_id;
            }
            //addr
            if (addr_mode == ADDR_TARGET_SLV || addr_mode == ADDR_RAND_SLV) {
                awaddr >= slv_lo;
                ({1'b0, awaddr} + ((awlen + 1) << awsize) - 1) <= {1'b0, slv_hi};
            } else if (addr_mode == ADDR_DECERR) {
                awaddr >= decerr_lo;
            } else {
                awaddr inside {[min_addr : max_addr]};
            }
            if (force_aligned) {
                (awaddr & ((1 << awsize) - 1)) == '0;
            }
            //len
            awlen inside {[min_len : max_len]};
            //size
            if (size_mode == SIZE_FULL) {
                awsize == $clog2(DATA_WIDTH/8);
            } else if (size_mode == SIZE_NARROW) {
                awsize < $clog2(DATA_WIDTH/8);
            }
            //burst
            if (burst_mode == BURST_FIXED) {
                awburst == 2'b00;
            } else if (burst_mode == BURST_INCR) {
                awburst == 2'b01;
            } else if (burst_mode == BURST_WRAP) {
                awburst == 2'b10;
            }
            //strb (foreach outside if to avoid Vivado xelab bug)
            foreach (wstrb[i]) {
                if (strb_mode == STRB_FULL)
                    wstrb[i] == {STRB_WIDTH{1'b1}};
                else if (strb_mode == STRB_NONZERO)
                    wstrb[i] != {STRB_WIDTH{1'b0}};
            }
            bdelay inside {[min_delay : max_delay]};
        })
        begin
            `uvm_fatal("RAND","Master write item randomization failed");
        end
            
        if (id_mode == ID_INCR) begin
            if (cur_id >= max_id)
                cur_id = min_id;
            else
                cur_id++;
        end

        if (skew_mode == SKEW_ALIGNED) begin
            item.awdelay   = $urandom_range(max_delay, min_delay);
            item.wdelay[0] = item.awdelay;
        end
        else if (skew_mode == SKEW_AW_FIRST) begin
            item.awdelay   = $urandom_range(max_delay, min_delay);
            item.wdelay[0] = $urandom_range(item.awdelay + max_skew, item.awdelay + 1);
        end
        else if (skew_mode == SKEW_W_FIRST) begin
            item.wdelay[0] = $urandom_range(max_delay, min_delay);
            item.awdelay   = $urandom_range(item.wdelay[0] + max_skew, item.wdelay[0] + 1);
        end
        else begin // SKEW_RAND
            item.awdelay  = $urandom_range(max_delay, min_delay);
            item.wdelay[0] = $urandom_range(max_delay, min_delay);
        end

        foreach (item.wdelay[i]) begin
            if (i > 0) begin
                item.wdelay[i] = $urandom_range(max_delay, min_delay);
            end
        end

        if (data_mode == DATA_INCR) begin
            foreach (item.wdata[i]) begin
                item.wdata[i] = cur_data;
                cur_data++;
            end
        end else if (data_mode == DATA_FIXED) begin
            foreach (item.wdata[i]) begin
                item.wdata[i] = fixed_data;
            end
        end
    endfunction

endclass

`endif
