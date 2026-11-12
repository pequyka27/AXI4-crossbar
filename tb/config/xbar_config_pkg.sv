package xbar_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    
    parameter S_COUNT       = 4;
    parameter M_COUNT       = 4;
    parameter DATA_WIDTH    = 32;
    parameter ADDR_WIDTH    = 32;
    parameter STRB_WIDTH    = DATA_WIDTH/8;
    parameter S_ID_WIDTH    = 8;
    parameter M_ID_WIDTH    = S_ID_WIDTH + $clog2(S_COUNT);
    parameter AWUSER_WIDTH  = 1;
    parameter WUSER_WIDTH   = 1;
    parameter BUSER_WIDTH   = 1;
    parameter ARUSER_WIDTH  = 1;
    parameter RUSER_WIDTH   = 1;

    `include "xbar_cfg.sv"

endpackage
