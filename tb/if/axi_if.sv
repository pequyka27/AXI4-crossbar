
interface axi_if #(
  parameter S_COUNT         = 4,
  parameter M_COUNT         = 4,
  parameter DATA_WIDTH      = 32,
  parameter ADDR_WIDTH      = 32,
  parameter STRB_WIDTH      = (DATA_WIDTH/8),
  parameter S_ID_WIDTH      = 8,
  parameter M_ID_WIDTH      = S_ID_WIDTH + $clog2(S_COUNT),
  parameter AWUSER_WIDTH    = 1,
  parameter WUSER_WIDTH     = 1,
  parameter BUSER_WIDTH     = 1,
  parameter ARUSER_WIDTH    = 1,
  parameter RUSER_WIDTH     = 1
) (input clk, rst);
  //input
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
  logic [  S_COUNT*DATA_WIDTH-1:0] s_axi_wdata;
  logic [  S_COUNT*STRB_WIDTH-1:0] s_axi_wstrb;
  logic [             S_COUNT-1:0] s_axi_wlast;
  logic [ S_COUNT*WUSER_WIDTH-1:0] s_axi_wuser;
  logic [             S_COUNT-1:0] s_axi_wvalid;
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
  logic [             S_COUNT-1:0] s_axi_rready;
  //output
  logic [             S_COUNT-1:0] s_axi_wready;
  logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_bid;
  logic [           S_COUNT*2-1:0] s_axi_bresp;
  logic [ S_COUNT*BUSER_WIDTH-1:0] s_axi_buser;
  logic [             S_COUNT-1:0] s_axi_bvalid;
  logic [             S_COUNT-1:0] s_axi_awready;
  logic [             S_COUNT-1:0] s_axi_arready;
  logic [  S_COUNT*S_ID_WIDTH-1:0] s_axi_rid;
  logic [  S_COUNT*DATA_WIDTH-1:0] s_axi_rdata;
  logic [           S_COUNT*2-1:0] s_axi_rresp;
  logic [             S_COUNT-1:0] s_axi_rlast;
  logic [ S_COUNT*RUSER_WIDTH-1:0] s_axi_ruser;
  logic [             S_COUNT-1:0] s_axi_rvalid;

  /*
    * AXI master interfaces
    */
  //input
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
  logic [  M_COUNT*DATA_WIDTH-1:0] m_axi_wdata;
  logic [  M_COUNT*STRB_WIDTH-1:0] m_axi_wstrb;
  logic [             M_COUNT-1:0] m_axi_wlast;
  logic [ M_COUNT*WUSER_WIDTH-1:0] m_axi_wuser;
  logic [             M_COUNT-1:0] m_axi_wvalid;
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
  //output
  logic [             M_COUNT-1:0] m_axi_awready;
  logic [             M_COUNT-1:0] m_axi_wready;
  logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_bid;
  logic [           M_COUNT*2-1:0] m_axi_bresp;
  logic [ M_COUNT*BUSER_WIDTH-1:0] m_axi_buser;
  logic [             M_COUNT-1:0] m_axi_bvalid;
  logic [             M_COUNT-1:0] m_axi_arready;
  logic [  M_COUNT*M_ID_WIDTH-1:0] m_axi_rid;
  logic [  M_COUNT*DATA_WIDTH-1:0] m_axi_rdata;
  logic [           M_COUNT*2-1:0] m_axi_rresp;
  logic [             M_COUNT-1:0] m_axi_rlast;
  logic [ M_COUNT*RUSER_WIDTH-1:0] m_axi_ruser;
  logic [             M_COUNT-1:0] m_axi_rvalid;
  logic [             M_COUNT-1:0] m_axi_rready;
  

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

