`ifndef XBAR_CFG
`define XBAR_CFG

class xbar_cfg extends uvm_object;
    `uvm_object_utils(xbar_cfg)

    rand bready_mode_e mst_bready_mode [S_COUNT];
    constraint c_bready_mode_default {
        foreach (mst_bready_mode[i]) soft mst_bready_mode[i] == B_PROACTIVE;
    }

    bit [ADDR_WIDTH-1:0] slv_base_addr[M_COUNT];
    bit [ADDR_WIDTH-1:0] slv_high_addr[M_COUNT];

    uvm_active_passive_enum is_active_mst[S_COUNT];
    uvm_active_passive_enum is_active_slv[M_COUNT];

    function new (string name = "xbar_cfg");
        super.new(name);
    endfunction

endclass

`endif
