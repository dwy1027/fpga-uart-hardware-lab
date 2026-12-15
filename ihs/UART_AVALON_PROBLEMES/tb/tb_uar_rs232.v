`timescale 1ns/1ps
 
module tb_uar_rs232();

wire          clk50MHz            ;
wire          Rst_n               ;
wire          Tx                  ; // RS232 Tx line.
wire          Rx                  ; // RS232 Rx line. 
wire          slave_read          ; // Read request signal. Acvtive high.
wire          slave_write         ; // Write request signal. Active high.
wire  [2:0]   slave_address       ; // Bus address.
wire  [31:0]  slave_readdata      ; // Read bus.
wire  [31:0]  slave_writedata     ; // Write bus.
wire          slave_chipselect    ; // Chip select. Read and write operations are allowd when it is asserted. 
                                    // Active high.
wire          slave_waitrequest   ;
wire          slave_beginbursttransfer; // Indicates burst transfer. Active high.
wire  [7:0]   slave_burstcount    ; // Number of transfers in a burst;
wire          slave_irq           ;

uar_rs232_avalon I_uar_rs232_avalon(
    .Clk                  (clk50MHz),
    .Rst_n                (Rst_n),
    .Rx                   (Tx),
    .Tx                   (Rx),
    .slave_read           (slave_read),
    .slave_write          (slave_write),
    .slave_address        (slave_address),
    .slave_readdata       (slave_readdata),
    .slave_writedata      (slave_writedata),
    .slave_chipselect     (slave_chipselect),
    .slave_waitrequest    (slave_waitrequest),
    .slave_beginbursttransfer (slave_beginbursttransfer),
    .slave_burstcount     (slave_burstcount),
    .slave_irq            (slave_irq)
    );

sys_clk50MHz_fm I_sys_clk50MHz_fm(
    .Clk             (clk50MHz)
    );

sys_rst_fm I_sys_rst_fm(                  
    .Rst_n                (Rst_n)                   
    );

uart_fm I_uart_fm(
    .Tx                   (Tx),
    .Rx                   (Rx)                    
    );

master_bus_fm I_master_bus_fm(
    .Clk                  (clk50MHz),
    .slave_read           (slave_read),
    .slave_write          (slave_write),
    .slave_address        (slave_address),
    .slave_readdata       (slave_readdata),
    .slave_writedata      (slave_writedata),
    .slave_chipselect     (slave_chipselect),
    .slave_waitrequest    (slave_waitrequest),
    .slave_beginbursttransfer (slave_beginbursttransfer),
    .slave_burstcount     (slave_burstcount),
    .slave_irq            (slave_irq)
    );
               
endmodule