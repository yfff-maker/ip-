
#ifndef UART_IP_ZXC_H
#define UART_IP_ZXC_H


/****************** Include Files ********************/
#include "xil_types.h"
#include "xstatus.h"

#define UART_IP_ZXC_S00_AXI_SLV_REG0_OFFSET 0
#define UART_IP_ZXC_S00_AXI_SLV_REG1_OFFSET 4
#define UART_IP_ZXC_S00_AXI_SLV_REG2_OFFSET 8
#define UART_IP_ZXC_S00_AXI_SLV_REG3_OFFSET 12


/**************************** Type Definitions *****************************/
/**
 *
 * Write a value to a UART_IP_ZXC register. A 32 bit write is performed.
 * If the component is implemented in a smaller width, only the least
 * significant data is written.
 *
 * @param   BaseAddress is the base address of the UART_IP_ZXCdevice.
 * @param   RegOffset is the register offset from the base to write to.
 * @param   Data is the data written to the register.
 *
 * @return  None.
 *
 * @note
 * C-style signature:
 * 	void UART_IP_ZXC_mWriteReg(u32 BaseAddress, unsigned RegOffset, u32 Data)
 *
 */
#define UART_IP_ZXC_mWriteReg(BaseAddress, RegOffset, Data) \
  	Xil_Out32((BaseAddress) + (RegOffset), (u32)(Data))

/**
 *
 * Read a value from a UART_IP_ZXC register. A 32 bit read is performed.
 * If the component is implemented in a smaller width, only the least
 * significant data is read from the register. The most significant data
 * will be read as 0.
 *
 * @param   BaseAddress is the base address of the UART_IP_ZXC device.
 * @param   RegOffset is the register offset from the base to write to.
 *
 * @return  Data is the data from the register.
 *
 * @note
 * C-style signature:
 * 	u32 UART_IP_ZXC_mReadReg(u32 BaseAddress, unsigned RegOffset)
 *
 */
#define UART_IP_ZXC_mReadReg(BaseAddress, RegOffset) \
    Xil_In32((BaseAddress) + (RegOffset))

/************************** Function Prototypes ****************************/
/**
 *
 * Run a self-test on the driver/device. Note this may be a destructive test if
 * resets of the device are performed.
 *
 * If the hardware system is not built correctly, this function may never
 * return to the caller.
 *
 * @param   baseaddr_p is the base address of the UART_IP_ZXC instance to be worked on.
 *
 * @return
 *
 *    - XST_SUCCESS   if all self-test code passed
 *    - XST_FAILURE   if any self-test code failed
 *
 * @note    Caching must be turned off for this function to work.
 * @note    Self test may fail if data memory and device are not on the same bus.
 *
 */
XStatus UART_IP_ZXC_Reg_SelfTest(void * baseaddr_p);

#endif // UART_IP_ZXC_H
