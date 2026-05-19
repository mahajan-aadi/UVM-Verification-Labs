//=====================================================================
// Project: 4 core MESI cache design
// File Name: system_bus_interface.sv
// Description: Basic system bus interface including arbiter
// Designers: Venky & Suru
//=====================================================================

interface system_bus_interface(input clk);

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    parameter DATA_WID_LV1        = `DATA_WID_LV1       ;
    parameter ADDR_WID_LV1        = `ADDR_WID_LV1       ;
    parameter NUM_CORE            = 4;

    wire [DATA_WID_LV1 - 1 : 0] data_bus_lv1_lv2     ;
    wire [ADDR_WID_LV1 - 1 : 0] addr_bus_lv1_lv2     ;
    wire                        bus_rd               ;
    wire                        bus_rdx              ;
    wire                        lv2_rd               ;
    wire                        lv2_wr               ;
    wire                        lv2_wr_done          ;
    wire                        cp_in_cache          ;
    wire                        data_in_bus_lv1_lv2  ;

    wire                        shared               ;
    wire                        all_invalidation_done;
    wire                        invalidate           ;

    logic [NUM_CORE - 1  : 0]   bus_lv1_lv2_gnt_proc ;
    logic [NUM_CORE - 1  : 0]   bus_lv1_lv2_req_proc ;
    logic [NUM_CORE - 1  : 0]   bus_lv1_lv2_gnt_snoop;
    logic [NUM_CORE - 1  : 0]   bus_lv1_lv2_req_snoop;
    logic                       bus_lv1_lv2_gnt_lv2  ;
    logic                       bus_lv1_lv2_req_lv2  ;

//Assertions
//property that checks that signal_1 is asserted in the previous cycle of signal_2 assertion
    property prop_sig1_before_sig2(signal_1,signal_2);
    @(posedge clk)
        signal_2 |-> $past(signal_1);
    endproperty

//ASSERTION1: lv2_wr_done should not be asserted without lv2_wr being asserted in previous cycle
    assert_lv2_wr_done: assert property (prop_sig1_before_sig2(lv2_wr,lv2_wr_done))
    else
    `uvm_error("system_bus_interface",$sformatf("Assertion assert_lv2_wr_done Failed: lv2_wr not asserted before lv2_wr_done goes high"))

//LAB7: TO-DO: Add 4 assertions at this interface

//ASSERTION2: Processor grant must correspond to a processor request, only one grant at a time
    property prop_gnt_requires_req_and_onehot;
        @(posedge clk)
          (|bus_lv1_lv2_gnt_proc) |-> ((bus_lv1_lv2_gnt_proc & bus_lv1_lv2_req_proc) == bus_lv1_lv2_gnt_proc)
                                       && $onehot(bus_lv1_lv2_gnt_proc);
    endproperty

    assert_gnt_requires_req_and_onehot: assert property (prop_gnt_requires_req_and_onehot)
    else
        `uvm_error("system_bus_interface",$sformatf("Assertion assert_gnt_requires_req_and_onehot Failed: grant without request or multiple grants"))

//ASSERTION3: If system bus returns data, that data must be known
    property prop_bus_data_known;
        @(posedge clk)
          data_in_bus_lv1_lv2 |-> !$isunknown(data_bus_lv1_lv2);
    endproperty

    assert_bus_data_known: assert property (prop_bus_data_known)
    else
        `uvm_error("system_bus_interface",$sformatf("Assertion assert_bus_data_known Failed: data_bus_lv1_lv2 contains X/Z when data_in_bus asserted"))

//ASSERTION4: bus_rd and bus_rdx are mutually exclusive
    property prop_bus_rd_rdx_mutex;
        @(posedge clk)
          not(bus_rd && bus_rdx);
    endproperty

    assert_bus_rd_rdx_mutex: assert property (prop_bus_rd_rdx_mutex)
    else
        `uvm_error("system_bus_interface",$sformatf("Assertion assert_bus_rd_rdx_mutex Failed: bus_rd and bus_rdx asserted simultaneously"))

// ASSERTION5: an L2 read and L2 write should never happen together
    property prop_lv2_rd_wr_mutex;
      @(posedge clk)
        !$isunknown({lv2_rd, lv2_wr}) |-> !(lv2_rd && lv2_wr);
    endproperty

    assert_lv2_rd_wr_mutex: assert property (prop_lv2_rd_wr_mutex)
    else
        `uvm_error("system_bus_interface",$sformatf("Assertion assert_lv2_rd_wr_mutex Failed: lv2_rd and lv2_wr asserted together"))

endinterface
