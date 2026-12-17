`ifndef MST_WR_ITEM_SV
`define MST_WR_ITEM_SV

class mst_wr_item extends uvm_sequence_item;
    `uvm_object_utils(mst_wr_item)

    int unsigned                         mst_id;
    //AW channel
    rand logic        [  S_ID_WIDTH-1:0] awid;
    rand logic        [  ADDR_WIDTH-1:0] awaddr;
    rand logic        [             7:0] awlen;
    rand logic        [             2:0] awsize;
    rand logic        [             1:0] awburst;
    rand logic        [             3:0] awcache;
    rand logic        [             2:0] awprot;
    rand logic        [             3:0] awqos;
    rand logic        [AWUSER_WIDTH-1:0] awuser;
    rand logic                           awlock;
    rand int unsigned                    awdelay;
    //W channel
    rand logic        [  DATA_WIDTH-1:0] wdata  [];
    rand logic        [  STRB_WIDTH-1:0] wstrb  [];
    rand logic        [ WUSER_WIDTH-1:0] wuser  [];
    rand int unsigned                    wdelay [];
    //B channel
    rand int unsigned                    bdelay;
    logic             [  S_ID_WIDTH-1:0] bid;
    logic             [           2-1:0] bresp;
    logic             [ BUSER_WIDTH-1:0] buser;
    

    constraint c_burst_size {
        awsize <=  $clog2(DATA_WIDTH/8);
    }
    constraint c_wrap {
        if (awburst == BURST_WRAP) {
            awlen inside {8'd1, 8'd3, 8'd7, 8'd15};
            (awaddr & ((1<<awsize) -1)) == '0;
        }
    }
    constraint c_4k_boundary {
        ({1'b0,awaddr[11:0]} + ((awlen + 1) * (1 << awsize))) <= 13'h1000;
    }
    constraint c_payload_size {
        wdata.size()  == awlen + 1;
        wstrb.size()  == awlen + 1;
        wuser.size()  == awlen + 1;
        wdelay.size() == awlen + 1;
    }
    constraint c_valid_burst {
        awburst != 2'b11;
    }

    constraint c_valid_cache {
        if (!awcache[1]) awcache[3:2] == 2'b00;
    }

    constraint c_default_delay {
        soft awdelay inside {[0:10]};
        foreach (wdelay[i]) soft wdelay[i] inside {[0:10]};
        soft bdelay  inside {[0:10]};
    }

    function new (string name = "mst_wr_item");
        super.new(name);
    endfunction

endclass

`endif
