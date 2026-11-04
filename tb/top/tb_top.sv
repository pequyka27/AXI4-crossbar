`timescale 1ns/100ps

import uvm_pkg::*;
`include "uvm_macros.svh"

// import crossbar_test_pkg::*;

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
    ) aif (
        .clk(clk),
        .rst(rst)
    );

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
        .RUSER_WIDTH(RUSER_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),

        // Slave-side AXI AW channel
        .s_axi_awid(aif.s_axi_awid),
        .s_axi_awaddr(aif.s_axi_awaddr),
        .s_axi_awlen(aif.s_axi_awlen),
        .s_axi_awsize(aif.s_axi_awsize),
        .s_axi_awburst(aif.s_axi_awburst),
        .s_axi_awlock(aif.s_axi_awlock),
        .s_axi_awcache(aif.s_axi_awcache),
        .s_axi_awprot(aif.s_axi_awprot),
        .s_axi_awqos(aif.s_axi_awqos),
        .s_axi_awuser(aif.s_axi_awuser),
        .s_axi_awvalid(aif.s_axi_awvalid),
        .s_axi_awready(aif.s_axi_awready),

        // Slave-side AXI W channel
        .s_axi_wdata(aif.s_axi_wdata),
        .s_axi_wstrb(aif.s_axi_wstrb),
        .s_axi_wlast(aif.s_axi_wlast),
        .s_axi_wuser(aif.s_axi_wuser),
        .s_axi_wvalid(aif.s_axi_wvalid),
        .s_axi_wready(aif.s_axi_wready),

        // Slave-side AXI B channel
        .s_axi_bid(aif.s_axi_bid),
        .s_axi_bresp(aif.s_axi_bresp),
        .s_axi_buser(aif.s_axi_buser),
        .s_axi_bvalid(aif.s_axi_bvalid),
        .s_axi_bready(aif.s_axi_bready),

        // Slave-side AXI AR channel
        .s_axi_arid(aif.s_axi_arid),
        .s_axi_araddr(aif.s_axi_araddr),
        .s_axi_arlen(aif.s_axi_arlen),
        .s_axi_arsize(aif.s_axi_arsize),
        .s_axi_arburst(aif.s_axi_arburst),
        .s_axi_arlock(aif.s_axi_arlock),
        .s_axi_arcache(aif.s_axi_arcache),
        .s_axi_arprot(aif.s_axi_arprot),
        .s_axi_arqos(aif.s_axi_arqos),
        .s_axi_aruser(aif.s_axi_aruser),
        .s_axi_arvalid(aif.s_axi_arvalid),
        .s_axi_arready(aif.s_axi_arready),

        // Slave-side AXI R channel
        .s_axi_rid(aif.s_axi_rid),
        .s_axi_rdata(aif.s_axi_rdata),
        .s_axi_rresp(aif.s_axi_rresp),
        .s_axi_rlast(aif.s_axi_rlast),
        .s_axi_ruser(aif.s_axi_ruser),
        .s_axi_rvalid(aif.s_axi_rvalid),
        .s_axi_rready(aif.s_axi_rready),

        // Master-side AXI AW channel
        .m_axi_awid(aif.m_axi_awid),
        .m_axi_awaddr(aif.m_axi_awaddr),
        .m_axi_awlen(aif.m_axi_awlen),
        .m_axi_awsize(aif.m_axi_awsize),
        .m_axi_awburst(aif.m_axi_awburst),
        .m_axi_awlock(aif.m_axi_awlock),
        .m_axi_awcache(aif.m_axi_awcache),
        .m_axi_awprot(aif.m_axi_awprot),
        .m_axi_awqos(aif.m_axi_awqos),
        .m_axi_awregion(aif.m_axi_awregion),
        .m_axi_awuser(aif.m_axi_awuser),
        .m_axi_awvalid(aif.m_axi_awvalid),
        .m_axi_awready(aif.m_axi_awready),

        // Master-side AXI W channel
        .m_axi_wdata(aif.m_axi_wdata),
        .m_axi_wstrb(aif.m_axi_wstrb),
        .m_axi_wlast(aif.m_axi_wlast),
        .m_axi_wuser(aif.m_axi_wuser),
        .m_axi_wvalid(aif.m_axi_wvalid),
        .m_axi_wready(aif.m_axi_wready),

        // Master-side AXI B channel
        .m_axi_bid(aif.m_axi_bid),
        .m_axi_bresp(aif.m_axi_bresp),
        .m_axi_buser(aif.m_axi_buser),
        .m_axi_bvalid(aif.m_axi_bvalid),
        .m_axi_bready(aif.m_axi_bready),

        // Master-side AXI AR channel
        .m_axi_arid(aif.m_axi_arid),
        .m_axi_araddr(aif.m_axi_araddr),
        .m_axi_arlen(aif.m_axi_arlen),
        .m_axi_arsize(aif.m_axi_arsize),
        .m_axi_arburst(aif.m_axi_arburst),
        .m_axi_arlock(aif.m_axi_arlock),
        .m_axi_arcache(aif.m_axi_arcache),
        .m_axi_arprot(aif.m_axi_arprot),
        .m_axi_arqos(aif.m_axi_arqos),
        .m_axi_arregion(aif.m_axi_arregion),
        .m_axi_aruser(aif.m_axi_aruser),
        .m_axi_arvalid(aif.m_axi_arvalid),
        .m_axi_arready(aif.m_axi_arready),

        // Master-side AXI R channel
        .m_axi_rid(aif.m_axi_rid),
        .m_axi_rdata(aif.m_axi_rdata),
        .m_axi_rresp(aif.m_axi_rresp),
        .m_axi_rlast(aif.m_axi_rlast),
        .m_axi_ruser(aif.m_axi_ruser),
        .m_axi_rvalid(aif.m_axi_rvalid),
        .m_axi_rready(aif.m_axi_rready)
    );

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

    initial begin
        forever begin
            #5 clk=~clk;
        end
    end

    initial begin
        clk=1'b0;

        rst=1'b1;
        repeat(2) @(negedge clk);
        rst=1'b0;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

    initial begin
        uvm_config_db #(axi_vif_t)::set(null, "*", "axi_if", aif);
        run_test();
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_top);
    end
endmodule
