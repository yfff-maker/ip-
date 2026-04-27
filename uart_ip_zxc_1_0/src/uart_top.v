`timescale 1ns / 1ps

// ============================================================
// uart_top: TX FIFO + uart_tx + uart_rx + RX FIFO
//
// 数据流（发�?�方向）:
//   外部写入 tx_fifo_din �? TX FIFO �? uart_tx �? uart_tx_pin
//
// 数据流（接收方向�?:
//   uart_rx_pin �? uart_rx �? RX FIFO �? 外部读取 rx_fifo_dout
//
// 回环测试: �? uart_tx_pin 连接�? uart_rx_pin 即可
// ============================================================
module uart_top #(
    parameter integer CLK_FRE      = 100,   // 系统时钟频率 (MHz)
    parameter integer DATA_BITS    = 8,    // 数据位宽
    parameter integer PARITY_TYPE  = 1,    // 0=无校�? 1=奇校�? 2=偶校�?
    parameter integer BAUD_RATE    = 9600, // 波特�?
    parameter integer STOP_BITS    = 1,    // 停止位数
    parameter integer TX_FIFO_DEPTH = 4,   // TX FIFO 深度
    parameter integer RX_FIFO_DEPTH = 4,   // RX FIFO 深度
    parameter integer WAIT_BITS    = 8     // RX 数据等待超时（单位：波特率位数）
)(
    input  wire                   clk,
    input  wire                   rstn,

    // �?�? TX FIFO 写接口（用户把要发的字节推进来）�?�?
    input  wire                   tx_fifo_wr_en,
    input  wire [DATA_BITS-1 : 0] tx_fifo_din,
    output wire                   tx_fifo_full,

    // �?�? RX FIFO 读接口（用户从这里取收到的字节）�?�?
    input  wire                   rx_fifo_rd_en,
    output wire [DATA_BITS-1 : 0] rx_fifo_dout,
    output wire                   rx_fifo_empty,
    output wire [31 : 0]          rx_fifo_count,

    // �?�? UART 串行引脚 �?�?
    output wire                   uart_tx_pin,
    input  wire                   uart_rx_pin
);

// ============================================================
// TX FIFO
// ============================================================
wire                   tx_fifo_empty;
wire [DATA_BITS-1 : 0] tx_fifo_dout;
wire [31 : 0]          tx_fifo_count_unused;

// uart_tx 空闲�? FIFO 非空时，弹出�?条数�?
wire uart_tx_ready;
wire tx_fifo_rd_en = uart_tx_ready && !tx_fifo_empty;

fifo #(
    .WIDTH  (DATA_BITS),
    .LENGTH (TX_FIFO_DEPTH)
) u_tx_fifo (
    .clk   (clk),
    .rstn  (rstn),
    .write (tx_fifo_wr_en),
    .din   (tx_fifo_din),
    .full  (tx_fifo_full),
    .read  (tx_fifo_rd_en),
    .dout  (tx_fifo_dout),
    .empty (tx_fifo_empty),
    .count (tx_fifo_count_unused)
);

// ============================================================
// UART TX
// tx_data_valid = !tx_fifo_empty：只�? FIFO 有数据就告知 TX 可以�?
// uart_tx_ready 高电平时 TX 处于 IDLE，可以接受新数据
// ============================================================
uart_tx #(
    .CLK_FRE     (CLK_FRE),
    .DATA_BITS   (DATA_BITS),
    .PARITY_TYPE (PARITY_TYPE),
    .BAUD_RATE   (BAUD_RATE),
    .STOP_BITS   (STOP_BITS)
) u_uart_tx (
    .clk           (clk),
    .rstn          (rstn),
    .tx_data       (tx_fifo_dout),
    .tx_data_valid (!tx_fifo_empty),
    .uart_tx_ready (uart_tx_ready),
    .uart_tx_on    (),
    .uart_tx       (uart_tx_pin)
);

// ============================================================
// UART RX
// rx_ready = !rx_fifo_full：RX FIFO 未满时就告知 RX 可以握手
// ============================================================
wire [DATA_BITS-1 : 0] rx_data;
wire                   rx_data_valid;
wire                   rx_fifo_full;
wire                   rx_ready = !rx_fifo_full;

uart_rx #(
    .CLK_FRE     (CLK_FRE),
    .DATA_BITS   (DATA_BITS),
    .PARITY_TYPE (PARITY_TYPE),
    .BAUD_RATE   (BAUD_RATE),
    .STOP_BITS   (STOP_BITS)
) u_uart_rx (
    .clk          (clk),
    .rstn         (rstn),
    .rx_data      (rx_data),
    .rx_data_valid(rx_data_valid),
    .rx_ready     (rx_ready),
    .uart_rx      (uart_rx_pin)
);

// ============================================================
// RX FIFO
// 握手成立（rx_data_valid && rx_ready）时写入 FIFO，同�?拍完�?
// ============================================================
wire rx_fifo_wr_en = rx_data_valid && rx_ready;

fifo #(
    .WIDTH  (DATA_BITS),
    .LENGTH (RX_FIFO_DEPTH)
) u_rx_fifo (
    .clk   (clk),
    .rstn  (rstn),
    .write (rx_fifo_wr_en),
    .din   (rx_data),
    .full  (rx_fifo_full),
    .read  (rx_fifo_rd_en),
    .dout  (rx_fifo_dout),
    .empty (rx_fifo_empty),
    .count (rx_fifo_count)
);

endmodule
