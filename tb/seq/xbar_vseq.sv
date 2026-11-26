`ifndef XBAR_VSEQ_SV
`define XBAR_VSEQ_SV

class xbar_vseq extends uvm_sequence;
    `uvm_object_utils(xbar_vseq)
    `uvm_declare_p_sequencer(xbar_vsqr)

    rand bit rd_en [S_COUNT];
    rand bit wr_en [S_COUNT];

    // mst_rd_base_seq rd_seq [S_COUNT];
    mst_wr_base_seq wr_seq [S_COUNT];

    constraint c_default {
        foreach (rd_en[i]) soft rd_en[i] == 1'b1;
        foreach (wr_en[i]) soft wr_en[i] == 1'b1;
    }
    

    function new (string name = "xbar_vseq");
        super.new(name);
    endfunction

    virtual task body ();
        for (int i = 0; i < S_COUNT; i++) begin
            // if (rd_en[i]) begin
            //     rd_seq[i] = mst_rd_base_seq::type_id::create($sformatf("rd_seq_%0d", i));
                
            //     if (!rd_seq[i].randomize()) begin
            //         `uvm_fatal("RAND", $sformatf("rd_seq[%0d] randomized failed", i));
            //     end
            // end

            if (wr_en[i]) begin
                wr_seq[i] = mst_wr_base_seq::type_id::create($sformatf("wr_seq_%0d", i));
                
                if (!wr_seq[i].randomize()) begin
                    `uvm_fatal("RAND", $sformatf("wr_seq[%0d] randomized failed", i));
                end
            end
        end

        fork
            begin
                for (int i = 0; i < S_COUNT; i++) begin
                    automatic int j = i;

                    fork
                        begin
                            // if (rd_en[j]) begin
                            //     rd_seq[j].start(p_sequencer.rd_sqr[j]);
                            // end
                        end
                        begin
                            if (wr_en[j]) begin
                                wr_seq[j].start(p_sequencer.wr_sqr[j]);
                            end
                        end
                    join_none
                end

                wait fork;
            end
        join
    endtask

endclass

`endif
