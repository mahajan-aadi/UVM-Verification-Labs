//=====================================================================
// Project: 4 core MESI cache design
// File Name: lv2_apb_interface.sv
// Description: Basic LV2-LV1 APB interface with assertions
// Designers: MDQ
//=====================================================================

interface lv2_apb_interface(input pclk);

    //import uvm_pkg::*;
    //`include "uvm_macros.svh"

    parameter DATA_WID_LV1           = 32                  ;
    parameter ADDR_WID_LV1           = 32                  ;

    logic                          presetn                 ;
    logic [ADDR_WID_LV1 - 1   : 0] paddr                   ;
    logic                          psel                    ;
    logic                          penable                 ;
    logic                          pwrite                  ;
    logic [DATA_WID_LV1 - 1   : 0] pwdata                  ;
    logic                          pready                  ;
    logic [DATA_WID_LV1 - 1   : 0] prdata                  ;
    logic                          pslverr                 ;

    // presetn generation
    //initial begin
    //    presetn = 1'b0;
    //    #10 presetn = 1'b1;
    //end

    // Assertions


endinterface
