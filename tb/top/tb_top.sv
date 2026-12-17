`timescale 1ns/100ps

import uvm_pkg::*;
`include "uvm_macros.svh"

import xbar_test_pkg::*;
import xbar_config_pkg::*;

module tb_top;
    parameter S_COUNT      = 4;
    parameter M_COUNT      = 4;
    parameter DATA_WIDTH   = 32;
    parameter ADDR_WIDTH   = 32;
    parameter STRB_WIDTH   = (DATA_WIDTH/8);
    parameter S_ID_WIDTH   = 8;
    parameter M_ID_WIDTH   = S_ID_WIDTH + $clog2(S_COUNT);
    parameter AWUSER_WIDTH = 1;
    parameter WUSER_WIDTH  = 1;
    parameter BUSER_WIDTH  = 1;
    parameter ARUSER_WIDTH = 1;
    parameter RUSER_WIDTH  = 1;

    logic clk, rst;
    logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_awid;
    logic [  S_COUNT*ADDR_WIDTH-1:0] s_axi_awaddr;
    logic [           S_COUNT*8-1:0] s_axi_awlen;
    logic [           S_COUNT*3-1:0] s_axi_awsize;
    logic [           S_COUNT*2-1:0] s_axi_awburst;
    logic [             S_COUNT-1:0] s_axi_awlock;
    logic [           S_COUNT*4-1:0] s_axi_awcache;
    logic [           S_COUNT*3-1:0] s_axi_awprot;
    logic [           S_COUNT*4-1:0] s_axi_awqos;
    logic [S_COUNT*AWUSER_WIDTH-1:0] s_axi_awuser;
    logic [             S_COUNT-1:0] s_axi_awvalid;
    logic [             S_COUNT-1:0] s_axi_awready;
    logic [  S_COUNT*DATA_WIDTH-1:0] s_axi_wdata;
    logic [  S_COUNT*STRB_WIDTH-1:0] s_axi_wstrb;
    logic [             S_COUNT-1:0] s_axi_wlast;
    logic [ S_COUNT*WUSER_WIDTH-1:0] s_axi_wuser;
    logic [             S_COUNT-1:0] s_axi_wvalid;
    logic [             S_COUNT-1:0] s_axi_wready;
    logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_bid;
    logic [           S_COUNT*2-1:0] s_axi_bresp;
    logic [ S_COUNT*BUSER_WIDTH-1:0] s_axi_buser;
    logic [             S_COUNT-1:0] s_axi_bvalid;
    logic [             S_COUNT-1:0] s_axi_bready;
    logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_arid;
    logic [  S_COUNT*ADDR_WIDTH-1:0] s_axi_araddr;
    logic [           S_COUNT*8-1:0] s_axi_arlen;
    logic [           S_COUNT*3-1:0] s_axi_arsize;
    logic [           S_COUNT*2-1:0] s_axi_arburst;
    logic [             S_COUNT-1:0] s_axi_arlock;
    logic [           S_COUNT*4-1:0] s_axi_arcache;
    logic [           S_COUNT*3-1:0] s_axi_arprot;
    logic [           S_COUNT*4-1:0] s_axi_arqos;
    logic [S_COUNT*ARUSER_WIDTH-1:0] s_axi_aruser;
    logic [             S_COUNT-1:0] s_axi_arvalid;
    logic [             S_COUNT-1:0] s_axi_arready;
    logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_rid;
    logic [  S_COUNT*DATA_WIDTH-1:0] s_axi_rdata;
    logic [           S_COUNT*2-1:0] s_axi_rresp;
    logic [             S_COUNT-1:0] s_axi_rlast;
    logic [ S_COUNT*RUSER_WIDTH-1:0] s_axi_ruser;
    logic [             S_COUNT-1:0] s_axi_rvalid;
    logic [             S_COUNT-1:0] s_axi_rready;
    logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_awid;
    logic [  M_COUNT*ADDR_WIDTH-1:0] m_axi_awaddr;
    logic [           M_COUNT*8-1:0] m_axi_awlen;
    logic [           M_COUNT*3-1:0] m_axi_awsize;
    logic [           M_COUNT*2-1:0] m_axi_awburst;
    logic [             M_COUNT-1:0] m_axi_awlock;
    logic [           M_COUNT*4-1:0] m_axi_awcache;
    logic [           M_COUNT*3-1:0] m_axi_awprot;
    logic [           M_COUNT*4-1:0] m_axi_awqos;
    logic [           M_COUNT*4-1:0] m_axi_awregion;
    logic [M_COUNT*AWUSER_WIDTH-1:0] m_axi_awuser;
    logic [             M_COUNT-1:0] m_axi_awvalid;
    logic [             M_COUNT-1:0] m_axi_awready;
    logic [  M_COUNT*DATA_WIDTH-1:0] m_axi_wdata;
    logic [  M_COUNT*STRB_WIDTH-1:0] m_axi_wstrb;
    logic [             M_COUNT-1:0] m_axi_wlast;
    logic [ M_COUNT*WUSER_WIDTH-1:0] m_axi_wuser;
    logic [             M_COUNT-1:0] m_axi_wvalid;
    logic [             M_COUNT-1:0] m_axi_wready;
    logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_bid;
    logic [           M_COUNT*2-1:0] m_axi_bresp;
    logic [ M_COUNT*BUSER_WIDTH-1:0] m_axi_buser;
    logic [             M_COUNT-1:0] m_axi_bvalid;
    logic [             M_COUNT-1:0] m_axi_bready;
    logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_arid;
    logic [  M_COUNT*ADDR_WIDTH-1:0] m_axi_araddr;
    logic [           M_COUNT*8-1:0] m_axi_arlen;
    logic [           M_COUNT*3-1:0] m_axi_arsize;
    logic [           M_COUNT*2-1:0] m_axi_arburst;
    logic [             M_COUNT-1:0] m_axi_arlock;
    logic [           M_COUNT*4-1:0] m_axi_arcache;
    logic [           M_COUNT*3-1:0] m_axi_arprot;
    logic [           M_COUNT*4-1:0] m_axi_arqos;
    logic [           M_COUNT*4-1:0] m_axi_arregion;
    logic [M_COUNT*ARUSER_WIDTH-1:0] m_axi_aruser;
    logic [             M_COUNT-1:0] m_axi_arvalid;
    logic [             M_COUNT-1:0] m_axi_arready;
    logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_rid;
    logic [  M_COUNT*DATA_WIDTH-1:0] m_axi_rdata;
    logic [           M_COUNT*2-1:0] m_axi_rresp;
    logic [             M_COUNT-1:0] m_axi_rlast;
    logic [ M_COUNT*RUSER_WIDTH-1:0] m_axi_ruser;
    logic [             M_COUNT-1:0] m_axi_rvalid;
    logic [             M_COUNT-1:0] m_axi_rready;

    typedef virtual axi_if #(
        .S_COUNT(S_COUNT),
        .M_COUNT(M_COUNT),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .STRB_WIDTH(STRB_WIDTH),
        .S_ID_WIDTH(S_ID_WIDTH),
        .M_ID_WIDTH(M_ID_WIDTH),
        .AWUSER_WIDTH(AWUSER_WIDTH),
        .WUSER_WIDTH(WUSER_WIDTH),
        .BUSER_WIDTH(BUSER_WIDTH),
        .ARUSER_WIDTH(ARUSER_WIDTH),
        .RUSER_WIDTH(RUSER_WIDTH)
    ) axi_vif_t;

    for (genvar i = 0; i < S_COUNT; i++) begin : gen_mst_if
        axi_if #(
            .S_COUNT(S_COUNT),
            .M_COUNT(M_COUNT),
            .DATA_WIDTH(DATA_WIDTH),
            .ADDR_WIDTH(ADDR_WIDTH),
            .STRB_WIDTH(STRB_WIDTH),
            .S_ID_WIDTH(S_ID_WIDTH),
            .M_ID_WIDTH(M_ID_WIDTH),
            .AWUSER_WIDTH(AWUSER_WIDTH),
            .WUSER_WIDTH(WUSER_WIDTH),
            .BUSER_WIDTH(BUSER_WIDTH),
            .ARUSER_WIDTH(ARUSER_WIDTH),
            .RUSER_WIDTH(RUSER_WIDTH)
        ) u_mst_if (
            .clk(clk),
            .rst(rst)
        );

        // master -> dut
        assign s_axi_awid    [  i*S_ID_WIDTH +:   S_ID_WIDTH] = u_mst_if.s_axi_awid;
        assign s_axi_awaddr  [  i*ADDR_WIDTH +:   ADDR_WIDTH] = u_mst_if.s_axi_awaddr;
        assign s_axi_awlen   [           i*8 +:            8] = u_mst_if.s_axi_awlen;
        assign s_axi_awsize  [           i*3 +:            3] = u_mst_if.s_axi_awsize;
        assign s_axi_awburst [           i*2 +:            2] = u_mst_if.s_axi_awburst;
        assign s_axi_awlock  [                             i] = u_mst_if.s_axi_awlock;
        assign s_axi_awcache [           i*4 +:            4] = u_mst_if.s_axi_awcache;
        assign s_axi_awprot  [           i*3 +:            3] = u_mst_if.s_axi_awprot;
        assign s_axi_awqos   [           i*4 +:            4] = u_mst_if.s_axi_awqos;
        assign s_axi_awuser  [i*AWUSER_WIDTH +: AWUSER_WIDTH] = u_mst_if.s_axi_awuser;
        assign s_axi_awvalid [                             i] = u_mst_if.s_axi_awvalid;
        assign s_axi_wdata   [  i*DATA_WIDTH +:   DATA_WIDTH] = u_mst_if.s_axi_wdata;
        assign s_axi_wstrb   [  i*STRB_WIDTH +:   STRB_WIDTH] = u_mst_if.s_axi_wstrb;
        assign s_axi_wlast   [                             i] = u_mst_if.s_axi_wlast;
        assign s_axi_wuser   [ i*WUSER_WIDTH +:  WUSER_WIDTH] = u_mst_if.s_axi_wuser;
        assign s_axi_wvalid  [                             i] = u_mst_if.s_axi_wvalid;
        assign s_axi_bready  [                             i] = u_mst_if.s_axi_bready;
        assign s_axi_arid    [  i*S_ID_WIDTH +:   S_ID_WIDTH] = u_mst_if.s_axi_arid;
        assign s_axi_araddr  [  i*ADDR_WIDTH +:   ADDR_WIDTH] = u_mst_if.s_axi_araddr;
        assign s_axi_arlen   [           i*8 +:            8] = u_mst_if.s_axi_arlen;
        assign s_axi_arsize  [           i*3 +:            3] = u_mst_if.s_axi_arsize;
        assign s_axi_arburst [           i*2 +:            2] = u_mst_if.s_axi_arburst;
        assign s_axi_arlock  [                             i] = u_mst_if.s_axi_arlock;
        assign s_axi_arcache [           i*4 +:            4] = u_mst_if.s_axi_arcache;
        assign s_axi_arprot  [           i*3 +:            3] = u_mst_if.s_axi_arprot;
        assign s_axi_arqos   [           i*4 +:            4] = u_mst_if.s_axi_arqos;
        assign s_axi_aruser  [i*ARUSER_WIDTH +: ARUSER_WIDTH] = u_mst_if.s_axi_aruser;
        assign s_axi_arvalid [                             i] = u_mst_if.s_axi_arvalid;
        assign s_axi_rready  [                             i] = u_mst_if.s_axi_rready;

        // dut -> master
        assign u_mst_if.s_axi_awready = s_axi_awready [                           i];
        assign u_mst_if.s_axi_wready  = s_axi_wready  [                           i];
        assign u_mst_if.s_axi_bid     = s_axi_bid     [ i*S_ID_WIDTH +:  S_ID_WIDTH];
        assign u_mst_if.s_axi_bresp   = s_axi_bresp   [          i*2 +:           2];
        assign u_mst_if.s_axi_buser   = s_axi_buser   [i*BUSER_WIDTH +: BUSER_WIDTH];
        assign u_mst_if.s_axi_bvalid  = s_axi_bvalid  [                           i];
        assign u_mst_if.s_axi_arready = s_axi_arready [                           i];
        assign u_mst_if.s_axi_rid     = s_axi_rid     [ i*S_ID_WIDTH +:  S_ID_WIDTH];
        assign u_mst_if.s_axi_rdata   = s_axi_rdata   [ i*DATA_WIDTH +:  DATA_WIDTH];
        assign u_mst_if.s_axi_rresp   = s_axi_rresp   [          i*2 +:           2];
        assign u_mst_if.s_axi_rlast   = s_axi_rlast   [                           i];
        assign u_mst_if.s_axi_ruser   = s_axi_ruser   [i*RUSER_WIDTH +: RUSER_WIDTH];
        assign u_mst_if.s_axi_rvalid  = s_axi_rvalid  [                           i];

        initial begin
            uvm_config_db #(axi_vif_t)::set(null, $sformatf("uvm_test_top.env.mst_%0d*", i), "vif", u_mst_if);
        end

        axi4_sva #(
            .ENABLE_WR   (1'b1),
            .ENABLE_RD   (1'b0),
            .DATA_WIDTH  (DATA_WIDTH),
            .ADDR_WIDTH  (ADDR_WIDTH),
            .STRB_WIDTH  (STRB_WIDTH),
            .ID_WIDTH    (S_ID_WIDTH),
            .AWUSER_WIDTH(AWUSER_WIDTH),
            .WUSER_WIDTH (WUSER_WIDTH),
            .BUSER_WIDTH (BUSER_WIDTH),
            .ARUSER_WIDTH(ARUSER_WIDTH),
            .RUSER_WIDTH (RUSER_WIDTH)
        ) u_mst_sva (
            .clk     (clk),
            .rst     (rst),
            .awid    (u_mst_if.s_axi_awid),
            .awaddr  (u_mst_if.s_axi_awaddr),
            .awlen   (u_mst_if.s_axi_awlen),
            .awsize  (u_mst_if.s_axi_awsize),
            .awburst (u_mst_if.s_axi_awburst),
            .awlock  (u_mst_if.s_axi_awlock),
            .awcache (u_mst_if.s_axi_awcache),
            .awprot  (u_mst_if.s_axi_awprot),
            .awqos   (u_mst_if.s_axi_awqos),
            .awregion(4'd0),
            .awuser  (u_mst_if.s_axi_awuser),
            .awvalid (u_mst_if.s_axi_awvalid),
            .awready (u_mst_if.s_axi_awready),
            .wdata   (u_mst_if.s_axi_wdata),
            .wstrb   (u_mst_if.s_axi_wstrb),
            .wlast   (u_mst_if.s_axi_wlast),
            .wuser   (u_mst_if.s_axi_wuser),
            .wvalid  (u_mst_if.s_axi_wvalid),
            .wready  (u_mst_if.s_axi_wready),
            .bid     (u_mst_if.s_axi_bid),
            .bresp   (u_mst_if.s_axi_bresp),
            .buser   (u_mst_if.s_axi_buser),
            .bvalid  (u_mst_if.s_axi_bvalid),
            .bready  (u_mst_if.s_axi_bready),
            .arid    (u_mst_if.s_axi_arid),
            .araddr  (u_mst_if.s_axi_araddr),
            .arlen   (u_mst_if.s_axi_arlen),
            .arsize  (u_mst_if.s_axi_arsize),
            .arburst (u_mst_if.s_axi_arburst),
            .arlock  (u_mst_if.s_axi_arlock),
            .arcache (u_mst_if.s_axi_arcache),
            .arprot  (u_mst_if.s_axi_arprot),
            .arqos   (u_mst_if.s_axi_arqos),
            .arregion(4'd0),
            .aruser  (u_mst_if.s_axi_aruser),
            .arvalid (u_mst_if.s_axi_arvalid),
            .arready (u_mst_if.s_axi_arready),
            .rid     (u_mst_if.s_axi_rid),
            .rdata   (u_mst_if.s_axi_rdata),
            .rresp   (u_mst_if.s_axi_rresp),
            .rlast   (u_mst_if.s_axi_rlast),
            .ruser   (u_mst_if.s_axi_ruser),
            .rvalid  (u_mst_if.s_axi_rvalid),
            .rready  (u_mst_if.s_axi_rready)
        );
    end

    for (genvar i = 0; i < M_COUNT; i++) begin : gen_slv_if
        axi_if #(
            .S_COUNT(S_COUNT),
            .M_COUNT(M_COUNT),
            .DATA_WIDTH(DATA_WIDTH),
            .ADDR_WIDTH(ADDR_WIDTH),
            .STRB_WIDTH(STRB_WIDTH),
            .S_ID_WIDTH(S_ID_WIDTH),
            .M_ID_WIDTH(M_ID_WIDTH),
            .AWUSER_WIDTH(AWUSER_WIDTH),
            .WUSER_WIDTH(WUSER_WIDTH),
            .BUSER_WIDTH(BUSER_WIDTH),
            .ARUSER_WIDTH(ARUSER_WIDTH),
            .RUSER_WIDTH(RUSER_WIDTH)
        ) u_slv_if (
            .clk(clk),
            .rst(rst)
        );

        // dut -> slave
        assign u_slv_if.m_axi_awid     = m_axi_awid     [  i*M_ID_WIDTH +:   M_ID_WIDTH];
        assign u_slv_if.m_axi_awaddr   = m_axi_awaddr   [  i*ADDR_WIDTH +:   ADDR_WIDTH];
        assign u_slv_if.m_axi_awlen    = m_axi_awlen    [           i*8 +:            8];
        assign u_slv_if.m_axi_awsize   = m_axi_awsize   [           i*3 +:            3];
        assign u_slv_if.m_axi_awburst  = m_axi_awburst  [           i*2 +:            2];
        assign u_slv_if.m_axi_awlock   = m_axi_awlock   [                             i];
        assign u_slv_if.m_axi_awcache  = m_axi_awcache  [           i*4 +:            4];
        assign u_slv_if.m_axi_awprot   = m_axi_awprot   [           i*3 +:            3];
        assign u_slv_if.m_axi_awqos    = m_axi_awqos    [           i*4 +:            4];
        assign u_slv_if.m_axi_awregion = m_axi_awregion [           i*4 +:            4];
        assign u_slv_if.m_axi_awuser   = m_axi_awuser   [i*AWUSER_WIDTH +: AWUSER_WIDTH];
        assign u_slv_if.m_axi_awvalid  = m_axi_awvalid  [                             i];
        assign u_slv_if.m_axi_wdata    = m_axi_wdata    [  i*DATA_WIDTH +:   DATA_WIDTH];
        assign u_slv_if.m_axi_wstrb    = m_axi_wstrb    [  i*STRB_WIDTH +:   STRB_WIDTH];
        assign u_slv_if.m_axi_wlast    = m_axi_wlast    [                             i];
        assign u_slv_if.m_axi_wuser    = m_axi_wuser    [ i*WUSER_WIDTH +:  WUSER_WIDTH];
        assign u_slv_if.m_axi_wvalid   = m_axi_wvalid   [                             i];
        assign u_slv_if.m_axi_bready   = m_axi_bready   [                             i];
        assign u_slv_if.m_axi_arid     = m_axi_arid     [  i*M_ID_WIDTH +:   M_ID_WIDTH];
        assign u_slv_if.m_axi_araddr   = m_axi_araddr   [  i*ADDR_WIDTH +:   ADDR_WIDTH];
        assign u_slv_if.m_axi_arlen    = m_axi_arlen    [           i*8 +:            8];
        assign u_slv_if.m_axi_arsize   = m_axi_arsize   [           i*3 +:            3];
        assign u_slv_if.m_axi_arburst  = m_axi_arburst  [           i*2 +:            2];
        assign u_slv_if.m_axi_arlock   = m_axi_arlock   [                             i];
        assign u_slv_if.m_axi_arcache  = m_axi_arcache  [           i*4 +:            4];
        assign u_slv_if.m_axi_arprot   = m_axi_arprot   [           i*3 +:            3];
        assign u_slv_if.m_axi_arqos    = m_axi_arqos    [           i*4 +:            4];
        assign u_slv_if.m_axi_arregion = m_axi_arregion [           i*4 +:            4];
        assign u_slv_if.m_axi_aruser   = m_axi_aruser   [i*ARUSER_WIDTH +: ARUSER_WIDTH];
        assign u_slv_if.m_axi_arvalid  = m_axi_arvalid  [                             i];
        assign u_slv_if.m_axi_rready   = m_axi_rready   [                             i];

        // slave -> dut
        assign m_axi_awready [                           i] = u_slv_if.m_axi_awready;
        assign m_axi_wready  [                           i] = u_slv_if.m_axi_wready;
        assign m_axi_bid     [ i*M_ID_WIDTH +:  M_ID_WIDTH] = u_slv_if.m_axi_bid;
        assign m_axi_bresp   [          i*2 +:           2] = u_slv_if.m_axi_bresp;
        assign m_axi_buser   [i*BUSER_WIDTH +: BUSER_WIDTH] = u_slv_if.m_axi_buser;
        assign m_axi_bvalid  [                           i] = u_slv_if.m_axi_bvalid;
        assign m_axi_arready [                           i] = u_slv_if.m_axi_arready;
        assign m_axi_rid     [ i*M_ID_WIDTH +:  M_ID_WIDTH] = u_slv_if.m_axi_rid;
        assign m_axi_rdata   [ i*DATA_WIDTH +:  DATA_WIDTH] = u_slv_if.m_axi_rdata;
        assign m_axi_rresp   [          i*2 +:           2] = u_slv_if.m_axi_rresp;
        assign m_axi_rlast   [                           i] = u_slv_if.m_axi_rlast;
        assign m_axi_ruser   [i*RUSER_WIDTH +: RUSER_WIDTH] = u_slv_if.m_axi_ruser;
        assign m_axi_rvalid  [                           i] = u_slv_if.m_axi_rvalid;

        initial begin
            uvm_config_db #(axi_vif_t)::set(null, $sformatf("uvm_test_top.env.slv_%0d*", i), "vif", u_slv_if);
        end

        axi4_sva #(
            .ENABLE_WR   (1'b1),
            .ENABLE_RD   (1'b0),
            .DATA_WIDTH  (DATA_WIDTH),
            .ADDR_WIDTH  (ADDR_WIDTH),
            .STRB_WIDTH  (STRB_WIDTH),
            .ID_WIDTH    (M_ID_WIDTH),
            .AWUSER_WIDTH(AWUSER_WIDTH),
            .WUSER_WIDTH (WUSER_WIDTH),
            .BUSER_WIDTH (BUSER_WIDTH),
            .ARUSER_WIDTH(ARUSER_WIDTH),
            .RUSER_WIDTH (RUSER_WIDTH)
        ) u_slv_sva (
            .clk     (clk),
            .rst     (rst),
            .awid    (u_slv_if.m_axi_awid),
            .awaddr  (u_slv_if.m_axi_awaddr),
            .awlen   (u_slv_if.m_axi_awlen),
            .awsize  (u_slv_if.m_axi_awsize),
            .awburst (u_slv_if.m_axi_awburst),
            .awlock  (u_slv_if.m_axi_awlock),
            .awcache (u_slv_if.m_axi_awcache),
            .awprot  (u_slv_if.m_axi_awprot),
            .awqos   (u_slv_if.m_axi_awqos),
            .awregion(u_slv_if.m_axi_awregion),
            .awuser  (u_slv_if.m_axi_awuser),
            .awvalid (u_slv_if.m_axi_awvalid),
            .awready (u_slv_if.m_axi_awready),
            .wdata   (u_slv_if.m_axi_wdata),
            .wstrb   (u_slv_if.m_axi_wstrb),
            .wlast   (u_slv_if.m_axi_wlast),
            .wuser   (u_slv_if.m_axi_wuser),
            .wvalid  (u_slv_if.m_axi_wvalid),
            .wready  (u_slv_if.m_axi_wready),
            .bid     (u_slv_if.m_axi_bid),
            .bresp   (u_slv_if.m_axi_bresp),
            .buser   (u_slv_if.m_axi_buser),
            .bvalid  (u_slv_if.m_axi_bvalid),
            .bready  (u_slv_if.m_axi_bready),
            .arid    (u_slv_if.m_axi_arid),
            .araddr  (u_slv_if.m_axi_araddr),
            .arlen   (u_slv_if.m_axi_arlen),
            .arsize  (u_slv_if.m_axi_arsize),
            .arburst (u_slv_if.m_axi_arburst),
            .arlock  (u_slv_if.m_axi_arlock),
            .arcache (u_slv_if.m_axi_arcache),
            .arprot  (u_slv_if.m_axi_arprot),
            .arqos   (u_slv_if.m_axi_arqos),
            .arregion(u_slv_if.m_axi_arregion),
            .aruser  (u_slv_if.m_axi_aruser),
            .arvalid (u_slv_if.m_axi_arvalid),
            .arready (u_slv_if.m_axi_arready),
            .rid     (u_slv_if.m_axi_rid),
            .rdata   (u_slv_if.m_axi_rdata),
            .rresp   (u_slv_if.m_axi_rresp),
            .rlast   (u_slv_if.m_axi_rlast),
            .ruser   (u_slv_if.m_axi_ruser),
            .rvalid  (u_slv_if.m_axi_rvalid),
            .rready  (u_slv_if.m_axi_rready)
        );
    end

    axi_crossbar #(
        .S_COUNT(S_COUNT),
        .M_COUNT(M_COUNT),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .STRB_WIDTH(STRB_WIDTH),
        .S_ID_WIDTH(S_ID_WIDTH),
        .M_ID_WIDTH(M_ID_WIDTH),
        .AWUSER_WIDTH(AWUSER_WIDTH),
        .WUSER_WIDTH(WUSER_WIDTH),
        .BUSER_WIDTH(BUSER_WIDTH),
        .ARUSER_WIDTH(ARUSER_WIDTH),
        .RUSER_WIDTH(RUSER_WIDTH),
        .M_ADDR_WIDTH({M_COUNT{32'(SLV_ADDR_WIDTH)}})
    ) dut (
        .clk(clk),
        .rst(rst),

        // Slave-side AXI AW channel
        .s_axi_awid(s_axi_awid),
        .s_axi_awaddr(s_axi_awaddr),
        .s_axi_awlen(s_axi_awlen),
        .s_axi_awsize(s_axi_awsize),
        .s_axi_awburst(s_axi_awburst),
        .s_axi_awlock(s_axi_awlock),
        .s_axi_awcache(s_axi_awcache),
        .s_axi_awprot(s_axi_awprot),
        .s_axi_awqos(s_axi_awqos),
        .s_axi_awuser(s_axi_awuser),
        .s_axi_awvalid(s_axi_awvalid),
        .s_axi_awready(s_axi_awready),

        // Slave-side AXI W channel
        .s_axi_wdata(s_axi_wdata),
        .s_axi_wstrb(s_axi_wstrb),
        .s_axi_wlast(s_axi_wlast),
        .s_axi_wuser(s_axi_wuser),
        .s_axi_wvalid(s_axi_wvalid),
        .s_axi_wready(s_axi_wready),

        // Slave-side AXI B channel
        .s_axi_bid(s_axi_bid),
        .s_axi_bresp(s_axi_bresp),
        .s_axi_buser(s_axi_buser),
        .s_axi_bvalid(s_axi_bvalid),
        .s_axi_bready(s_axi_bready),

        // Slave-side AXI AR channel
        .s_axi_arid(s_axi_arid),
        .s_axi_araddr(s_axi_araddr),
        .s_axi_arlen(s_axi_arlen),
        .s_axi_arsize(s_axi_arsize),
        .s_axi_arburst(s_axi_arburst),
        .s_axi_arlock(s_axi_arlock),
        .s_axi_arcache(s_axi_arcache),
        .s_axi_arprot(s_axi_arprot),
        .s_axi_arqos(s_axi_arqos),
        .s_axi_aruser(s_axi_aruser),
        .s_axi_arvalid(s_axi_arvalid),
        .s_axi_arready(s_axi_arready),

        // Slave-side AXI R channel
        .s_axi_rid(s_axi_rid),
        .s_axi_rdata(s_axi_rdata),
        .s_axi_rresp(s_axi_rresp),
        .s_axi_rlast(s_axi_rlast),
        .s_axi_ruser(s_axi_ruser),
        .s_axi_rvalid(s_axi_rvalid),
        .s_axi_rready(s_axi_rready),

        // Master-side AXI AW channel
        .m_axi_awid(m_axi_awid),
        .m_axi_awaddr(m_axi_awaddr),
        .m_axi_awlen(m_axi_awlen),
        .m_axi_awsize(m_axi_awsize),
        .m_axi_awburst(m_axi_awburst),
        .m_axi_awlock(m_axi_awlock),
        .m_axi_awcache(m_axi_awcache),
        .m_axi_awprot(m_axi_awprot),
        .m_axi_awqos(m_axi_awqos),
        .m_axi_awregion(m_axi_awregion),
        .m_axi_awuser(m_axi_awuser),
        .m_axi_awvalid(m_axi_awvalid),
        .m_axi_awready(m_axi_awready),

        // Master-side AXI W channel
        .m_axi_wdata(m_axi_wdata),
        .m_axi_wstrb(m_axi_wstrb),
        .m_axi_wlast(m_axi_wlast),
        .m_axi_wuser(m_axi_wuser),
        .m_axi_wvalid(m_axi_wvalid),
        .m_axi_wready(m_axi_wready),

        // Master-side AXI B channel
        .m_axi_bid(m_axi_bid),
        .m_axi_bresp(m_axi_bresp),
        .m_axi_buser(m_axi_buser),
        .m_axi_bvalid(m_axi_bvalid),
        .m_axi_bready(m_axi_bready),

        // Master-side AXI AR channel
        .m_axi_arid(m_axi_arid),
        .m_axi_araddr(m_axi_araddr),
        .m_axi_arlen(m_axi_arlen),
        .m_axi_arsize(m_axi_arsize),
        .m_axi_arburst(m_axi_arburst),
        .m_axi_arlock(m_axi_arlock),
        .m_axi_arcache(m_axi_arcache),
        .m_axi_arprot(m_axi_arprot),
        .m_axi_arqos(m_axi_arqos),
        .m_axi_arregion(m_axi_arregion),
        .m_axi_aruser(m_axi_aruser),
        .m_axi_arvalid(m_axi_arvalid),
        .m_axi_arready(m_axi_arready),

        // Master-side AXI R channel
        .m_axi_rid(m_axi_rid),
        .m_axi_rdata(m_axi_rdata),
        .m_axi_rresp(m_axi_rresp),
        .m_axi_rlast(m_axi_rlast),
        .m_axi_ruser(m_axi_ruser),
        .m_axi_rvalid(m_axi_rvalid),
        .m_axi_rready(m_axi_rready)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1'b1;
        repeat (2) @(negedge clk);
        rst = 1'b0;
    end

    initial begin
        #0;
        run_test();
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);
    end
endmodule
