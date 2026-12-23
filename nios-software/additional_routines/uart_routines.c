/*
 * uart_routines.c
 *
 * Provided by the course.
 * Created on: 30/04/2024
 */

#include "uart_routines.h"
#include <alt_types.h>
#include "system.h"
#include <io.h>

void enableRx()
{
	alt_u32 dataToWrite;
	dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	dataToWrite |= 0x100000;
	IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void disableRx()
{
	alt_u32 dataToWrite;
	dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	dataToWrite &= ~0x100000;
	IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void enableTx()
{
	alt_u32 dataToWrite;
	dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	dataToWrite |= 0x200000;
	IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void disableTx()
{
	alt_u32 dataToWrite;
	dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	dataToWrite &= ~0x200000;
	IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void setBaudRate(alt_u16 bdRate)
{
	alt_u16 baudRate;
	alt_u32 dataToWrite;

	  switch(bdRate)
	  {
	  case 2400:  baudRate = 1302;
				  break;
	  case 4800:  baudRate = 651;
				  break;
	  case 9600:  baudRate = 325;
				  break;
	  case 19200: baudRate = 163;
				  break;
	     default: baudRate = 0;
	  }

	  dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	  //Bits baudRate of UAR_COM_CONFIG are set to 0 in order to rewrite that value
	  //without modifying the other bits of the register.
	  dataToWrite &= 0xFFFF0000;
	  //The desired baudRate value is written into UAR_COM_CONFIG
	  //without modifying the other bits of the register.
	  dataToWrite = dataToWrite + baudRate;
	  IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void setNbits(alt_u32 nBits)
{
	alt_u32 dataToWrite;

	  dataToWrite = (alt_u32) IORD(UART_RS232_AVALON_BASE, UAR_COM_CONFIG);
	  //NumberOfBits of UAR_COM_CONFIG is set to 0 in order to rewrite that value
	  //without modifying the other bits of the register.
	  dataToWrite &= 0xFFF0FFFF;
	  //The desired value of numberOfBits is written into UAR_COM_CONFIG
	  //without modifying the other bits of the register.
	  dataToWrite = dataToWrite + (nBits << 16);
	  IOWR(UART_RS232_AVALON_BASE, UAR_COM_CONFIG, dataToWrite);

}

void waitFifoRxNoEmpty()
{
  int   empty;

  do
   {
	  empty = IORD(UART_RS232_AVALON_BASE, UAR_FIFO_RX);
	  empty &= 0x2;
   }while(empty == 0x2);

}



