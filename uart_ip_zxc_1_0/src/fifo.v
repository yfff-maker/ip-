`timescale 1ns / 1ps

// FIFO 子模块
// 输入信号：clk（系统时钟）、rstn（低电平有效复位）、read（读使能）、write（写使能）、din（数据输入）
// 输出信号：full（满指示）、empty（空指示）、count（FIFO 内数据个数）、dout（数据输出）
module fifo
#(
  parameter WIDTH  = 8,  // 数据位宽
  parameter LENGTH = 8   // FIFO 深度（最大存储数据个数）
)
(
  input  wire               clk,    // 系统时钟
  input  wire               rstn,   // 低电平有效复位信号
  input  wire               read,   // 读使能信号
  input  wire               write,  // 写使能信号
  input  wire [WIDTH-1 : 0] din,    // 数据输入
  output wire               full,   // 满指示：FIFO 已满时为高
  output wire               empty,  // 空指示：FIFO 为空时为高
  output wire      [31 : 0] count,  // FIFO 内当前数据个数
  output wire [WIDTH-1 : 0] dout    // 数据输出
);

// 计算指针所需位宽：取 LENGTH 的以 2 为底的对数上取整
localparam PTR_WIDTH = $clog2(LENGTH);

reg     [WIDTH-1 : 0] fifo [0 : LENGTH-1]; // FIFO 存储阵列
reg [PTR_WIDTH-1 : 0] write_ptr;           // 写指针：指向下一个有效的写入地址，初始为 0
reg [PTR_WIDTH-1 : 0] read_ptr;            // 读指针：指向下一个有效的可读数据地址，初始为 0
reg   [PTR_WIDTH : 0] fifo_count;          // FIFO 内当前可读数据个数，位宽比指针多 1 位

assign empty = fifo_count == 0;      // 当 FIFO 内无数据时，空指示有效
assign full  = fifo_count == LENGTH; // 当数据个数等于 FIFO 深度时，满指示有效
assign count = {{(32 - (PTR_WIDTH + 1)){1'b0}}, fifo_count};  // 将 fifo_count 零扩展为 32 位输出
assign dout  = fifo[read_ptr];       // 数据输出：读指针所指地址的数据

wire read_en  = ~empty & read;   // 读有效：FIFO 非空且读使能有效时才执行读操作
wire write_en = ~full  & write;  // 写有效：FIFO 未满且写使能有效时才执行写操作

// 读指针逻辑
always @ (posedge clk) begin
  if(!rstn)                    // 复位时，读指针清零
    read_ptr <= 0;
  else if(read_en)         // 执行读操作时，读指针加 1；到达 LENGTH-1 时回绕到 0
    read_ptr <= (read_ptr == LENGTH - 1) ? 0 : read_ptr + 1;
end

// 写指针逻辑
always @ (posedge clk) begin
  if(!rstn)                    // 复位时，写指针清零
    write_ptr <= 0;
  else if(write_en)        // 执行写操作时，写指针加 1；到达 LENGTH-1 时回绕到 0
    write_ptr <= (write_ptr == LENGTH - 1) ? 0 : write_ptr + 1;
end

// FIFO 数据个数计数逻辑
always @ (posedge clk) begin
  casex ({rstn, read_en, write_en})
    3'b0xx: fifo_count <= 0;               // 复位时，计数清零
    3'b101: fifo_count <= fifo_count + 1;  // 仅写操作：数据个数加 1
    3'b110: fifo_count <= fifo_count - 1;  // 仅读操作：数据个数减 1
    3'b111: fifo_count <= fifo_count;      // 同时读写：数据个数不变
    3'b100: fifo_count <= fifo_count;      // 无读写操作：数据个数不变
  endcase
end

/*
// 数据读出逻辑（已改为组合逻辑直接赋值，此时序逻辑版本已注释）
always @ (posedge clk) begin
  if(read_en) begin       // read_en 有效时执行读出
    dout <= fifo[read_ptr];
  end
end
*/

// 数据写入逻辑：write_en 有效时，将 din 写入写指针所指地址
always @ (posedge clk) begin
  if(write_en) begin
    fifo[write_ptr] <= din;
  end
end

endmodule
