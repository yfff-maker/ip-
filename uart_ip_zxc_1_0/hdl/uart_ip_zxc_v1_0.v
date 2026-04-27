
`timescale 1 ns / 1 ps

	module uart_ip_zxc_v1_0 #
	(
		// Users to add parameters here
		parameter integer UART_CLK_FRE        = 100,
		parameter integer UART_BAUD_RATE      = 9600,
		parameter integer UART_PARITY_TYPE    = 0,
		parameter integer UART_STOP_BITS      = 1,
		parameter integer UART_DATA_BITS      = 8,
		parameter integer UART_TX_BUFFER_SIZE = 4,
		parameter integer UART_RX_BUFFER_SIZE = 4,
		parameter integer UART_WAIT_BITS      = 8,
		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Slave Bus Interface S00_AXI
		parameter integer C_S00_AXI_DATA_WIDTH	= 32,
		parameter integer C_S00_AXI_ADDR_WIDTH	= 4
	)
	(
		// Users to add ports here
		output wire uart_tx_pin,
		input  wire uart_rx_pin,
		output wire uart_rx_avail,   // RX FIFO 非空指示，可�? PS 中断或用于轮�?
		// User ports ends
		// Do not modify the ports beyond this line


		// Ports of Axi Slave Bus Interface S00_AXI
		input wire  s00_axi_aclk,
		input wire  s00_axi_aresetn,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
		input wire [2 : 0] s00_axi_awprot,
		input wire  s00_axi_awvalid,
		output wire  s00_axi_awready,
		input wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
		input wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
		input wire  s00_axi_wvalid,
		output wire  s00_axi_wready,
		output wire [1 : 0] s00_axi_bresp,
		output wire  s00_axi_bvalid,
		input wire  s00_axi_bready,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
		input wire [2 : 0] s00_axi_arprot,
		input wire  s00_axi_arvalid,
		output wire  s00_axi_arready,
		output wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
		output wire [1 : 0] s00_axi_rresp,
		output wire  s00_axi_rvalid,
		input wire  s00_axi_rready
	);
// Instantiation of Axi Bus Interface S00_AXI
	uart_ip_zxc_v1_0_S00_AXI # (
		.UART_CLK_FRE        (UART_CLK_FRE),
		.UART_BAUD_RATE      (UART_BAUD_RATE),
		.UART_PARITY_TYPE    (UART_PARITY_TYPE),
		.UART_STOP_BITS      (UART_STOP_BITS),
		.UART_DATA_BITS      (UART_DATA_BITS),
		.UART_TX_BUFFER_SIZE (UART_TX_BUFFER_SIZE),
		.UART_RX_BUFFER_SIZE (UART_RX_BUFFER_SIZE),
		.UART_WAIT_BITS      (UART_WAIT_BITS),
		.C_S_AXI_DATA_WIDTH  (C_S00_AXI_DATA_WIDTH),
		.C_S_AXI_ADDR_WIDTH  (C_S00_AXI_ADDR_WIDTH)
	) uart_ip_zxc_v1_0_S00_AXI_inst (
		.uart_tx_pin   (uart_tx_pin),
		.uart_rx_pin   (uart_rx_pin),
		.uart_rx_avail (uart_rx_avail),
		.S_AXI_ACLK(s00_axi_aclk),
		.S_AXI_ARESETN(s00_axi_aresetn),
		.S_AXI_AWADDR(s00_axi_awaddr),
		.S_AXI_AWPROT(s00_axi_awprot),
		.S_AXI_AWVALID(s00_axi_awvalid),
		.S_AXI_AWREADY(s00_axi_awready),
		.S_AXI_WDATA(s00_axi_wdata),
		.S_AXI_WSTRB(s00_axi_wstrb),
		.S_AXI_WVALID(s00_axi_wvalid),
		.S_AXI_WREADY(s00_axi_wready),
		.S_AXI_BRESP(s00_axi_bresp),
		.S_AXI_BVALID(s00_axi_bvalid),
		.S_AXI_BREADY(s00_axi_bready),
		.S_AXI_ARADDR(s00_axi_araddr),
		.S_AXI_ARPROT(s00_axi_arprot),
		.S_AXI_ARVALID(s00_axi_arvalid),
		.S_AXI_ARREADY(s00_axi_arready),
		.S_AXI_RDATA(s00_axi_rdata),
		.S_AXI_RRESP(s00_axi_rresp),
		.S_AXI_RVALID(s00_axi_rvalid),
		.S_AXI_RREADY(s00_axi_rready)
	);

	// Add user logic here

	// User logic ends

	endmodule
