`timescale 1ns/1ps
 
module uar_rs232_avalon(
    Clk                  ,
    Rst_n                ,
    Rx                   ,
    Tx                   ,
    slave_read           ,
    slave_write          ,
    slave_address        ,
    slave_readdata       ,
    slave_readdatavalid  ,
    slave_writedata      ,
    slave_chipselect     ,
    slave_waitrequest    ,
    slave_beginbursttransfer,
    slave_burstcount     ,
    slave_irq
    );

input           Clk                 ; // Clock
input           Rst_n               ; // Reset
input           Rx                  ; // RS232 RX line.
output          Tx                  ; // RS232 TX line.
input           slave_read          ; // Read request signal. Acvtive high.
input           slave_write         ; // Write request signal. Active high.
input   [2:0]   slave_address       ; // Bus address.
output  [31:0]  slave_readdata      ; // Read bus.
output          slave_readdatavalid ; // Read bus valid.
input   [31:0]  slave_writedata     ; // Write bus.
input           slave_chipselect    ; // Chip select. Read and write operations are allowd when it is asserted. 
                                      // Active high.
output          slave_waitrequest   ;
input           slave_beginbursttransfer; // Indicates burst transfer. Active high.
input   [7:0]   slave_burstcount    ; // Number of transfers in a burst;
output          slave_irq           ;
wire    [15:0]  baudRate            ;
wire    [3:0]   nBits               ;
wire            RxEn                ; // Enables RX channel. Active high.
wire            TxEn                ; // Enables TX channel. Active high.
wire    [3:0]   RxStatusFifo        ; // Number of received bytes pending to be read in the RX FIFO.
wire            RxEmpty             ; // Indicates RX FIFO empty. Active high.
wire            RxFull              ; // Indicates RX FIFO full. Active high.
wire    [3:0]   TxStatusFifo        ; // Number of bytes pending to be transmitted in the TX FIFO.
wire            TxEmpty             ; // Indicates TX FIFO empty. Active high.
wire            TxFull              ; // Indicates TX FIFO full. Active high.
wire    [7:0]   RxDataFifo          ;
wire    [7:0]   TxDataFifo          ;
wire            RdFifoRx            ;
wire            WrFifoTx            ;

wire            TxDone              ; // Trnasmission completed. Data sent.
wire            RxDone              ; // Reception completed. Data is valid.

wire    [7:0]   RxData              ;
wire    [7:0]   TxData              ;

uar_rs232_slave_interface I_uar_rs232_slave_interface(
    .Clk                  (Clk),
    .Rst_n                (Rst_n),
    .slave_read           (slave_read),
    .slave_write          (slave_write),
    .slave_address        (slave_address),
    .slave_readdata       (slave_readdata),
    .slave_readdatavalid  (slave_readdatavalid),
    .slave_writedata      (slave_writedata),
    .slave_chipselect     (slave_chipselect),
    .slave_waitrequest    (slave_waitrequest),
    .slave_beginbursttransfer (slave_beginbursttransfer),
    .slave_burstcount     (slave_burstcount),
    .slave_irq            (slave_irq),
    .baudRate             (baudRate),
    .nBits                (nBits),
    .RxEn                 (RxEn),
    .TxEn                 (TxEn),
    .RxStatusFifo         (RxStatusFifo), 
    .RxEmpty              (RxEmpty),
    .RxFull               (RxFull),
    .TxStatusFifo         (TxStatusFifo), 
    .TxEmpty              (TxEmpty),
    .TxFull               (TxFull),
    .RxDataFifo           (RxDataFifo),
    .TxDataFifo           (TxDataFifo),
    .RdFifoRx             (RdFifoRx),
    .WrFifoTx             (WrFifoTx),
    .RxDone               (RxDone),
    .TxDone               (TxDone)     
    );
    
uar_rs232 I_uar_rs232(
    .Clk                  (Clk),
    .Rst_n                (Rst_n),
    .RxEn                 (RxEn),
    .RxData               (RxData),
    .RxDone               (RxDone),
    .Rx                   (Rx),
    .TxEn                 (!TxEmpty & TxEn),
    .TxData               (TxData),
    .TxDone               (TxDone),
    .Tx                   (Tx),
    .nBits                (nBits),
    .baudRate             (baudRate)
    );


fifo #(.B(8), .W(3)) I_fifo_rx_unit(
        .clk(Clk), 
        .reset_n(Rst_n), 
        .rd(RdFifoRx),
        .wr(RxDone), 
        .w_data(RxData),
        .empty(RxEmpty), 
        .full(RxFull), 
        .r_data(RxDataFifo),
        .status_fifo(RxStatusFifo)
        );

fifo #(.B(8), .W(3)) I_fifo_tx_unit(
        .clk(Clk), 
        .reset_n(Rst_n), 
        .rd(TxDone),
        .wr(WrFifoTx), 
        .w_data(TxDataFifo), 
        .empty(TxEmpty),
        .full(TxFull), 
        .r_data(TxData),
        .status_fifo(TxStatusFifo)
        );
        
endmodule