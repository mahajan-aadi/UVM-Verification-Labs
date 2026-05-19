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

module top ();

   // PART 1 - Contains the parameter and variable declarations

   parameter ABUS_WIDTH = 32;
   parameter DBUS_WIDTH = 32;
   parameter MAX_WAIT_CYCLES_ON = 0;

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
   
   reg [ABUS_WIDTH-1:0] checker_addr;
   reg [DBUS_WIDTH-1:0] checker_data;
   reg checker_enable;

   // END PART 1



   // PART 2 - Contains the module instantiations, e.g. apb_master, apb3_slave and apb3_monitor instantiations
   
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

   // Instance of the APB ABVIP Slave (Memory)
   apb3_slave #(

   .ABUS_WIDTH(ABUS_WIDTH),
   .DBUS_WIDTH(DBUS_WIDTH)

   )
   apb_memory (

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



   // END PART 2
   
   // PART 3 - Contains the different write, read and drive task definitions


   // Write task used to do write operations - write_read = 1'b1 = sys_write_i
   task automatic master_slave_write(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read );

            #20  sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;

   endtask


   // Read task used to do read oeprations - write_read = 1'b0
   // TO-DO: 1 Write a Read Task similar to the write task which takes 4 clk cycles to complete the operation which is same as the write task
   
   task automatic master_slave_read(reg sys_ready_task, reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, reg write_read);

            #20  sys_ready_i <= sys_ready_task;
                 sys_addr_i  <= addr_task;
                 sys_data_i  <= data_task;
                 sys_write_i <= write_read;

            #20  sys_ready_i <= 1'b0;
   endtask




   //


   // Write task that can cover the tran_access_setup coverpoint
   // TO-DO: 2.2 Delay sys_ready for Write op to cover access_setup state.
   
	task automatic master_slave_write_cp(reg sys_ready_task,reg [ABUS_WIDTH-1 : 0]addr_task, reg [DBUS_WIDTH-1 : 0]data_task, input reg write_read);

		#20  sys_ready_i <= sys_ready_task;
		sys_addr_i  <= addr_task;
    		sys_data_i  <= data_task; 
    		sys_write_i <= write_read;

    		#20 sys_ready_i <= 1'b1;  // extend SETUP

    		#20 sys_ready_i <= 1'b0;  // complete

	endtask

   //


   // Clock Modeling
   initial begin
       pclk      = 1'b1;
       forever
           #5 pclk = ~pclk;
   end


   // Checker that checks whether the data read is the correct data
   // TO-DO: 3 Checker for verifying the read data
   initial begin      
	forever begin
		#5;
		if(sys_write_i == 1'b0 && psel && penable && checker_enable ) begin
			if(prdata!==checker_data)
				$display("ERROR! Data Read and Data supposed to be read are different");
		end
	end





   end

   //

   initial begin
         drive();
   end


   // Drive task is the task where we provide stimulus to the write and read tasks
   task drive();

          presetn     <= 1'b0;
          sys_ready_i <= 1'b0;
          sys_addr_i  <= 32'h0;
          sys_data_i  <= 32'h0;
          sys_write_i <= 1'b0;

      #15 presetn     <= 1'b1;

      // This test does 2 write operations
      // A: 0x12345678, D: 0x9abcdef0
      // A: 0x9abcdef0, A: 0x12345678
      `ifdef TEST1

        master_slave_write(1'b1, 32'h12345678, 32'h9abcdef0, 1'b1);
        master_slave_write(1'b1, 32'h9abcdef0, 32'h12345678, 1'b1);

        $display("LAB2: PART1: Test Case 1 finished at time %t", $time());

      `endif

      // TO-DO: 2.1 - Write test cases to do two Read operations
      `ifdef TEST2

        master_slave_read(1'b1, 32'h12345678, 32'h9abcdef0, 1'b0);
	master_slave_read(1'b1, 32'h9abcdef0, 32'h12345678, 1'b0);



        $display("LAB2: TO-DO 2.1: Test Case 2 finished at time %t", $time());

      `endif

      //

      // TO-DO: 2.2 Write test cases to Test access_setup state with Write and read operations.
      `ifdef TEST3
	master_slave_write_cp(1'b1, 32'h9abcdef0, 32'h12345678, 1'b1);
        master_slave_read(1'b1, 32'h9abcdef0, 32'h12345678, 1'b0);


        $display("LAB2: TO-DO 2.2: Test Case 3 finished at time %t", $time());

      `endif

      //
	  
      // TO-DO: 3 - Write test cases to test the checkers change the data in read operation
      `ifdef TEST4

	checker_enable = 1; 
    master_slave_write(1'b1, 32'h12345678, 32'h9abcdef0, 1'b1);

    #20;  // let write complete

    // Set checker values dynamically
    checker_addr = 32'h12345678;
    checker_data = 32'h9abcdef0;  // intentionally wrong to trigger checker

    // Then do a read that will trigger the checker
    master_slave_read(1'b1, 32'h12345678, 32'h9abcdef0, 1'b0);



        
        $display("LAB2: TO-DO 3: Test Case 4 finished at time%t", $time());
        
	checker_enable = 0;
      `endif

      //
// TO-DO: 5 - Write scenarios to test the assertions

      // TEST5_1: Covers assertions 1, 5, 7, 8 (write data valid, penable follows psel,
      //          penable deassert, write sequence)
      `ifdef TEST5_1
        master_slave_write(1'b1, 32'h00000100, 32'hDEADBEEF, 1'b1);
        master_slave_write(1'b1, 32'h00000200, 32'hCAFEBABE, 1'b1);
        master_slave_write(1'b1, 32'h00000300, 32'h12345678, 1'b1);
        $display("LAB2: TO-DO 5: Test Case 5_1 finished at time %t", $time());
      `endif

      // TEST5_2: Covers assertions 2, 5, 7, 9 (read data valid, penable follows psel,
      //          penable deassert, read sequence) - writes first for valid data
      `ifdef TEST5_2
        master_slave_write(1'b1, 32'h00000400, 32'hAAAAAAAA, 1'b1);
        master_slave_write(1'b1, 32'h00000500, 32'h55555555, 1'b1);
        master_slave_read(1'b1, 32'h00000400, 32'hAAAAAAAA, 1'b0);
        master_slave_read(1'b1, 32'h00000500, 32'h55555555, 1'b0);
        $display("LAB2: TO-DO 5: Test Case 5_2 finished at time %t", $time());
      `endif

      // TEST5_3: Covers assertions 3, 4, 6 (addr stable, pwrite stable, psel high)
      //          Back-to-back write-read pairs
      `ifdef TEST5_3
        master_slave_write(1'b1, 32'h00000600, 32'hFEEDFACE, 1'b1);
        master_slave_read(1'b1, 32'h00000600, 32'hFEEDFACE, 1'b0);
        master_slave_write(1'b1, 32'h00000700, 32'hBEEFCAFE, 1'b1);
        master_slave_read(1'b1, 32'h00000700, 32'hBEEFCAFE, 1'b0);
        $display("LAB2: TO-DO 5: Test Case 5_3 finished at time %t", $time());
      `endif

      #20 sys_ready_i <= 1'b0;
          sys_addr_i  <= 32'h0;
          sys_data_i  <= 32'h0;
          sys_write_i <= 1'b0;

   endtask

   // END PART 3

endmodule
