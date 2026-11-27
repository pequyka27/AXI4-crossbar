`ifndef MST_RD_ITEM_SV
`define MST_RD_ITEM_SV

class mst_rd_item extends uvm_sequence_item;
    `uvm_object_utils(mst_rd_item)

    // AR channel
    rand logic [  S_ID_WIDTH-1:0] arid;
    rand logic [  ADDR_WIDTH-1:0] araddr;
    rand logic [             7:0] arlen;
    rand logic [             2:0] arsize;
    rand logic [             1:0] arburst;
    rand logic [             3:0] arcache;
    rand logic [             2:0] arprot;
    rand logic [             3:0] arqos;
    rand logic [ARUSER_WIDTH-1:0] aruser;
    rand logic                    arlock;

    // R channel
    logic [ S_ID_WIDTH-1:0] rid;
    logic [ DATA_WIDTH-1:0] rdata[];
    logic [            1:0] rresp[];
    logic [RUSER_WIDTH-1:0] ruser[];
    logic                  rlast[];

    function new (string name = "mst_rd_item");
        super.new(name);
    endfunction

endclass

`endif
