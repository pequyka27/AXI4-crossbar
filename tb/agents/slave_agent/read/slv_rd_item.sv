`ifndef SLV_RD_ITEM_SV
`define SLV_RD_ITEM_SV

class slv_rd_item extends uvm_sequence_item;
    `uvm_object_utils(slv_rd_item)

    // AR channel
    logic [  M_ID_WIDTH-1:0] arid;
    logic [  ADDR_WIDTH-1:0] araddr;
    logic [             7:0] arlen;
    logic [             2:0] arsize;
    logic [             1:0] arburst;
    logic [             3:0] arcache;
    logic [             2:0] arprot;
    logic [             3:0] arqos;
    logic [ARUSER_WIDTH-1:0] aruser;
    logic                    arlock;
    logic [             3:0] arregion;

    // R channel
    logic [ M_ID_WIDTH-1:0] rid;
    logic [ DATA_WIDTH-1:0] rdata[];
    logic [            1:0] rresp[];
    logic [RUSER_WIDTH-1:0] ruser[];
    logic                  rlast[];

    function new (string name = "slv_rd_item");
        super.new(name);
    endfunction

endclass

`endif
