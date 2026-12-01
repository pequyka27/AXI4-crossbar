`ifndef XBAR_CONFIG_PKG_SV
`define XBAR_CONFIG_PKG_SV

package xbar_config_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    
    parameter S_COUNT            = 4;
    parameter M_COUNT            = 4;
    parameter DATA_WIDTH         = 32;
    parameter ADDR_WIDTH         = 32;
    parameter STRB_WIDTH         = DATA_WIDTH/8;
    parameter S_ID_WIDTH         = 8;
    parameter M_ID_WIDTH         = S_ID_WIDTH + $clog2(S_COUNT);
    parameter AWUSER_WIDTH       = 1;
    parameter WUSER_WIDTH        = 1;
    parameter BUSER_WIDTH        = 1;
    parameter ARUSER_WIDTH       = 1;
    parameter RUSER_WIDTH        = 1;
    //user-defined
    parameter SLV_ADDR_WIDTH     = 24;
    parameter MAX_WR_OUTSTANDING = 8;
    parameter MAX_RD_OUTSTANDING = 8;

    typedef enum {ID_POOL, ID_INCR, ID_RAND}                               id_mode_e;
    typedef enum {ADDR_RAND_SLV, ADDR_TARGET_SLV, ADDR_DECERR, ADDR_RANGE} addr_mode_e;
    typedef enum {SIZE_FULL, SIZE_NARROW, SIZE_RAND}                       size_mode_e;
    typedef enum {BURST_INCR, BURST_FIXED, BURST_WRAP, BURST_RAND}         burst_mode_e;
    typedef enum {STRB_FULL, STRB_SPARSE, STRB_NONZERO}                    strb_mode_e;
    typedef enum {DATA_RAND, DATA_INCR, DATA_FIXED}                        data_mode_e;
    typedef enum {SKEW_ALIGNED, SKEW_AW_FIRST, SKEW_W_FIRST, SKEW_RAND}    skew_mode_e;
    typedef enum {B_PROACTIVE, B_REACTIVE, B_RAND}                         bready_mode_e;

    `include "xbar_cfg.sv"

endpackage

`endif
