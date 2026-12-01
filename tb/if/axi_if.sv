`ifndef AXI_IF_SV
`define AXI_IF_SV

interface axi_if #(
  parameter S_COUNT       = 4,
  parameter M_COUNT       = 4,
  parameter DATA_WIDTH    = 32,
  parameter ADDR_WIDTH    = 32,
  parameter STRB_WIDTH    = DATA_WIDTH/8,
  parameter S_ID_WIDTH    = 8,
  parameter M_ID_WIDTH    = S_ID_WIDTH + $clog2(S_COUNT),
  parameter AWUSER_WIDTH  = 1,
  parameter WUSER_WIDTH   = 1,
  parameter BUSER_WIDTH   = 1,
  parameter ARUSER_WIDTH  = 1,
  parameter RUSER_WIDTH   = 1
) (input clk, rst);

  /*
    AXI slave interfaces
    */
  //input
  logic [  S_ID_WIDTH-1:0] s_axi_awid;
  logic [  ADDR_WIDTH-1:0] s_axi_awaddr;
  logic [             7:0] s_axi_awlen;
  logic [             2:0] s_axi_awsize;
  logic [             1:0] s_axi_awburst;
  logic                    s_axi_awlock;
  logic [             3:0] s_axi_awcache;
  logic [             2:0] s_axi_awprot;
  logic [             3:0] s_axi_awqos;
  logic [AWUSER_WIDTH-1:0] s_axi_awuser;
  logic                    s_axi_awvalid;
  logic [  DATA_WIDTH-1:0] s_axi_wdata;
  logic [  STRB_WIDTH-1:0] s_axi_wstrb;
  logic                    s_axi_wlast;
  logic [ WUSER_WIDTH-1:0] s_axi_wuser;
  logic                    s_axi_wvalid;
  logic                    s_axi_bready;
  logic [  S_ID_WIDTH-1:0] s_axi_arid;
  logic [  ADDR_WIDTH-1:0] s_axi_araddr;
  logic [             7:0] s_axi_arlen;
  logic [             2:0] s_axi_arsize;
  logic [             1:0] s_axi_arburst;
  logic                    s_axi_arlock;
  logic [             3:0] s_axi_arcache;
  logic [             2:0] s_axi_arprot;
  logic [             3:0] s_axi_arqos;
  logic [ARUSER_WIDTH-1:0] s_axi_aruser;
  logic                    s_axi_arvalid;
  logic                    s_axi_rready;
  //output
  logic                    s_axi_wready;
  logic [  S_ID_WIDTH-1:0] s_axi_bid;
  logic [             1:0] s_axi_bresp;
  logic [ BUSER_WIDTH-1:0] s_axi_buser;
  logic                    s_axi_bvalid;
  logic                    s_axi_awready;
  logic                    s_axi_arready;
  logic [  S_ID_WIDTH-1:0] s_axi_rid;
  logic [  DATA_WIDTH-1:0] s_axi_rdata;
  logic [             1:0] s_axi_rresp;
  logic                    s_axi_rlast;
  logic [ RUSER_WIDTH-1:0] s_axi_ruser;
  logic                    s_axi_rvalid;

  /*
    AXI master interfaces
    */
  //input
  logic [  M_ID_WIDTH-1:0] m_axi_awid;
  logic [  ADDR_WIDTH-1:0] m_axi_awaddr;
  logic [             7:0] m_axi_awlen;
  logic [             2:0] m_axi_awsize;
  logic [             1:0] m_axi_awburst;
  logic                    m_axi_awlock;
  logic [             3:0] m_axi_awcache;
  logic [             2:0] m_axi_awprot;
  logic [             3:0] m_axi_awqos;
  logic [             3:0] m_axi_awregion;
  logic [AWUSER_WIDTH-1:0] m_axi_awuser;
  logic                    m_axi_awvalid;
  logic [  DATA_WIDTH-1:0] m_axi_wdata;
  logic [  STRB_WIDTH-1:0] m_axi_wstrb;
  logic                    m_axi_wlast;
  logic [ WUSER_WIDTH-1:0] m_axi_wuser;
  logic                    m_axi_wvalid;
  logic                    m_axi_bready;
  logic [  M_ID_WIDTH-1:0] m_axi_arid;
  logic [  ADDR_WIDTH-1:0] m_axi_araddr;
  logic [             7:0] m_axi_arlen;
  logic [             2:0] m_axi_arsize;
  logic [             1:0] m_axi_arburst;
  logic                    m_axi_arlock;
  logic [             3:0] m_axi_arcache;
  logic [             2:0] m_axi_arprot;
  logic [             3:0] m_axi_arqos;
  logic [             3:0] m_axi_arregion;
  logic [ARUSER_WIDTH-1:0] m_axi_aruser;
  logic                    m_axi_arvalid;
  //output
  logic                    m_axi_awready;
  logic                    m_axi_wready;
  logic [  M_ID_WIDTH-1:0] m_axi_bid;
  logic [             1:0] m_axi_bresp;
  logic [ BUSER_WIDTH-1:0] m_axi_buser;
  logic                    m_axi_bvalid;
  logic                    m_axi_arready;
  logic [  M_ID_WIDTH-1:0] m_axi_rid;
  logic [  DATA_WIDTH-1:0] m_axi_rdata;
  logic [             1:0] m_axi_rresp;
  logic                    m_axi_rlast;
  logic [ RUSER_WIDTH-1:0] m_axi_ruser;
  logic                    m_axi_rvalid;
  logic                    m_axi_rready;
  

  clocking mst_drv_cb @(posedge clk);
    default input #1step output #0ns;
    
    input s_axi_wready,
          s_axi_bid,
          s_axi_bresp,
          s_axi_buser,
          s_axi_bvalid,
          s_axi_awready,
          s_axi_arready,
          s_axi_rid,
          s_axi_rdata,
          s_axi_rresp,
          s_axi_rlast,
          s_axi_ruser,
          s_axi_rvalid;

    output  s_axi_awid, 
            s_axi_awaddr,
            s_axi_awlen,
            s_axi_awsize,
            s_axi_awburst,
            s_axi_awcache,
            s_axi_awprot,
            s_axi_awqos,
            s_axi_awuser,
            s_axi_awlock,
            s_axi_awvalid,
            s_axi_wdata,
            s_axi_wstrb,
            s_axi_wuser,
            s_axi_wlast,
            s_axi_wvalid,
            s_axi_bready,
            s_axi_arid,
            s_axi_araddr,
            s_axi_arlen,
            s_axi_arsize,
            s_axi_arburst,
            s_axi_arlock,
            s_axi_arcache,
            s_axi_arprot,
            s_axi_arqos,
            s_axi_aruser,
            s_axi_arvalid,
            s_axi_rready;
  endclocking 

  clocking mst_mon_cb @(posedge clk);
    default input #1step;
    
    input s_axi_awid, 
          s_axi_awaddr,
          s_axi_awlen,
          s_axi_awsize,
          s_axi_awburst,
          s_axi_awlock,
          s_axi_awcache,
          s_axi_awprot,
          s_axi_awqos,
          s_axi_awuser,
          s_axi_awvalid,
          s_axi_wdata,
          s_axi_wstrb,
          s_axi_wlast,
          s_axi_wuser,
          s_axi_wvalid,
          s_axi_bready,
          s_axi_arid,
          s_axi_araddr,
          s_axi_arlen,
          s_axi_arsize,
          s_axi_arburst,
          s_axi_arlock,
          s_axi_arcache,
          s_axi_arprot,
          s_axi_arqos,
          s_axi_aruser,
          s_axi_arvalid,
          s_axi_rready,
          s_axi_wready,
          s_axi_bid,
          s_axi_bresp,
          s_axi_buser,
          s_axi_bvalid,
          s_axi_awready,
          s_axi_arready,
          s_axi_rid,
          s_axi_rdata,
          s_axi_rresp,
          s_axi_rlast,
          s_axi_ruser,
          s_axi_rvalid;
  endclocking 

  clocking slv_drv_cb @(posedge clk);
    default input #1step output #0ns;

      output  m_axi_awready,
              m_axi_wready,
              m_axi_bid,
              m_axi_bresp,
              m_axi_buser,
              m_axi_bvalid,
              m_axi_arready,
              m_axi_rid,
              m_axi_rdata,
              m_axi_rresp,
              m_axi_rlast,
              m_axi_ruser,
              m_axi_rvalid;

      input m_axi_awid,
            m_axi_awaddr,
            m_axi_awlen,
            m_axi_awsize,
            m_axi_awburst,
            m_axi_awlock,
            m_axi_awcache,
            m_axi_awprot,
            m_axi_awqos,
            m_axi_awregion,
            m_axi_awuser,
            m_axi_awvalid,
            m_axi_wdata,
            m_axi_wstrb,
            m_axi_wlast,
            m_axi_wuser,
            m_axi_wvalid,
            m_axi_bready,
            m_axi_arid,
            m_axi_araddr,
            m_axi_arlen,
            m_axi_arsize,
            m_axi_arburst,
            m_axi_arlock,
            m_axi_arcache,
            m_axi_arprot,
            m_axi_arqos,
            m_axi_arregion,
            m_axi_aruser,
            m_axi_rready,
            m_axi_arvalid;
    
  endclocking

  clocking slv_mon_cb @(posedge clk);
    default input #1step;

    input m_axi_awid,
          m_axi_awaddr,
          m_axi_awlen,
          m_axi_awsize,
          m_axi_awburst,
          m_axi_awlock,
          m_axi_awcache,
          m_axi_awprot,
          m_axi_awqos,
          m_axi_awregion,
          m_axi_awuser,
          m_axi_awvalid,
          m_axi_wdata,
          m_axi_wstrb,
          m_axi_wlast,
          m_axi_wuser,
          m_axi_wvalid,
          m_axi_bready,
          m_axi_arid,
          m_axi_araddr,
          m_axi_arlen,
          m_axi_arsize,
          m_axi_arburst,
          m_axi_arlock,
          m_axi_arcache,
          m_axi_arprot,
          m_axi_arqos,
          m_axi_arregion,
          m_axi_aruser,
          m_axi_arvalid,
          m_axi_awready,
          m_axi_wready,
          m_axi_bid,
          m_axi_bresp,
          m_axi_buser,
          m_axi_bvalid,
          m_axi_arready,
          m_axi_rid,
          m_axi_rdata,
          m_axi_rresp,
          m_axi_rlast,
          m_axi_ruser,
          m_axi_rvalid,
          m_axi_rready;
  endclocking

  modport DRIVER (clocking slv_drv_cb, clocking mst_drv_cb, input rst);
  modport MONITOR (clocking slv_mon_cb, clocking mst_mon_cb, input rst);

endinterface //axi_if

`endif

