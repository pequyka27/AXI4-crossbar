`ifndef BASE_TEST_SV
`define BASE_TEST_SV

class base_test extends uvm_test;
    `uvm_component_utils(base_test)

    xbar_cfg cfg;
    xbar_env env;
    xbar_vseq vseq;

    function new (string name = "base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual function void build_phase (uvm_phase phase);
        bit [ADDR_WIDTH-1:0] region_size = (1 << SLV_ADDR_WIDTH);

        super.build_phase(phase);

        cfg = xbar_cfg::type_id::create("cfg");
        if (!cfg.randomize()) begin
            `uvm_fatal("RAND", "cfg randomize failed")
        end

        foreach (cfg.is_active_mst[i]) cfg.is_active_mst[i] = UVM_ACTIVE;
        for (int i = 0; i < M_COUNT; i++) begin
            cfg.slv_base_addr[i] = (i*region_size);
            cfg.slv_high_addr[i] = (i+1)*region_size - 1;
            cfg.is_active_slv[i] = UVM_ACTIVE;
        end

        uvm_config_db #(xbar_cfg)::set(this, "env", "cfg", cfg);

        env = xbar_env::type_id::create("env", this);
        vseq = xbar_vseq::type_id::create("vseq");
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);

        uvm_top.print_topology();
        uvm_top.set_report_max_quit_count(10);
    endfunction

    virtual task run_phase (uvm_phase phase);
        super.run_phase(phase);

        phase.raise_objection(this);

        if (!vseq.randomize()) begin
            `uvm_fatal("RAND", "vseq randomize failed")
        end

        `uvm_info(get_type_name(), $sformatf("Starting %s...", get_type_name()), UVM_MEDIUM)

        fork
            begin
                vseq.start(env.vsqr);
                `uvm_info(get_type_name(), $sformatf("%s finished!", get_type_name()), UVM_MEDIUM)
            end
            begin
                #(TIMEOUT);
                `uvm_fatal("TIMEOUT","Item transfer did not finish")
            end
        join_any
        disable fork;
        
        #100ns;

        phase.drop_objection(this);
    endtask
endclass

`endif
