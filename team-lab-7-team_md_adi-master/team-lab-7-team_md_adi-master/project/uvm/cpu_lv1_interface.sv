//=====================================================================
// Project: 4 core MESI cache design
// File Name: cpu_lv1_interface.sv
// Description: Basic CPU-LV1 interface with assertions
// Designers: Venky & Suru
//=====================================================================


interface cpu_lv1_interface(input clk);

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    parameter DATA_WID_LV1           = `DATA_WID_LV1       ;
    parameter ADDR_WID_LV1           = `ADDR_WID_LV1       ;

    reg   [DATA_WID_LV1 - 1   : 0] data_bus_cpu_lv1_reg    ;

    wire  [DATA_WID_LV1 - 1   : 0] data_bus_cpu_lv1        ;
    logic [ADDR_WID_LV1 - 1   : 0] addr_bus_cpu_lv1        ;
    logic                          cpu_rd                  ;
    logic                          cpu_wr                  ;
    logic                          cpu_rden                ;
    logic                          cpu_wren                ;
    logic                          cpu_wr_done             ;
    logic                          data_in_bus_cpu_lv1     ;

    assign data_bus_cpu_lv1 = data_bus_cpu_lv1_reg ;

    // initialization
    initial begin
      cpu_rd   = 1'b0;
      cpu_wr   = 1'b0;
      cpu_rden = 1'b0;
      cpu_wren = 1'b0;
    end

//Assertions
//ASSERTION1: cpu_wr and cpu_rd should not be asserted at the same clock cycle
    property prop_simult_cpu_wr_rd;
        @(posedge clk)
          not(cpu_rd && cpu_wr);
    endproperty

    assert_simult_cpu_wr_rd: assert property (prop_simult_cpu_wr_rd)
    else
        `uvm_error("cpu_lv1_interface",$sformatf("Assertion assert_simult_cpu_wr_rd Failed: cpu_wr and cpu_rd asserted simultaneously"))

//LAB7 : TO-DO: Add 4 assertions at this interface

//ASSERTION2: Single read response is only legal during a read request
    property prop_rd_response_during_rd_req;
        @(posedge clk)
          data_in_bus_cpu_lv1 |-> cpu_rden;
    endproperty

    assert_rd_response_during_rd_req: assert property (prop_rd_response_during_rd_req)
    else
        `uvm_error("cpu_lv1_interface",$sformatf("Assertion assert_rd_response_during_rd_req Failed: data_in_bus_cpu_lv1 asserted without cpu_rd"))

//ASSERTION3: If read response is valid, returned data must be known
    property prop_rd_data_known;
        @(posedge clk)
          data_in_bus_cpu_lv1 |-> !$isunknown(data_bus_cpu_lv1);
    endproperty

    assert_rd_data_known: assert property (prop_rd_data_known)
    else
        `uvm_error("cpu_lv1_interface",$sformatf("Assertion assert_rd_data_known Failed: data_bus_cpu_lv1 contains X/Z during valid read response"))

// ASSERTION4: after a read request, read-enable should assert next cycle
    property prop_rd_to_rden;
        @(posedge clk)
          cpu_rd |=> cpu_rden;
    endproperty

    assert_rd_to_rden: assert property (prop_rd_to_rden)
    else
        `uvm_error("cpu_lv1_interface",$sformatf("Assertion assert_rd_to_rden Failed: cpu_rden did not follow cpu_rd"))

//ASSERTION5: Whenever a CPU request is active, address must be known
    property prop_addr_known_on_req;
        @(posedge clk)
          (cpu_rd || cpu_wr) |-> !$isunknown(addr_bus_cpu_lv1);
    endproperty

    assert_addr_known_on_req: assert property (prop_addr_known_on_req)
    else
        `uvm_error("cpu_lv1_interface",$sformatf("Assertion assert_addr_known_on_req Failed: addr_bus_cpu_lv1 contains X/Z during active CPU request"))

endinterface
