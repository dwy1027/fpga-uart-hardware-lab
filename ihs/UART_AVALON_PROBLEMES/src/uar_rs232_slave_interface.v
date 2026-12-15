`timescale 1ns/1ps
`include "global.v"
 
module uar_rs232_slave_interface(
    Clk                  ,
    Rst_n                ,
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
    slave_irq            ,
    baudRate             ,
    nBits                ,
    RxEn                 ,
    TxEn                 ,
    RxStatusFifo         , 
    RxEmpty              ,
    RxFull               ,
    TxStatusFifo         , 
    TxEmpty              ,
    TxFull               ,
    RxDataFifo           ,
    TxDataFifo           ,
    RdFifoRx             ,
    WrFifoTx             ,
    RxDone               ,
    TxDone              
    );

input           Clk                 ; // Clock
input           Rst_n               ; // Reset
 
input           slave_read          ; // Read request signal. Acvtive high.
input           slave_write         ; // Write request signal. Active high.
input   [2:0]   slave_address       ; // Bus address.
output  [31:0]  slave_readdata      ; // Read bus.
output          slave_readdatavalid ;
input   [31:0]  slave_writedata     ; // Write bus.
input           slave_chipselect    ; // Chip select. Read and write operations are allowd when it is asserted. 
                                      // Active high.
output          slave_waitrequest   ;
output          slave_readdatavalid ;
input           slave_beginbursttransfer; // Indicates burst transfer. Active high.
input   [7:0]   slave_burstcount    ; // Number of transfers in a burst;
output          slave_irq           ;
output  [15:0]  baudRate            ;
output  [3:0]   nBits               ;
output          RxEn                ; // Enables RX channel. Active high.
output          TxEn                ; // Enables TX channel. Active high.
input   [3:0]   RxStatusFifo        ; // Number of received bytes pending to be read in the RX FIFO.
input           RxEmpty             ; // Indicates RX FIFO empty. Active high.
input           RxFull              ; // Indicates RX FIFO full. Active high.
input   [3:0]   TxStatusFifo        ; // Number of bytes pending to be transmitted in the TX FIFO.
input           TxEmpty             ; // Indicates TX FIFO empty. Active high.
input           TxFull              ; // Indicates TX FIFO full. Active high.
input   [7:0]   RxDataFifo          ;
output  [7:0]   TxDataFifo          ;
output          RdFifoRx            ;
output          WrFifoTx            ;
input           RxDone              ; // Reception completed. Data is valid.
input           TxDone              ; // Trnasmission completed. Data sent.

wire            valid_write         ; // Write operations are allowd when slave_write and slave_chipselect are asserted.
wire            valid_read          ; // Read operations are allowd when slave_read and slave_chipselect are asserted.

wire            selConConfig        ; // Indicates that UAR_COM_CONFIG register is selected as a target for read/write operations.
wire            selFifoRx           ; // Indicates that UAR_FIFO_RX register is selected as a target for read/write operations.
wire            selFifoTx           ; // Indicates that UAR_FIFO_Tx register is selected as a target for read/write operations.
wire            selDataRx           ; // Indicates that UAR_DATA_RX register is selected as a target for read/write operations.
wire            selDataTx           ; // Indicates that UAR_DATA_TX register is selected as a target for read/write operations.
wire            selIrq              ; // Indicates that UAR_IRQ register is selected as a target for read/write operations.
wire            RxIrqMask           ; // Rx IRQ mask. If 0 = IRQ disabled.
wire            TxIrqMask           ; // Tx IRQ mask. If 0 = IRQ disabled.
wire            RxIrq               ; // Rx interrupt.
wire            TxIrq               ; // Tx interrupt.

reg     [31:0]  ConConfig           ; // Register UAR_COM_CONFIG;
reg     [31:0]  FifoRx              ; // Register UAR_FIFO_RX;
reg     [31:0]  FifoTx              ; // Register UAR_FIFO_Tx;
reg     [31:0]  DataRx              ; // Register UAR_DATA_RX;
reg     [31:0]  DataTx              ; // Register UAR_DATA_TX;
reg             WrFifoTxReg         ;
reg             RxDoneReg           ;
reg             TxDoneReg           ;
reg             RxIrqCapture        ;
reg             TxIrqCapture        ;

reg             loadBurstCount      ;
reg             enableBCount        ;
reg     [1:0]   state               ;
reg     [1:0]   next_state          ;
reg     [7:0]   bCount              ;
wire            burstEnd            ;

// Write operations are allowd when slave_write and slave_chipselect are asserted.
// Read operations are allowd when slave_read and slave_chipselect are asserted.
assign valid_write  = slave_chipselect & slave_write;
assign valid_read   = slave_chipselect & slave_read;

//Internal decoder
assign selConConfig   = (slave_address == `ADDR_UAR_COM_CONFIG  ? 1'b1 : 1'b0);
assign selFifoRx      = (slave_address == `ADDR_UAR_FIFO_RX     ? 1'b1 : 1'b0);
assign selFifoTx      = (slave_address == `ADDR_UAR_FIFO_TX     ? 1'b1 : 1'b0);
assign selDataRx      = (slave_address == `ADDR_UAR_DATA_RX     ? 1'b1 : 1'b0);
assign selDataTx      = (slave_address == `ADDR_UAR_DATA_TX     ? 1'b1 : 1'b0);
assign selIrq         = (slave_address == `ADDR_UAR_IRQ         ? 1'b1 : 1'b0);

