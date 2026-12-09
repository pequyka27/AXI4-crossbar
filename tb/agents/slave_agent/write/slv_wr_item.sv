`ifndef SLV_WR_ITEM_SV
`define SLV_WR_ITEM_SV

class slv_wr_item extends uvm_sequence_item;
    `uvm_object_utils(slv_wr_item)

    int unsigned             slv_id;
    //AW channel
    logic [  M_ID_WIDTH-1:0] awid;
    logic [  ADDR_WIDTH-1:0] awaddr;
    logic [             7:0] awlen;
    logic [             2:0] awsize;
    logic [             1:0] awburst;
    logic [             3:0] awcache;
    logic [             2:0] awprot;
    logic [             3:0] awqos;
    logic [AWUSER_WIDTH-1:0] awuser;
    logic [             3:0] awregion;
    logic                    awlock;
    //W channel
    logic [ DATA_WIDTH-1:0] wdata [];
    logic [ STRB_WIDTH-1:0] wstrb [];
    logic [WUSER_WIDTH-1:0] wuser [];
    logic                   wlast;
    //B channel
    logic [ M_ID_WIDTH-1:0] bid;
    logic [            1:0] bresp;
    logic [BUSER_WIDTH-1:0] buser;

    function new (string name = "slv_wr_item");
        super.new(name);
    endfunction

endclass

`endif
