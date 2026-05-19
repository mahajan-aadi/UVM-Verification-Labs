/*****************************************************************************
� 2005 Cadence Design Systems, Inc. All rights reserved. 
This work may not be copied, modified, re-published, uploaded, executed, or
distributed in any way, in any medium, whether in whole or in part, without
prior written permission from Cadence Design Systems, Inc.
*****************************************************************************/

/*********************************************************/
// MODULE:      APB Example Top-Level
//
// FILE NAME:   top.v
// VERSION:     1.0
// DATE:        Dec 1, 2011
// AUTHOR:      Cadence Design Systems, Inc.
// 
// CODE TYPE:   RTL
//
// DESCRIPTION: APB Master-Slave verification
//
/*********************************************************/

`define TIME_OUT_VAL 20

module top ();

   parameter ABUS_WIDTH = 32;
   parameter DBUS_WIDTH = 32;
   parameter MAX_WAIT_CYCLES_ON = 0;


   parameter ASSOC_LV1              = `ASSOC_LV1              ;
   parameter ASSOC_WID_LV1          = `ASSOC_WID_LV1          ;
   parameter DATA_WID_LV1           = `DATA_WID_LV1           ;
   parameter ADDR_WID_LV1           = `ADDR_WID_LV1           ;
   parameter INDEX_MSB_LV1          = `INDEX_MSB_LV1          ;
   parameter INDEX_LSB_LV1          = `INDEX_LSB_LV1          ;
   parameter TAG_MSB_LV1            = `TAG_MSB_LV1            ;
   parameter TAG_LSB_LV1            = `TAG_LSB_LV1            ;
   parameter OFFSET_MSB_LV1         = `OFFSET_MSB_LV1         ;
   parameter OFFSET_LSB_LV1         = `OFFSET_LSB_LV1         ;
   parameter CACHE_DATA_WID_LV1     = `CACHE_DATA_WID_LV1     ;
   parameter CACHE_TAG_MSB_LV1      = `CACHE_TAG_MSB_LV1      ;
   parameter CACHE_TAG_LSB_LV1      = `CACHE_TAG_LSB_LV1      ;
   parameter CACHE_DEPTH_LV1        = `CACHE_DEPTH_LV1        ;
   parameter CACHE_MESI_MSB_LV1     = `CACHE_MESI_MSB_LV1     ;
   parameter CACHE_MESI_LSB_LV1     = `CACHE_MESI_LSB_LV1     ;
   parameter CACHE_TAG_MESI_WID_LV1 = `CACHE_TAG_MESI_WID_LV1 ;
   parameter MESI_WID_LV1           = `MESI_WID_LV1           ;
   parameter OFFSET_WID_LV1         = `OFFSET_WID_LV1         ;
   parameter LRU_VAR_WID_LV1        = `LRU_VAR_WID_LV1        ;
   parameter NUM_OF_SETS_LV1        = `NUM_OF_SETS_LV1        ;
   parameter TAG_WID_LV1            = `TAG_WID_LV1            ;
   parameter IL_DL_ADDR_BOUND_LV1   = `IL_DL_ADDR_BOUND       ;

   parameter ASSOC_LV2              = `ASSOC_LV2              ;
   parameter ASSOC_WID_LV2          = `ASSOC_WID_LV2          ;
   parameter DATA_WID_LV2           = `DATA_WID_LV2           ;
   parameter ADDR_WID_LV2           = `ADDR_WID_LV2           ;
   parameter INDEX_MSB_LV2          = `INDEX_MSB_LV2          ;
   parameter INDEX_LSB_LV2          = `INDEX_LSB_LV2          ;
   parameter TAG_MSB_LV2            = `TAG_MSB_LV2            ;
   parameter TAG_LSB_LV2            = `TAG_LSB_LV2            ;
   parameter OFFSET_MSB_LV2         = `OFFSET_MSB_LV2         ;
   parameter OFFSET_LSB_LV2         = `OFFSET_LSB_LV2         ;
   parameter CACHE_DATA_WID_LV2     = `CACHE_DATA_WID_LV2     ;
   parameter CACHE_TAG_MSB_LV2      = `CACHE_TAG_MSB_LV2      ;
   parameter CACHE_TAG_LSB_LV2      = `CACHE_TAG_LSB_LV2      ;
   parameter CACHE_DEPTH_LV2        = `CACHE_DEPTH_LV2        ;
   parameter CACHE_MESI_MSB_LV2     = `CACHE_MESI_MSB_LV2     ;
   parameter CACHE_MESI_LSB_LV2     = `CACHE_MESI_LSB_LV2     ;
   parameter CACHE_TAG_MESI_WID_LV2 = `CACHE_TAG_MESI_WID_LV2 ;
   parameter MESI_WID_LV2           = `MESI_WID_LV2           ;
   parameter OFFSET_WID_LV2         = `OFFSET_WID_LV2         ;
   parameter TAG_WID_LV2            = `TAG_WID_LV2            ;
   
   reg                      pclk;      // Clock
   reg                      presetn;   // Reset
   wire                     psel;      // Master select line
   wire                     penable;   // Master enable signal
   wire [ABUS_WIDTH-1:0]    paddr;     // Master address
   wire                     pwrite;    // Master write request
   wire [DBUS_WIDTH-1:0]    pwdata;    // Master write data
   wire [DBUS_WIDTH-1:0]    prdata;    // Slave read data
   reg                      sys_ready_i;     // System Transfer ready for Master
   reg  [ABUS_WIDTH-1:0]    sys_addr_i;      // System Transfer address for Master
   reg  [DBUS_WIDTH-1:0]    sys_data_i;      // System Transfer data for Master write data or read compare data
   reg                      sys_write_i;     // System Transfer type (1=Write 0=Read
   
   reg                      lv2_rd;
   reg                      lv2_rd_reg;
   reg                      lv2_rd_ps;
   reg                      lv2_rd_px;
   reg                      lv2_rd_pe;
   reg                      lv2_wr;
   reg                      lv2_wr_reg;
   reg                      lv2_wren;
   reg                      cp_in_cache;
   reg                      cp_in_cache_reg;
   reg                      cp_in_cacheen;


   // PART 1: TO-DO: 1.1 - Create an instance of the lv2_apb_interface namely inst_lv2_apb_if and connect this to the instance of lv2_apb3_monitor/checker
   
   // Instantiate the LV2 APB interface

   lv2_apb_interface inst_lv2_apb_if();
   // END

   // Assign internal signals of the LV2 APB interface
   // NOTE!! Uncomment out the below 9 "assign" statements AFTER completing TO-DO: 1.1
   assign inst_lv2_apb_if.presetn      = inst_cache_lv1_ip.presetn;
   assign inst_lv2_apb_if.paddr        = inst_cache_lv1_ip.paddr_lv2;
   assign inst_lv2_apb_if.psel         = inst_cache_lv1_ip.psel_lv2;
   assign inst_lv2_apb_if.penable      = inst_cache_lv1_ip.penable_lv2;
   assign inst_lv2_apb_if.pwrite       = inst_cache_lv1_ip.pwrite_lv2;
   assign inst_lv2_apb_if.pwdata       = inst_cache_lv1_ip.pwdata_lv2;
   assign inst_lv2_apb_if.pready       = inst_cache_lv1_ip.pready_lv2;
   assign inst_lv2_apb_if.prdata       = inst_cache_lv1_ip.prdata_lv2;
   assign inst_lv2_apb_if.pslverr      = inst_cache_lv1_ip.pslverr_lv2;


   // Instance of the APB master ; Users can instantiate their own Master RTL design
   apb_master # (
     
   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH)
   )
   apbMaster (
       .pclk_i(pclk),
       .presetn_i(presetn),
       .sys_ready_i(sys_ready_i),
       .sys_addr_i(sys_addr_i),
       .sys_data_i(sys_data_i),
       .sys_write_i(sys_write_i),
       .prdata_i(prdata),
       .pready_i(pready),
       .paddr_o(paddr),
       .pwrite_o(pwrite),
       .pwdata_o(pwdata),
       .penable_o(penable),
       .pslverr_i(pslverr),
       .psel_o(psel)
   );

   
   // Instance of the APB ABVIP Monitor
   apb3_monitor #(
   
   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH),
   .MAX_WAIT_CYCLES_ON(MAX_WAIT_CYCLES_ON),
   .COVERAGE_ON(1),
   .COVERGROUPS_ON(1),
   .RST_CHECKS_ON(0),
   .RECM_CHECKS_ON(1),
   .XCHECKS_ON(0)

   )
   apb_checker ( 
   
   .pclk(pclk),
   .presetn(presetn),
   .paddr(paddr),
   .psel(psel),
   .penable(penable),
   .pwrite(pwrite),
   .pwdata(pwdata),
   .pready(pready),
   .prdata(prdata),
   .pslverr(pslverr)
   );


   // PART 1: TO-DO: 1.1 - Create an instance of lv2_apb3_monitor and attach it to the interface instance inst_lv2_apb_if.
   // Instantiate the LV2 APB ABVIP Monitor - Use the file rtl/lv2_apb3_monitor.sv
   lv2_apb3_monitor #(

   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH),
   .MAX_WAIT_CYCLES_ON(MAX_WAIT_CYCLES_ON),
   .COVERAGE_ON(1),
   .COVERGROUPS_ON(1),
   .RST_CHECKS_ON(0),
   .RECM_CHECKS_ON(1),
   .XCHECKS_ON(0)

   )
   lv2_apb_checker (

   .pclk(pclk),
   .presetn(inst_lv2_apb_if.presetn),
   .paddr(inst_lv2_apb_if.paddr),
   .psel(inst_lv2_apb_if.psel),
   .penable(inst_lv2_apb_if.penable),
   .pwrite(inst_lv2_apb_if.pwrite),
   .pwdata(inst_lv2_apb_if.pwdata),
   .pready(inst_lv2_apb_if.pready),
   .prdata(inst_lv2_apb_if.prdata),
   .pslverr(inst_lv2_apb_if.pslverr)
   );

















   // END PART 1


   // Instance of cache_lv1_ip
   cache_lv1_ip #(
                            .ASSOC(ASSOC_LV1),
                            .ASSOC_WID(ASSOC_WID_LV1),
                            .DATA_WID(DATA_WID_LV1),
                            .ADDR_WID(ADDR_WID_LV1),
                            .INDEX_MSB(INDEX_MSB_LV1),
                            .INDEX_LSB(INDEX_LSB_LV1),
                            .TAG_MSB(TAG_MSB_LV1),
                            .TAG_LSB(TAG_LSB_LV1),
                            .OFFSET_MSB(OFFSET_MSB_LV1),
                            .OFFSET_LSB(OFFSET_LSB_LV1),
                            .CACHE_DATA_WID(CACHE_DATA_WID_LV1),
                            .CACHE_TAG_MSB(CACHE_TAG_MSB_LV1),
                            .CACHE_TAG_LSB(CACHE_TAG_LSB_LV1),
                            .CACHE_DEPTH(CACHE_DEPTH_LV1),
                            .CACHE_MESI_MSB(CACHE_MESI_MSB_LV1),
                            .CACHE_MESI_LSB(CACHE_MESI_LSB_LV1),
                            .CACHE_TAG_MESI_WID(CACHE_TAG_MESI_WID_LV1),
                            .MESI_WID(MESI_WID_LV1),
                            .OFFSET_WID(OFFSET_WID_LV1),
                            .LRU_VAR_WID(LRU_VAR_WID_LV1),
                            .NUM_OF_SETS(NUM_OF_SETS_LV1),
                            .TAG_WID(TAG_WID_LV1),
                            .IL_DL_ADDR_BOUND(IL_DL_ADDR_BOUND_LV1),
                            .ASSOC_LV2(ASSOC_LV2),
                            .ASSOC_WID_LV2(ASSOC_WID_LV2),
                            .DATA_WID_LV2(DATA_WID_LV2),
                            .ADDR_WID_LV2(ADDR_WID_LV2),
                            .INDEX_MSB_LV2(INDEX_MSB_LV2),
                            .INDEX_LSB_LV2(INDEX_LSB_LV2),
                            .TAG_MSB_LV2(TAG_MSB_LV2),
                            .TAG_LSB_LV2(TAG_LSB_LV2),
                            .OFFSET_MSB_LV2(OFFSET_MSB_LV2),
                            .OFFSET_LSB_LV2(OFFSET_LSB_LV2),
                            .CACHE_DATA_WID_LV2(CACHE_DATA_WID_LV2),
                            .CACHE_TAG_MSB_LV2(CACHE_TAG_MSB_LV2),
                            .CACHE_TAG_LSB_LV2(CACHE_TAG_LSB_LV2),
                            .CACHE_DEPTH_LV2(CACHE_DEPTH_LV2),
                            .CACHE_MESI_MSB_LV2(CACHE_MESI_MSB_LV2),
                            .CACHE_MESI_LSB_LV2(CACHE_MESI_LSB_LV2),
                            .CACHE_TAG_MESI_WID_LV2(CACHE_TAG_MESI_WID_LV2),
                            .MESI_WID_LV2(MESI_WID_LV2),
                            .OFFSET_WID_LV2(OFFSET_WID_LV2),
                            .TAG_WID_LV2(TAG_WID_LV2)
                  )
                    inst_cache_lv1_ip (
                                                    .pclk(pclk),
                                                    .presetn(presetn),
                                                    .paddr(paddr),
                                                    .psel(psel),
                                                    .penable(penable),
                                                    .pwrite(pwrite),
                                                    .pwdata(pwdata),
                                                    .pready(pready),
                                                    .prdata(prdata),
                                                    .pslverr(pslverr),
                                                    .lv2_rd_ps(lv2_rd_ps),
                                                    .lv2_rd_pe(lv2_rd_pe),
                                                    .lv2_wren(lv2_wren),
                                                    .cp_in_cacheen(cp_in_cacheen),
                                                    .lv2_rd(lv2_rd),
                                                    .lv2_wr(lv2_wr),
                                                    .cp_in_cache(cp_in_cache)
                                      );

    // lv2_rd_ps generation
    always @(posedge pclk) begin
        lv2_rd_reg = inst_cache_lv1_ip.lv2_rd;
        lv2_rd_ps = lv2_rd_reg;
    end

    // lv2_rd_pe generation
    always @(posedge pclk) begin
        lv2_rd_px = inst_cache_lv1_ip.lv2_rd_ps;
        lv2_rd_pe = lv2_rd_px;
    end

    // lv2_wren generation
    always @(posedge pclk) begin
        lv2_wr_reg = inst_cache_lv1_ip.lv2_wr;
        lv2_wren = lv2_wr_reg;
    end

    // cp_in_cacheen generation
    always @(posedge pclk) begin
        cp_in_cache_reg = inst_cache_lv1_ip.cp_in_cache;
        cp_in_cacheen = cp_in_cache_reg;
    end


   // PART 2: Single Task for write and read with TIMEOUT and waiting for pready assertion to complete the task
   // Generic APB Master Slave Transaction

   task automatic apb_master_slave_trans(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

            // start timer and wait for pready assertion
            fork: timer_and_wait
                @(posedge pready);
                begin: time_out_check
                    repeat(`TIME_OUT_VAL) @(posedge pclk);
                end
            join_any: timer_and_wait

            // pready assertion occured or timed out
            if(pready !== 1'b1) begin
              $error("ERROR! APB Master Slave Transaction TIME-OUT without pready assertion!!");
            end
            @(posedge pclk);
            disable fork;

            // wait till pready goes low to indicate end of transaction
            // or for another clock if the transaction timed out
            @(negedge pready or posedge pclk);
            @(posedge pclk);

   endtask


   // END PART 2


   // PART 3: 
   // TO-DO: 3 - Write a Single Task similar to above task for write and read with TIMEOUT and holds off sys_ready_i deassertion till after pready assertion.



task automatic apb_master_slave_trans_dly(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read);

                 sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            //#20  sys_ready_i <= 1'b0;

	    @(posedge pclk);
	    @(posedge pclk);
	    //sys_ready_i <= 1'b0;
	    

            // start timer and wait for pready assertion
            fork: timer_and_wait2
                @(posedge pready);
                begin: time_out_check
		//	sys_ready_i <= 1'b0;
                    repeat(`TIME_OUT_VAL) @(posedge pclk);
		    sys_ready_i <= 1'b0;
                end
            join_any: timer_and_wait2

	    //sys_ready_i <= 1'b0;

            // pready assertion occured or timed out
            if(pready !== 1'b1) begin
//		sys_ready_i <= 1'b0;
              $error("ERROR! APB Master Slave Transaction TIME-OUT without pready assertion!!");
            end
            @(posedge pclk);
            disable fork;

            // wait till pready goes low to indicate end of transaction
            // or for another clock if the transaction timed out
            @(negedge pready or posedge pclk);
            @(posedge pclk);

endtask













   // END PART 3

   // Clock Modeling
    initial begin
        pclk      = 1'b1;
        forever
            #5 pclk = ~pclk;
    end

   // Checker for verifying the read data
   initial begin
     forever begin
         @(posedge pclk);
         if(pready) begin
           if(psel && penable && !pwrite) begin
             // Checks whether the read data is the intended data
             if(!(prdata == sys_data_i)) begin
               $error("ERROR! Data Read and Data supposed to be read are different");
             end
           end
         end
      end
   end

   initial begin
         drive();
   end

   task drive();

     presetn     = 1'b0;
     sys_ready_i = 1'b0;
     sys_addr_i  = 32'h00000000;
     sys_data_i  = 32'h00000000;
     sys_write_i = 1'b0;

#15  presetn     = 1'b1;
     sys_ready_i = 1'b0;
     sys_addr_i  = 32'h00000000;
     sys_data_i  = 32'h00000000;
     sys_write_i = 1'b0;

    // PART 2: TO-DO: 2 - Add 2 Read operations below to the addresses used in the Write operations using the task in PART 2 - 

    `ifdef TEST1

      apb_master_slave_trans(1'b1, 32'h87654321, 32'h9abcdef0, 1'b1);
      apb_master_slave_trans(1'b1, 32'h9abcdef0, 32'h87654321, 1'b1);

	apb_master_slave_trans(1'b1, 32'h87654321, 32'h9abcdef0, 1'b0);
	apb_master_slave_trans(1'b1, 32'h9abcdef0, 32'h87654321, 1'b0);

      $display("LAB4: TO-DO: 1&2 - Test Case 1 finished at time %t", $time());

    `endif



    `ifdef TEST2
      // PART 3: TO-DO: 3 Write test cases to do a write and a read operation to test whether the coverpoint is being covered or not -


// Write using delayed task
apb_master_slave_trans_dly(1'b1, 32'h87654321, 32'hdeadbeef, 1'b1);

// Read using normal task
apb_master_slave_trans_dly(1'b1, 32'h87654321, 32'hdeadbeef, 1'b0);

      // A Write to Icache space to trigger TimeOut error
      apb_master_slave_trans(1'b1, 32'h12345678, 32'hbeefdead, 1'b1);

      //
      
      $display("LAB4: TO-DO: 3 - Test Case 2 finished at time %t", $time());

    `endif

     sys_ready_i = 1'b0;
     sys_addr_i  = 32'h00000000;
     sys_data_i  = 32'h00000000;
     sys_write_i = 1'b0;

   endtask

endmodule