//UAR_COM_CONFIG
assign baudRate = ConConfig[15:0];
assign nBits    = ConConfig[19:16];
assign RxEn     = ConConfig[20];
assign TxEn     = ConConfig[21];
assign RxIrqMask= ConConfig[22];
assign TxIrqMask= ConConfig[23];

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) ConConfig <= 32'h1000A3; //8 bits i 19200b/s.
  else if (selConConfig && valid_write) ConConfig <= slave_writedata;

//UAR_FIFO_RX
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) FifoRx <= 32'h0;
  else FifoRx <= {26'h0, RxStatusFifo, RxEmpty, RxFull};
  
//UAR_FIFO_TX
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) FifoTx <= 32'h0;
  else FifoTx <= {26'h0, TxStatusFifo, TxEmpty, TxFull};

//UAR_DATA_RX
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) DataRx <= 32'h0;
  else DataRx <= {24'h0, RxDataFifo};

//UAR_DATA_TX
assign TxDataFifo = DataTx[7:0];

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) DataTx <= 32'hFF;
  else if (selDataTx && valid_write) DataTx <= slave_writedata;

//Read
assign slave_readdata = (!valid_read  ? 32'h0      :
                         selConConfig ? ConConfig  :
                         selFifoRx    ? FifoRx     :
                         selFifoTx    ? FifoTx     :
                         selDataRx    ? DataRx     :
                         selDataTx    ? DataTx     : 32'h0);

assign RdFifoRx = valid_read  & selDataRx & !RxEmpty;

//Delay
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) WrFifoTxReg = 1'b0;
  else WrFifoTxReg = valid_write & selDataTx & !TxFull;

assign WrFifoTx = WrFifoTxReg;

assign slave_waitrequest = (valid_write & selDataTx & TxFull) | (valid_read & selDataRx & RxEmpty);

//IRQs
//Positive edge detector. Asserted 1 clock when a data is received. 
assign RxIrq = RxDone & !RxDoneReg;

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) RxDoneReg <= 1'b0;
  else RxDoneReg <= RxDone;

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) RxIrqCapture <= 1'b0;
  else if (selIrq && valid_write) RxIrqCapture <= 1'b0; //RxIrqCapture is desserted when UAR_FIFO_RX register is read.
     else if (RxIrq) RxIrqCapture <= 1'b1; //RxIrqCapture is asserted when a data is received. 

//Positive edge detector. Asserted 1 clock when a data is transmitted. 
assign TxIrq = TxDone & !TxDoneReg;

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) TxDoneReg <= 1'b0;
  else TxDoneReg <= TxDone;

always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) TxIrqCapture <= 1'b0;
  else if (selIrq && valid_write) TxIrqCapture <= 1'b0; //RxIrqCapture is desserted when UAR_FIFO_TX register is read.
     else if (TxIrq) TxIrqCapture <= 1'b1; //TxIrqCapture is asserted when a data is transmitted. 

//IRQ signal. 
//RX and TX interrupts are enabled or disabled with a mask (RxIrqMask and TxIrqMask).
assign slave_irq = (RxIrqMask & RxIrqCapture) | (TxIrqMask & TxIrqCapture);        


//Circuits for burst transfers.

//Counter to known the number of pending transfers (bCount).
//With loadBurstCount the counter is initialized. Slave_busrtcount is provided by the master.
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) bCount <= 8'h00;
  else if (loadBurstCount) bCount <= slave_burstcount;
       else if (enableBCount) bCount <= bCount - 8'h1;    

assign burstEnd = (bCount == 8'h1);

//State machine to control burst transfers.
always @(posedge Clk or posedge Rst_n)
  if (!Rst_n) state <= 2'h0;
  else state <= next_state;

always @(state or slave_beginbursttransfer or slave_write or slave_read)
 case(state)
  2'h0: if (slave_beginbursttransfer == 1'h0) next_state = 2'h0;
        else case ({slave_write, slave_read})
              2'b01: next_state = 2'h1; //Read burst transfer.
              2'b10: next_state = 2'h2; //Write burst transfer.
            default: next_state = 2'h0;
             endcase 
  2'h1: if (burstEnd) next_state = 2'h0;
        else next_state = 2'h1;
  2'h2: if (burstEnd) next_state = 2'h0;
        else next_state = 2'h2;  
  default: next_state = 2'h0;    
 endcase  

always @(state or slave_beginbursttransfer or slave_write or slave_read or slave_waitrequest)
 begin
 loadBurstCount = 1'b0;
 enableBCount = 1'b0;
 case(state)
  2'h0: if (slave_beginbursttransfer) loadBurstCount = 1'b1;
        else loadBurstCount = 1'b0;  
  2'h1: if (slave_waitrequest == 0 && slave_read) enableBCount = 1'b1;
        else enableBCount = 1'b0;
  2'h2: if (slave_waitrequest == 0 && slave_write) enableBCount = 1'b1;
        else enableBCount = 1'b0; 
 endcase  
 end

 assign slave_readdatavalid = valid_read;

endmodule