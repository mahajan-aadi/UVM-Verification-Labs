//=====================================================================
// Project : 1 core MESI cache design
// File Name : cache_lv1_ip.sv
// Description : lv1 cache (1 core) for IP level testing
// Designer : MikeQ
//=====================================================================
// Notable Change History:
// Date By   Version Change Description
// 2024/12/02  1.0     Initial Release
//=====================================================================

module cache_lv1_ip #(
                            parameter ASSOC              = `ASSOC_LV1              ,
                            parameter ASSOC_WID          = `ASSOC_WID_LV1          ,
                            parameter DATA_WID           = `DATA_WID_LV1           ,
                            parameter ADDR_WID           = `ADDR_WID_LV1           ,
                            parameter INDEX_MSB          = `INDEX_MSB_LV1          ,
                            parameter INDEX_LSB          = `INDEX_LSB_LV1          ,
                            parameter TAG_MSB            = `TAG_MSB_LV1            ,
                            parameter TAG_LSB            = `TAG_LSB_LV1            ,
                            parameter OFFSET_MSB         = `OFFSET_MSB_LV1         ,
                            parameter OFFSET_LSB         = `OFFSET_LSB_LV1         ,
                            parameter CACHE_DATA_WID     = `CACHE_DATA_WID_LV1     ,
                            parameter CACHE_TAG_MSB      = `CACHE_TAG_MSB_LV1      ,
                            parameter CACHE_TAG_LSB      = `CACHE_TAG_LSB_LV1      ,
                            parameter CACHE_DEPTH        = `CACHE_DEPTH_LV1        ,
                            parameter CACHE_MESI_MSB     = `CACHE_MESI_MSB_LV1     ,
                            parameter CACHE_MESI_LSB     = `CACHE_MESI_LSB_LV1     ,
                            parameter CACHE_TAG_MESI_WID = `CACHE_TAG_MESI_WID_LV1 ,
                            parameter MESI_WID           = `MESI_WID_LV1           ,
                            parameter OFFSET_WID         = `OFFSET_WID_LV1         ,
                            parameter LRU_VAR_WID        = `LRU_VAR_WID_LV1        ,
                            parameter NUM_OF_SETS        = `NUM_OF_SETS_LV1        ,
                            parameter TAG_WID            = `TAG_WID_LV1            ,
                            parameter IL_DL_ADDR_BOUND   = `IL_DL_ADDR_BOUND       ,

                            parameter ASSOC_LV2              = `ASSOC_LV2          ,
                            parameter ASSOC_WID_LV2          = `ASSOC_WID_LV2      ,
                            parameter DATA_WID_LV2           = `DATA_WID_LV2       ,
                            parameter ADDR_WID_LV2           = `ADDR_WID_LV2       ,
                            parameter INDEX_MSB_LV2          = `INDEX_MSB_LV2      ,
                            parameter INDEX_LSB_LV2          = `INDEX_LSB_LV2      ,
                            parameter TAG_MSB_LV2            = `TAG_MSB_LV2        ,
                            parameter TAG_LSB_LV2            = `TAG_LSB_LV2        ,
                            parameter OFFSET_MSB_LV2         = `OFFSET_MSB_LV2     ,
                            parameter OFFSET_LSB_LV2         = `OFFSET_LSB_LV2     ,
                            parameter CACHE_DATA_WID_LV2     = `CACHE_DATA_WID_LV2 ,
                            parameter CACHE_TAG_MSB_LV2      = `CACHE_TAG_MSB_LV2  ,
                            parameter CACHE_TAG_LSB_LV2      = `CACHE_TAG_LSB_LV2  ,
                            parameter CACHE_DEPTH_LV2        = `CACHE_DEPTH_LV2    ,
                            parameter CACHE_MESI_MSB_LV2     = `CACHE_MESI_MSB_LV2 ,
                            parameter CACHE_MESI_LSB_LV2     = `CACHE_MESI_LSB_LV2 ,
                            parameter CACHE_TAG_MESI_WID_LV2 = `CACHE_TAG_MESI_WID_LV2 ,
                            parameter MESI_WID_LV2           = `MESI_WID_LV2       ,
                            parameter OFFSET_WID_LV2         = `OFFSET_WID_LV2     ,
                            parameter TAG_WID_LV2            = `TAG_WID_LV2
                             )
                             (
                             input                           pclk                    ,
                             input                           presetn                 ,
                             input  [ADDR_WID - 1       : 0] paddr                   ,
                             input                           psel                    ,
                             input                           penable                 ,
                             input                           pwrite                  ,
                             input  [DATA_WID - 1       : 0] pwdata                  ,
                             output                          pready                  ,
                             output reg [DATA_WID - 1   : 0] prdata                  ,
                             output                          pslverr                 ,
                             input                           lv2_rd_ps               ,
                             input                           lv2_rd_pe               ,
                             input                           lv2_wren                ,
                             input                           cp_in_cacheen           ,
                             output                          lv2_rd                  ,
                             output                          lv2_wr                  ,
                             output                          cp_in_cache             
                         );

    // arbiter connections

    wire [           3       : 0] bus_lv1_lv2_gnt_proc  ;
    wire [           3       : 0] bus_lv1_lv2_req_proc  ;
    wire [           3       : 0] bus_lv1_lv2_gnt_snoop ;
    wire [           3       : 0] bus_lv1_lv2_req_snoop ;
    wire                          bus_lv1_lv2_gnt_lv2   ;
    wire                          bus_lv1_lv2_req_lv2   ;

    // cache_lv1_ip connections

    wire         shared_local;
    wire         shared;
    wire         invalidation_done;
    wire         all_invalidation_done;

    assign shared                = shared_local;
    assign all_invalidation_done = invalidation_done | bus_lv1_lv2_gnt_proc[0];

    // cache_lv2_wrapper connections

    wire [DATA_WID - 1   : 0]     data_bus_lv1_lv2    ;
    wire [ADDR_WID - 1   : 0]     addr_bus_lv1_lv2    ;
    wire                          lv2_wr_done         ;

    wire                          psel_lv2            ;
    wire                          penable_lv2         ;
    wire                          pwrite_lv2          ;
    wire                          pslverr_lv2         ;
    wire                          pready_lv2          ;
    wire [ADDR_WID - 1 : 0]       paddr_lv2           ;
    wire [DATA_WID - 1 : 0]       pwdata_lv2          ;
    reg  [DATA_WID - 1 : 0]       prdata_lv2          ;

    assign paddr_lv2           = addr_bus_lv1_lv2;
    assign psel_lv2            = (lv2_rd & lv2_rd_ps & !cp_in_cache) | lv2_wr;
    assign penable_lv2         = (lv2_rd & lv2_rd_pe & !cp_in_cacheen) | (lv2_wren & lv2_wr);
    assign pwrite_lv2          = lv2_wr;
    assign pwdata_lv2          = lv2_wr ? data_bus_lv1_lv2 : 32'hz;
    assign lv2_wr_done         = pready_lv2 & lv2_wren;
    assign data_in_bus_lv1_lv2 = (pready_lv2 & bus_lv1_lv2_gnt_lv2) ? 1'b1 : 1'bz;
    assign data_bus_lv1_lv2    = (data_in_bus_lv1_lv2 === 1'b1) ? prdata_lv2 : 32'hz;

    // memory connections

    wire [DATA_WID_LV2 - 1   : 0] data_bus_lv2_mem    ;
    wire [ADDR_WID_LV2 - 1   : 0] addr_bus_lv2_mem    ;
    wire 			  mem_rd              ;
    wire 			  mem_wr              ;
    wire 			  mem_wr_done         ;
    wire                          data_in_bus_lv2_mem ;

    cache_lv1_unicore #(
                        .ASSOC(ASSOC),
                        .ASSOC_WID(ASSOC_WID),
                        .DATA_WID(DATA_WID),
                        .ADDR_WID(ADDR_WID),
                        .INDEX_MSB(INDEX_MSB),
                        .INDEX_LSB(INDEX_LSB),
                        .TAG_MSB(TAG_MSB),
                        .TAG_LSB(TAG_LSB),
                        .OFFSET_MSB(OFFSET_MSB),
                        .OFFSET_LSB(OFFSET_LSB),
                        .CACHE_DATA_WID(CACHE_DATA_WID),
                        .CACHE_TAG_MSB(CACHE_TAG_MSB),
                        .CACHE_TAG_LSB(CACHE_TAG_LSB),
                        .CACHE_DEPTH(CACHE_DEPTH),
                        .CACHE_MESI_MSB(CACHE_MESI_MSB),
                        .CACHE_MESI_LSB(CACHE_MESI_LSB),
                        .CACHE_TAG_MESI_WID(CACHE_TAG_MESI_WID),
                        .MESI_WID(MESI_WID),
                        .OFFSET_WID(OFFSET_WID),
                        .LRU_VAR_WID(LRU_VAR_WID),
                        .NUM_OF_SETS(NUM_OF_SETS),
                        .TAG_WID(TAG_WID),
                        .IL_DL_ADDR_BOUND(IL_DL_ADDR_BOUND)
                    )
                     inst_cache_lv1_unicore_0 (
                                                .core_id(2'b00),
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
                                                .data_bus_lv1_lv2(data_bus_lv1_lv2),
                                                .addr_bus_lv1_lv2(addr_bus_lv1_lv2),
                                                .lv2_rd(lv2_rd),
                                                .lv2_wr(lv2_wr),
                                                .lv2_wr_done(lv2_wr_done),
                                                .bus_rd(bus_rd),
                                                .bus_rdx(bus_rdx),
                                                .bus_lv1_lv2_gnt_proc(bus_lv1_lv2_gnt_proc[0]),
                                                .bus_lv1_lv2_req_proc(bus_lv1_lv2_req_proc[0]),
                                                .bus_lv1_lv2_gnt_snoop(bus_lv1_lv2_gnt_snoop[0]),
                                                .bus_lv1_lv2_req_snoop(bus_lv1_lv2_req_snoop[0]),
                                                .data_in_bus_lv1_lv2(data_in_bus_lv1_lv2),
                                                .invalidate(invalidate),
                                                .all_invalidation_done(all_invalidation_done),
                                                .shared(shared),
                                                .shared_local(shared_local),
                                                .cp_in_cache(cp_in_cache),
                                                .invalidation_done(invalidation_done)
                                            );

    cache_wrapper_lv2 #(
                        .ASSOC(ASSOC_LV2),
                        .ASSOC_WID(ASSOC_WID_LV2),
                        .DATA_WID(DATA_WID_LV2),
                        .ADDR_WID(ADDR_WID_LV2),
                        .INDEX_MSB(INDEX_MSB_LV2),
                        .INDEX_LSB(INDEX_LSB_LV2),
                        .TAG_MSB(TAG_MSB_LV2),
                        .TAG_LSB(TAG_LSB_LV2),
                        .OFFSET_MSB(OFFSET_MSB_LV2),
                        .OFFSET_LSB(OFFSET_LSB_LV2),
                        .CACHE_DATA_WID(CACHE_DATA_WID_LV2),
                        .CACHE_TAG_MSB(CACHE_TAG_MSB_LV2),
                        .CACHE_TAG_LSB(CACHE_TAG_LSB_LV2),
                        .CACHE_DEPTH(CACHE_DEPTH_LV2),
                        .CACHE_MESI_MSB(CACHE_MESI_MSB_LV2),
                        .CACHE_MESI_LSB(CACHE_MESI_LSB_LV2),
                        .CACHE_TAG_MESI_WID(CACHE_TAG_MESI_WID_LV2),
                        .MESI_WID(MESI_WID_LV2),
                        .OFFSET_WID(OFFSET_WID_LV2),
                        .TAG_WID(TAG_WID_LV2)
                    )
                     inst_cache_wrapper_lv2 (
                                            .pclk(pclk),
                                            .presetn(presetn),
                                            .paddr(paddr_lv2),
                                            .psel(psel_lv2),
                                            .penable(penable_lv2),
                                            .pwrite(pwrite_lv2),
                                            .pwdata(pwdata_lv2),
                                            .pready(pready_lv2),
                                            .prdata(prdata_lv2),
                                            .pslverr(pslverr_lv2),
                                            .data_bus_lv2_mem(data_bus_lv2_mem),
                                            .addr_bus_lv2_mem(addr_bus_lv2_mem),
                                            .mem_rd(mem_rd),
                                            .mem_wr(mem_wr),
                                            .mem_wr_done(mem_wr_done),
                                            .bus_lv1_lv2_gnt_lv2(bus_lv1_lv2_gnt_lv2),
                                            .bus_lv1_lv2_req_lv2(bus_lv1_lv2_req_lv2),
                                            .data_in_bus_lv2_mem(data_in_bus_lv2_mem)
                                        );

    // instantiate memory golden model
    memory #(
            .DATA_WID(DATA_WID_LV2),
            .ADDR_WID(ADDR_WID_LV2)
            )
             inst_memory (
                            .clk                (pclk               ),
                            .data_bus_lv2_mem   (data_bus_lv2_mem   ),
                            .addr_bus_lv2_mem   (addr_bus_lv2_mem   ),
                            .mem_rd             (mem_rd             ),
                            .mem_wr             (mem_wr             ),
                            .mem_wr_done        (mem_wr_done        ),
                            .data_in_bus_lv2_mem(data_in_bus_lv2_mem)
                         );

    // instantiate arbiter golden model
    lrs_arbiter  inst_arbiter (
                                    .clk(pclk),
                                    .bus_lv1_lv2_gnt_proc (bus_lv1_lv2_gnt_proc ),
                                    .bus_lv1_lv2_req_proc (bus_lv1_lv2_req_proc ),
                                    .bus_lv1_lv2_gnt_snoop(bus_lv1_lv2_gnt_snoop),
                                    .bus_lv1_lv2_req_snoop(bus_lv1_lv2_req_snoop),
                                    .bus_lv1_lv2_gnt_lv2  (bus_lv1_lv2_gnt_lv2  ),
                                    .bus_lv1_lv2_req_lv2  (bus_lv1_lv2_req_lv2  )
                               );

endmodule
