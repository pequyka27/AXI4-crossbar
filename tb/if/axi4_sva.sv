`ifndef AXI4_SVA_SV
`define AXI4_SVA_SV

module axi4_sva #(
    parameter bit ENABLE_WR    = 1'b1,
    parameter bit ENABLE_RD    = 1'b1,
    parameter int DATA_WIDTH   = 32,
    parameter int ADDR_WIDTH   = 32,
    parameter int STRB_WIDTH   = (DATA_WIDTH / 8),
    parameter int ID_WIDTH     = 8,
    parameter int AWUSER_WIDTH = 1,
    parameter int WUSER_WIDTH  = 1,
    parameter int BUSER_WIDTH  = 1,
    parameter int ARUSER_WIDTH = 1,
    parameter int RUSER_WIDTH  = 1
) (
    input logic                    clk,
    input logic                    rst,

    // AW channel
    input logic [    ID_WIDTH-1:0] awid,
    input logic [  ADDR_WIDTH-1:0] awaddr,
    input logic [             7:0] awlen,
    input logic [             2:0] awsize,
    input logic [             1:0] awburst,
    input logic                    awlock,
    input logic [             3:0] awcache,
    input logic [             2:0] awprot,
    input logic [             3:0] awqos,
    input logic [             3:0] awregion,
    input logic [AWUSER_WIDTH-1:0] awuser,
    input logic                    awvalid,
    input logic                    awready,

    // W channel
    input logic [  DATA_WIDTH-1:0] wdata,
    input logic [  STRB_WIDTH-1:0] wstrb,
    input logic                    wlast,
    input logic [ WUSER_WIDTH-1:0] wuser,
    input logic                    wvalid,
    input logic                    wready,

    // B channel
    input logic [    ID_WIDTH-1:0] bid,
    input logic [             1:0] bresp,
    input logic [ BUSER_WIDTH-1:0] buser,
    input logic                    bvalid,
    input logic                    bready,

    // AR channel
    input logic [    ID_WIDTH-1:0] arid,
    input logic [  ADDR_WIDTH-1:0] araddr,
    input logic [             7:0] arlen,
    input logic [             2:0] arsize,
    input logic [             1:0] arburst,
    input logic                    arlock,
    input logic [             3:0] arcache,
    input logic [             2:0] arprot,
    input logic [             3:0] arqos,
    input logic [             3:0] arregion,
    input logic [ARUSER_WIDTH-1:0] aruser,
    input logic                    arvalid,
    input logic                    arready,

    // R channel
    input logic [    ID_WIDTH-1:0] rid,
    input logic [  DATA_WIDTH-1:0] rdata,
    input logic [             1:0] rresp,
    input logic                    rlast,
    input logic [ RUSER_WIDTH-1:0] ruser,
    input logic                    rvalid,
    input logic                    rready
);
    logic [ADDR_WIDTH-1:0] aligned_addr, last_addr;

    typedef struct {
        logic [ ADDR_WIDTH-1:0] awaddr;
        logic [            7:0] awlen;
        logic [            2:0] awsize;
        logic [            1:0] awburst;
    } aw_t;
    typedef struct { 
        bit q[$];
    } lock_q_t;     
    
    aw_t aw_q [$];
    int unsigned w_cnt_q [$];             
    lock_q_t awlock_q [logic [ID_WIDTH-1:0]]; 

    int unsigned w_cnt;
    int unsigned aw_b_pending;
    int unsigned wlast_b_pending;

    generate
        if (ENABLE_WR) begin : gen_wr_sva
            initial begin
                $info("[SVA] %m: Write assertions enabled");
            end

            always @(posedge clk) begin
                if (rst) begin
                    aw_q.delete();
                    w_cnt_q.delete();
                    awlock_q.delete();
                    w_cnt <= 0;
                    aw_b_pending <= 0;
                    wlast_b_pending <= 0;
                end
                else begin
                    if (aw_q.size()>0 && w_cnt_q.size()>0) begin
                        void'(aw_q.pop_front());
                        void'(w_cnt_q.pop_front());
                    end

                    if (awvalid && awready) begin : aw_handshake
                        aw_t aw;
                        aw.awaddr  = awaddr;
                        aw.awlen   = awlen;
                        aw.awsize  = awsize;
                        aw.awburst = awburst;
                        aw_q.push_back(aw);

                        awlock_q[awid].q.push_back(awlock);
                    end
                    if (wvalid && wready) begin : w_handshake
                        if (wlast) begin
                            w_cnt_q.push_back(w_cnt);
                            w_cnt <= 0;
                        end
                        else begin
                            w_cnt <= w_cnt+1;
                        end
                    end
                    if (bvalid && bready) begin : b_handshake
                        if (awlock_q.exists(bid) && awlock_q[bid].q.size()>0) begin    
                            void'(awlock_q[bid].q.pop_front());
                        end
                    end

                    aw_b_pending <= aw_b_pending + (awvalid && awready) - (bvalid && bready);
                    wlast_b_pending <= wlast_b_pending + (wvalid && wready && wlast) - (bvalid && bready);
                end
            end

            // =================================================================
            // Write Address Channel (AW)
            // =================================================================
            AXI4_ERRM_AW_STABLE: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && !awready) |=> (
                    $stable(awid) && 
                    $stable(awaddr) && 
                    $stable(awlen) && 
                    $stable(awsize) && 
                    $stable(awburst) && 
                    $stable(awlock) &&
                    $stable(awcache) &&
                    $stable(awprot) &&
                    $stable(awvalid) && 
                    $stable(awuser) &&
                    $stable(awqos) &&
                    $stable(awregion))
            ) else $error("[SVA] AXI4_ERRM_AW_STABLE violated");

            AXI4_ERRS_AWREADY_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(awready)
            )  else $error("[SVA] AXI4_ERRS_AWREADY_X violated");

            AXI4_ERRM_AWVALID_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(awvalid)
            )  else $error("[SVA] AXI4_ERRS_AWVALID_X violated");

            AXI4_ERRM_AW_X: assert property (
                @(posedge clk) disable iff (rst)
                awvalid |-> (
                    !$isunknown(awid) && 
                    !$isunknown(awaddr) &&
                    !$isunknown(awlen) &&
                    !$isunknown(awsize) &&
                    !$isunknown(awburst) &&
                    !$isunknown(awlock) &&
                    !$isunknown(awcache) &&
                    !$isunknown(awprot) &&
                    !$isunknown(awuser) &&
                    !$isunknown(awqos) &&
                    !$isunknown(awregion))
            ) else $error("[SVA] AXI4_ERRM_AW_X violated");

            AXI4_ERRM_AWADDR_BOUNDARY: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid) |-> ({1'b0, awaddr[11:0]} + (13'(1+awlen)<<awsize)) <= 13'd4096
            ) else $error("[SVA] AXI4_ERRM_AWADDR_BOUNDARY violated");

            AXI4_ERRM_AWADDR_WRAP_ALIGN: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && awburst == 2'b10) |-> ((((1 << awsize) - 1) & awaddr ) == '0)
            ) else $error("[SVA] AXI4_ERRM_AWADDR_WRAP_ALIGN violated");

            AXI4_ERRM_AWLEN_WRAP: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && awburst == 2'b10) |-> (awlen inside {1, 3, 7, 15})
            ) else $error("[SVA] AXI4_ERRM_AWLEN_WRAP violated");

            AXI4_ERRM_AWSIZE: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid) |-> ((1 << awsize) <= DATA_WIDTH/8)
            ) else $error("[SVA] AXI4_ERRM_AWSIZE violated");

            AXI4_ERRM_AWBURST: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid) |-> (awburst != 2'b11)
            ) else $error("[SVA] AXI4_ERRM_AWBURST violated");

            AXI4_ERRM_AWCACHE: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && !awcache[1]) |-> (awcache[3:2] == 2'b0)
            ) else $error("[SVA] AXI4_ERRM_AWCACHE violated");

            AXI4_ERRM_AWVALID_RESET: assert property (
                @(posedge clk)
                (rst) |-> ##1 (!awvalid)
            ) else $error("[SVA] AXI4_ERRM_AWVALID_RESET violated");

            AXI4_ERRM_AWLEN_FIXED: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && awburst == 2'b00) |-> (awlen <= 15)
            ) else $error("[SVA] AXI4_ERRM_AWLEN_FIXED violated");

            AXI4_ERRM_AWLEN_LOCK: assert property (
                @(posedge clk) disable iff (rst)
                (awvalid && awlock == 1'b1) |-> (awlen <= 15)
            ) else $error("[SVA] AXI4_ERRM_AWLEN_LOCK violated");

            AXI4_ERRM_AWUSER_TIEOFF: assert property (
                @(posedge clk) disable iff (rst)
                (AWUSER_WIDTH == 0) |-> $stable(awuser)
            ) else $error("[SVA] AXI4_ERRM_AWUSER_TIEOFF violated");

            AXI4_ERRM_AWID_TIEOFF: assert property (
                @(posedge clk) disable iff (rst)
                (ID_WIDTH == 0) |-> $stable(awid)
            ) else $error("[SVA] AXI4_ERRM_AWID_TIEOFF violated");

            // =================================================================
            // Write Data Channel (W)
            // =================================================================
            function automatic logic [STRB_WIDTH-1:0] calc_valid_strb(aw_t info, int unsigned beat);
                int unsigned num_bytes, wrap_size, lower, upper;
                logic [ADDR_WIDTH-1:0] aligned_addr, wrap_base, beat_addr;
                logic [STRB_WIDTH-1:0] mask;

                num_bytes = 1 << info.awsize;
                aligned_addr = info.awaddr & ~(ADDR_WIDTH'(num_bytes) - 1);

                if (beat == 0 || info.awburst == 2'b00) begin
                    lower = info.awaddr % STRB_WIDTH;
                    upper = (aligned_addr + num_bytes - 1) % STRB_WIDTH;
                end else begin
                    if (info.awburst == 2'b10) begin
                        wrap_size = num_bytes * (info.awlen + 1);
                        wrap_base = info.awaddr & ~(ADDR_WIDTH'(wrap_size) - 1);
                        beat_addr = wrap_base + ((aligned_addr - wrap_base + beat*num_bytes) % wrap_size);
                    end else begin
                        beat_addr = aligned_addr + beat * num_bytes;
                    end
                    lower = beat_addr%STRB_WIDTH;
                    upper = lower + num_bytes - 1;
                end

                mask = '0;
                for (int i = lower; i <= upper; i++) begin
                    if (i < STRB_WIDTH)
                        mask[i] = 1'b1;
                end
                return mask;
            endfunction

            AXI4_ERRM_WSTRB: assert property (
                @(posedge clk) disable iff (rst)
                (wvalid && wready && aw_q.size() > 0 && w_cnt_q.size() == 0) |->
                    ((wstrb & ~calc_valid_strb(aw_q[0], w_cnt)) == '0)
            ) else $error("[SVA] AXI4_ERRM_WSTRB violated");

            AXI4_ERRM_WDATA_NUM_1: assert property (
                @(posedge clk) disable iff (rst)
                (aw_q.size() > 0 && w_cnt_q.size() > 0) |-> (aw_q[0].awlen == w_cnt_q[0])
            ) else $error("[SVA] AXI4_ERRM_WDATA_NUM_1 violated");
            AXI4_ERRM_WDATA_NUM_2: assert property (
                @(posedge clk) disable iff (rst)
                (wvalid && wready && !wlast && aw_q.size() > 0 && w_cnt_q.size() == 0) |-> (w_cnt < aw_q[0].awlen)
            ) else $error("[SVA] AXI4_ERRM_WDATA_NUM_2 violated");


            AXI4_ERRM_W_STABLE: assert property (
                @(posedge clk) disable iff (rst)
                (wvalid && !wready) |=> (
                    $stable(wdata) &&
                    $stable(wstrb) &&
                    $stable(wlast) &&
                    $stable(wvalid) &&
                    $stable(wuser))
            ) else $error("[SVA] AXI4_ERRM_W_STABLE violated");

            AXI4_ERRM_W_X: assert property (
                @(posedge clk) disable iff (rst)
                (wvalid) |-> (
                    !$isunknown(wdata) &&
                    !$isunknown(wstrb) &&
                    !$isunknown(wlast) &&
                    !$isunknown(wuser))
            ) else $error("[SVA] AXI4_ERRM_W_X violated");

            AXI4_ERRM_WVALID_RESET: assert property (
                @(posedge clk)
                (rst) |=> !(wvalid)
            ) else $error("[SVA] AXI4_ERRM_WVALID_RESET violated");

            AXI4_ERRM_WVALID_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(wvalid)
            ) else $error("[SVA] AXI4_ERRM_WVALID_X violated");

            AXI4_ERRS_WREADY_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(wready)
            ) else $error("[SVA] AXI4_ERRS_WREADY_X violated");

            AXI4_ERRM_WUSER_TIEOFF: assert property (
                @(posedge clk) disable iff (rst)
                (WUSER_WIDTH == 0) |=> $stable(wuser)
            ) else $error("[SVA] AXI4_ERRM_WUSER_TIEOFF violated");

            // =================================================================
            // Write Response Channel (B)
            // =================================================================
            AXI4_ERRM_B_STABLE: assert property (
                @(posedge clk) disable iff (rst)
                (bvalid && !bready) |=> (
                    $stable(bid) &&
                    $stable(bresp) &&
                    $stable(bvalid) &&
                    $stable(buser))
            ) else $error("[SVA] AXI4_ERRM_B_STABLE violated");

            AXI4_ERRM_B_X: assert property (
                @(posedge clk) disable iff (rst)
                (bvalid) |-> (
                    !$isunknown(bid) &&
                    !$isunknown(bresp) &&
                    !$isunknown(buser))
            ) else $error("[SVA] AXI4_ERRM_B_X violated");

            AXI4_ERRS_BVALID_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(bvalid)
            ) else $error("[SVA] AXI4_ERRS_BVALID_X violated");

            AXI4_ERRM_BREADY_X: assert property (
                @(posedge clk) disable iff (rst)
                !$isunknown(bready)
            ) else $error("[SVA] AXI4_ERRM_BREADY_X violated");

            AXI4_ERRS_BVALID_RESET: assert property (
                @(posedge clk) 
                (rst) |=> !bvalid
            ) else $error("[SVA] AXI4_ERRS_BVALID_RESET violated");

            AXI4_ERRS_BUSER_TIEOFF: assert property (
                @(posedge clk) disable iff (rst)
                (BUSER_WIDTH ==0) |=> $stable(buser)
            ) else $error("[SVA] AXI4_ERRS_BUSER_TIEOFF violated");

            AXI4_ERRS_BID_TIEOFF: assert property (
                @(posedge clk) disable iff (rst)
                (ID_WIDTH == 0) |=> $stable(bid)
            ) else $error("[SVA] AXI4_ERRS_BID_TIEOFF violated");

            AXI4_ERRS_BRESP_EXOKAY: assert property (
                @(posedge clk) disable iff (rst)
                (bvalid && bready && bresp == 2'b01 && awlock_q.exists(bid) && awlock_q[bid].q.size()>0) |-> (awlock_q[bid].q[0] == 1'b1)
            ) else $error("[SVA] AXI4_ERRS_BRESP_EXOKAY violated");

            AXI4_ERRS_BRESP_AW: assert property (
                @(posedge clk) disable iff (rst)
                (bvalid) |-> (aw_b_pending > 0)
            ) else $error("[SVA] AXI4_ERRS_BRESP_AW violated");

            AXI4_ERRS_BRESP_WLAST: assert property (
                @(posedge clk) disable iff (rst)
                (bvalid) |-> (wlast_b_pending > 0)
            ) else $error("[SVA] AXI4_ERRS_BRESP_WLAST violated");

            final begin
                if (aw_b_pending > 0) begin
                    $error("[SVA] AXI4_ERRS_BRESP_ALL_DONE_EOS violated: %0d AW without B", aw_b_pending);
                end 
            end
        end

        if (ENABLE_RD) begin : gen_rd_sva
            // =================================================================
            // Read Address Channel (AR)
            // =================================================================

            // =================================================================
            // Read Data Channel (R)
            // =================================================================
        end
    endgenerate

endmodule

`endif
