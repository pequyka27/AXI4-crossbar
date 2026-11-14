`ifndef MST_WR_BASE_SEQ_SV
`define MST_WR_BASE_SEQ_SV

class mst_wr_base_seq extends uvm_sequence #(mst_wr_item);
    `uvm_object_utils(mst_wr_base_seq)

    rand int unsigned num_item;

    function new (string name = "mst_wr_base_seq");
        super.new(name);
    endfunction

    virtual task body();

    endtask
endclass

`endif
