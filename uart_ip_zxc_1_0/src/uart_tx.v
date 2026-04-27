`timescale 1ns / 1ps

module uart_tx
#(
    parameter integer CLK_FRE     = 100,    // system clock frequency in MHz, default = 50
    parameter integer DATA_BITS   = 8,     // data width in bits, default = 8
    parameter integer PARITY_TYPE = 1,     // 校验类型：0-无校验，1-奇校验，2-偶校验
    parameter integer BAUD_RATE   = 9600,  // UART baud rate
    parameter integer STOP_BITS   = 1      // number of STOP bits, default = 1, range 1-2
)
(
    input  wire                   clk,           // 系统时钟
    input  wire                   rstn,          // 低电平有效复位
    input  wire [DATA_BITS-1 : 0] tx_data,       // 输入，需要进行byte转bit的数据
    input  wire                   tx_data_valid, // FIFO非空，标志有数据可以进行转换
    output wire                   uart_tx_ready, // UART处于IDLE状态，可以进行工作
    output wire                   uart_tx_on,    // UART正在进行工作，非IDLE状态
    output reg                    uart_tx        // 输出，完成byte转bit的数据
);

localparam IDLE    = 3'b000;                        // 空闲状态
localparam START   = 3'b001;                        // 起始位状态
localparam DATA    = 3'b010;                        // 数据发送状态
localparam PARITY  = 3'b011;                        // 校验位计算与发送状态
localparam STOP    = 3'b100;                        // 停止位状态
localparam integer CYCLE =( CLK_FRE * 1000000 / BAUD_RATE); // 一个比特周期对应的时钟周期数（MHZ,先进行单位换算）
localparam integer CYCLE_WIDTH = $clog2(CYCLE);   // 波特率计数器宽度

reg               [2:0] current_state;
reg               [2:0] next_state;
reg [CYCLE_WIDTH-1 : 0] baud_count;       // 波特率计数器
reg               [3:0] data_bit_count;   // 数据位计数器
reg                     stop_bit_count;   // 停止位计数器
reg   [DATA_BITS-1 : 0] tx_data_buffer; // 数据缓冲区
wire                    baud_valid;     // 波特率计数使能（非IDLE状态时为高）
wire                    odd_ones;       // 奇校验位

assign uart_tx_ready = (current_state == IDLE);  //UART is ready when in IDLE
assign baud_valid    = (current_state != IDLE);  // 非IDLE状态时启动波特率计数
assign odd_ones      = ^tx_data_buffer;
assign uart_tx_on    = baud_valid;

// counter of baud rate
// 波特率计数器：非IDLE时每个时钟+1，到CYCLE-1时归零，产生一个"比特周期结束"脉冲
always @ (posedge clk)
begin
  if(!rstn) begin
    baud_count <= 0;
  end
  else begin
    if(!baud_valid) begin
        baud_count <= 0;           // IDLE状态：计数器保持清零
    end
    else if(baud_count == CYCLE - 1) begin
        baud_count <= 0;           // 计满一个比特周期后归零，进入下一个比特
    end
    else begin
        baud_count <= baud_count + 1; // 其他时刻计数器+1
	end
  end
end

// ============================================================
// 第一段：状态寄存器（时序逻辑）
// 决定何时允许状态发生跳转，对应图中所有状态转换的"触发时机"
// ============================================================
always @ (posedge clk) begin
    if(!rstn)
        // 复位 → 所有状态无条件跳回 IDLE
        // 图中：!rstn 箭头从 START / DATA / PARITY / STOP 均指向 IDLE
        current_state <= IDLE;
    else begin
      if(tx_data_valid && uart_tx_ready) begin
        // 图中 IDLE → START 的转换条件：
        //   tx_data_valid && uart_tx_ready
        // uart_tx_ready 等价于 current_state == IDLE，
        // 所以此分支仅在 IDLE 状态下有效，有新数据时跳到 START
        current_state <= next_state;
      end
      else if(baud_valid && (baud_count == CYCLE - 1)) begin
        // 所有其他转换的触发时机：
        //   baud_valid && baud_count == CYCLE - 1
        // 即"当前比特的最后一个时钟沿"到达时，
        // 跳转到由第二段组合逻辑算出的 next_state
        // 覆盖图中：START→DATA、DATA→DATA、DATA→PARITY、
        //           DATA→STOP、PARITY→STOP、STOP→STOP、STOP→IDLE
        current_state <= next_state;
      end
    end
end

// ============================================================
// 第二段：次态逻辑（组合逻辑）
// 根据当前状态及计数器，计算下一个状态，对应图中每条转换弧的目标
// ============================================================
always @ (*) begin
  case(current_state)
    IDLE:
      // IDLE 的唯一出口是 START（触发时机由第一段保证）
      next_state = START;

    START:
      // 图中 START → DATA：
      //   baud_valid && baud_count == CYCLE - 1
      // 起始位持续一个比特周期后，无条件进入数据发送
      next_state = DATA;

    DATA:
      if(data_bit_count == DATA_BITS - 1) begin
        // 已发送最后一个数据位（data_bit_count == DATA_BITS - 1）
        if(PARITY_TYPE == 0) begin
          // 图中 DATA → STOP（无校验分支）：
          //   baud_valid && baud_count == CYCLE - 1 &&
          //   data_bit_count == DATA_BITS - 1 && PARITY_TYPE == 0
          next_state = STOP;
  	    end
        else begin
          // 图中 DATA → PARITY（有校验分支）：
          //   baud_valid && baud_count == CYCLE - 1 &&
          //   data_bit_count == DATA_BITS - 1 && PARITY_TYPE != 0
          next_state = PARITY;
        end
      end
      else begin
        // 图中 DATA → DATA（自环，数据位尚未发完）：
        //   baud_valid && baud_count == CYCLE - 1 &&
        //   data_bit_count < DATA_BITS - 1
        next_state = DATA;
      end

    PARITY:
      // 图中 PARITY → STOP：
      //   baud_valid && baud_count == CYCLE - 1
      // 校验位持续一个比特周期后，无条件进入停止位
      next_state = STOP;

    STOP:
      if(stop_bit_count == STOP_BITS - 1) begin
        // 图中 STOP → IDLE：
        //   !rstn || (baud_valid && baud_count == CYCLE - 1 &&
        //              stop_bit_count == STOP_BITS - 1)
        // 所有停止位均已发送完毕，返回空闲
        next_state = IDLE;
	    end
      else begin
        // 图中 STOP → STOP（自环，停止位尚未发完，仅2停止位时出现）：
        //   baud_valid && baud_count == CYCLE - 1 &&
        //   stop_bit_count < STOP_BITS - 1
        next_state = STOP;
      end
    default: ;
  endcase
end

// ============================================================
// 第三段：输出与计数器更新（时序逻辑）
// 在每个状态内驱动 uart_tx 输出，并维护 data_bit_count / stop_bit_count
// ============================================================
always @ (posedge clk) begin
  if(!rstn) begin
    tx_data_buffer <= 'd0; // 数据缓冲区清零
    uart_tx <= 1'b1;       // 复位时线路保持高电平（空闲电平）
    data_bit_count <= 4'd0;  // 数据位计数器清零
    stop_bit_count <= 1'b0;  // 停止位计数器清零
  end
  else begin
    case(current_state)
      IDLE: begin
        uart_tx <= 1'b1;       // 空闲线路保持高电平
        data_bit_count <= 4'd0;  // 每次回到 IDLE 时复位数据位计数器
        stop_bit_count <= 1'b0;  // 每次回到 IDLE 时复位停止位计数器
        if(tx_data_valid && uart_tx_ready) begin
          // 对应 IDLE → START 触发时刻：锁存输入数据，
          // 此后 tx_data 可以变化而不影响本次发送
          tx_data_buffer <= tx_data;
        end
      end

      START: begin
        // 起始位：拉低线路一个比特周期，通知接收端帧开始
        uart_tx <= 1'b0;
      end

      DATA: begin
        // 依次输出缓冲区中的每一位（LSB first）
        uart_tx <= tx_data_buffer[data_bit_count];
        if(baud_count == CYCLE - 1) begin
          // 每过一个比特周期，数据位计数器+1，
          // 为下一个比特周期做准备（next_state 中用来判断是否到最后一位）
          data_bit_count <= data_bit_count + 1;
        end
      end

      PARITY: begin
        // 根据 PARITY_TYPE 输出校验位：
        //   奇校验（1）：若数据中1的个数为奇数则补0，偶数则补1，使总数为奇
        //   偶校验（2）：直接输出 odd_ones（数据各位异或），使总数为偶
        if(PARITY_TYPE == 1) begin
            uart_tx <= ~odd_ones; // 奇校验：取反使1的总数为奇
		    end
        else if(PARITY_TYPE == 2) begin
            uart_tx <= odd_ones;  // 偶校验：不取反使1的总数为偶
		    end
      end

      STOP: begin
        // 停止位：拉高线路，持续 STOP_BITS 个比特周期
        uart_tx <= 1'b1;
        if(baud_count == CYCLE - 1) begin
          // 每过一个比特周期，停止位计数器+1，
          // 用于 next_state 中判断是否已发够所有停止位
          stop_bit_count <= stop_bit_count + 1;
        end
      end

      default: ;
    endcase
  end
end

endmodule