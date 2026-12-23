/*
 * uart_routines.h
 *
 * Provided by the course.
 * Created on: 30/04/2024
 */

#ifndef UART_ROUTINES_H_
#define UART_ROUTINES_H_

#include <alt_types.h>

#define UAR_COM_CONFIG	0x00
#define UAR_FIFO_RX		0x01
#define UAR_FIFO_TX		0x02
#define UAR_DATA_RX		0x03
#define UAR_DATA_TX		0x04
#define UAR_IRQ			0x05


void enableRx();
void disableRx();
void enableTx();
void disableTx();
void setBaudRate(alt_u16 bdRate);
void setNbits(alt_u32 nBits);
void waitFifoRxNoEmpty();

#endif /* UART_ROUTINES_H_ */
