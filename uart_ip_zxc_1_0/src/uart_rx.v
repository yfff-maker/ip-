`timescale 1ns / 1ps
// UART 接收子模块（RX）
// 状态机共五个状态：IDLE → START → DATA → [PARITY] → READ
module uart_rx
#(
    parameter integer CLK_FRE     = 50,    // 系统时钟频率（MHz），默认 50 MHz
    parameter integer DATA_BITS   = 8,     // 数据位宽（位），默认 8 位
    parameter integer PARITY_TYPE = 1,     // 奇偶校验类型：0=无校验，1=奇校验，2=偶校验
    parameter integer BAUD_RATE   = 9600,  // UART 波特率
    parameter integer STOP_BITS   = 1,     // 停止位数，默认 1 位，范围 1~2
    parameter integer WAIT_BITS   = 8      // 数据接收成功后等待上层读取的最大时长（以波特率位数计）
)
(
    input  wire                   clk,           // 系统时钟
    input  wire                   rstn,          // 复位信号，低电平有效
    output wire [DATA_BITS-1 : 0] rx_data,       // 接收到的数据，rx_data_valid 为高时有效
    output reg                    rx_data_valid, // 高电平表示 rx_data 上的数据已接收完毕，可读取
    input  wire                   rx_ready,      // 上层模块就绪信号，高电平表示可读取 rx_data
    input  wire                   uart_rx        // UART 串行数据输入
);

// 常量参数计算
localparam integer CYCLE       = CLK_FRE * 1000000 / BAUD_RATE; // 每个波特率位对应的系统时钟周期数
localparam integer CYCLE_WIDTH = $clog2(CYCLE);                  // 波特率计数器所需位宽
localparam integer PARITY_BIT  = PARITY_TYPE == 0 ? 0 : 1;      // 是否有奇偶校验位（0 或 1）
localparam integer TOTAL_BITS  = DATA_BITS + PARITY_BIT + STOP_BITS + WAIT_BITS; // 从 DATA 阶段起的总位计数上限
localparam integer DATA_WIDTH  = $clog2(TOTAL_BITS);             // 位计数器所需位宽

// 状态编码（图 3.9 RX 子模块状态机）
localparam IDLE   = 3'b000;  // 空闲态：等待起始位下降沿（rx_negedge == 1 时跳转到 START）
localparam START  = 3'b001;  // 起始态：对应 UART 起始位，验证起始位有效性
localparam DATA   = 3'b010;  // 数据接收态：逐位采样接收 DATA_BITS 个数据位
localparam PARITY = 3'b011;  // 奇偶校验态：接收并校验奇偶位（PARITY_TYPE != 0 时有效）
localparam READ   = 3'b100;  // 读取态：数据已接收完毕，等待上层通过 rx_ready 读走数据

// 寄存器与线网声明
reg             [2 : 0] current_state;         // 当前状态
reg             [2 : 0] next_state;            // 下一状态
reg                     baud_en;            // 波特率计数器使能：高电平时计数器运行
reg [CYCLE_WIDTH-1 : 0] baud_count;              // 波特率计数器，计到 CYCLE-1 时归零
reg                     baud_pulse;            // 采样脉冲，在每位中间时刻（CYCLE/2 处）产生单周期高脉冲
reg    [DATA_WIDTH : 0] bit_count;               // 已接收的位计数器（从 DATA 状态开始累加）
reg             [1 : 0] uart_rx_delay;         // 对 uart_rx 输入打两拍，用于下降沿检测与亚稳态消除
reg  [DATA_BITS - 1 :0] rx_data_buffer;        // 移位寄存器，逐位存储接收到的数据位（LSB 先入）
reg                     parity_check_success;  // 奇偶校验结果：1=校验通过，0=校验失败
wire                    rx_negedge;            // 检测到 uart_rx 下降沿时为高（起始位标志）
wire                    odd_ones;              // rx_data_buffer 中 1 的个数为奇数时为高（用于奇偶校验）

// 组合逻辑赋值
assign rx_data    = rx_data_buffer;
assign odd_ones   = ^rx_data_buffer;                          // 异或归约：判断数据位中 1 的奇偶性
assign rx_negedge = (uart_rx_delay == 2'b01);                 // uart_rx 由 1 变 0，即检测到下降沿（起始位）

// uart_rx 输入打两拍（消除亚稳态 & 下降沿检测）
// uart_rx_delay[0] 为最新采样值（延迟1拍），[1] 为上一拍
// 移位方向：新值从高位进入，低位为较新的值
always @ (posedge clk) begin
  if(!rstn) begin
    uart_rx_delay <= 2'b00;
  end
  else begin
    uart_rx_delay <= {uart_rx, uart_rx_delay[1]};  // UART 低位先发，移位后 [0] 为最新稳定值
  end
end

// 波特率计数器
// baud_en 为高时运行，计到 CYCLE-1 后归零（循环计数）
// baud_en 拉低时立即清零（状态机强制回 IDLE 时触发）
always @ (posedge clk) begin
  if(!rstn) begin
    baud_count <= 0;
  end
  else begin
    if(!baud_en) begin
        baud_count <= 0;                  // baud_en 无效，计数器清零
    end
    else if(baud_count == CYCLE - 1) begin
        baud_count <= 0;                  // 计满一个波特率周期，归零重计
    end
    else begin
        baud_count <= baud_count + 1;       // 正常递增
    end
  end
end

// 采样脉冲生成（baud_pulse）
// 在每个波特率周期的中间（CYCLE/2 - 1 处）产生一个时钟宽的高脉冲
// 用于在数据位中央采样，提高抗噪性
always @ (posedge clk) begin
  if(!rstn) begin
    baud_pulse <= 1'b0;
  end
  else begin
    if(baud_count == CYCLE / 2 - 1) begin
      baud_pulse <= 1'b1;   // 位中央时刻，产生采样脉冲
    end
    else begin
      baud_pulse <= 1'b0;
    end
  end
end

// 状态机：状态转移（时序逻辑）
//
// 状态转移条件（对应图 3.9）：
//   IDLE  → START  : rx_negedge == 1（检测到起始位下降沿）
//   *     → IDLE   : !baud_en（任意状态下波特率计数器被拉低，强制回空闲）
//   *     → next   : baud_en && baud_count == CYCLE-1（一个波特率位结束，按 next_state 跳转）
//   READ  → IDLE   : rx_data_valid && rx_ready（上层已读走数据）
//   READ  → IDLE   : bit_count == TOTAL_BITS-1 && baud_count == CYCLE-2（等待超时，强制回空闲）
always @ (posedge clk) begin
  if(!rstn) begin
    current_state <= IDLE;
  end
  else begin
    if(current_state == IDLE && rx_negedge) begin
      // IDLE → START：空闲态检测到 rx 下降沿，进入起始态
      current_state <= next_state;
    end
    else if(!baud_en) begin
      // 任意状态 → IDLE：baud_en 被拉低，强制回空闲态
      // （对应图中从 START/DATA/PARITY/READ 返回 IDLE 的 !baud_en 弧）
      current_state <= IDLE;
    end
    else if(baud_en && baud_count == CYCLE - 1) begin
      // 一个波特率周期结束，跳转到 next_state
      // （START→DATA、DATA→DATA/PARITY/READ、PARITY→READ）
      current_state <= next_state;
    end
    else if(rx_ready && rx_data_valid) begin
      // READ → IDLE：上层(PS)已就绪并读走数据
      // （对应图中 READ→IDLE 的 rx_data_valid && rx_ready 弧）
      current_state <= next_state;
    end
    else if(bit_count == TOTAL_BITS - 1 && baud_count == CYCLE - 2) begin
      // READ 等待超时，强制回空闲态
      // 使用 CYCLE-2 而非 CYCLE-1，使停止位略短以保证时序余量
      current_state <= IDLE;
    end
  end
end

// 状态机：下一状态逻辑（组合逻辑）
//
// DATA 状态的分支（对应图 3.9 DATA 节点出发的三条弧）：
//   bit_count < DATA_BITS-1               → DATA   （数据位未接收完，继续留在 DATA）
//   bit_count == DATA_BITS-1, PARITY==0   → READ   （无校验，直接进入 READ）
//   bit_count == DATA_BITS-1, PARITY!=0   → PARITY （需要校验，进入 PARITY）
//
// READ 状态的分支（对应图 3.9 READ 节点的自环与出弧）：
//   rx_data_valid && rx_ready           → IDLE   （数据被读走）
//   !rx_data_valid || !rx_ready         → READ   （数据未被读走，继续等待）
always @ (*) begin
  case(current_state)
    IDLE: begin
      next_state = START;           // 空闲态的下一状态固定为 START
    end
    START: begin
      next_state = DATA;            // 起始位结束，进入数据接收态
    end
    DATA: begin
      if(bit_count == DATA_BITS - 1) begin  // 最后一个数据位正在接收
        if(PARITY_TYPE == 0) begin
          next_state = READ;        // 无奇偶校验，跳过 PARITY 直接进入 READ
        end
        else begin
          next_state = PARITY;      // 有奇偶校验，进入 PARITY 态
        end
      end
      else begin
        next_state = DATA;          // 数据位未接收完，继续留在 DATA
      end
    end
    PARITY: begin
      next_state = READ;            // 奇偶位接收完毕，进入 READ 态
    end
    READ: begin
      if(rx_data_valid && rx_ready) begin
        next_state = IDLE;          // 数据已被上层读走，返回空闲态
      end
      else begin
        next_state = READ;          // 数据尚未被读走，继续等待（READ 自环）
      end
    end
    default: begin
      next_state = IDLE;            // 异常状态，强制回空闲
    end
  endcase
end

// 状态机：各状态的输出与寄存器操作（时序逻辑）
always @ (posedge clk) begin
  if(!rstn) begin
    baud_en           <= 1'b0;
    rx_data_buffer       <= 'h0;
    bit_count              <= 'h0;
    parity_check_success <= 1'b0;
    rx_data_valid        <= 1'b0;
  end
  else begin
    case(current_state)

      // ----------------------------------------------------------
      // IDLE：空闲态
      // 复位各寄存器；检测到 rx 下降沿后使能波特率计数器
      // ----------------------------------------------------------
      IDLE: begin
        bit_count              <= 'h0;   // 清零位计数器
        rx_data_buffer       <= 'h0;   // 清空数据缓冲区
        parity_check_success <= 1'b0;  // 清除校验结果
        if(rx_negedge) begin
          baud_en <= 1'b1;   // 检测到起始位下降沿，启动波特率计数器（进入 START）
        end
        else begin
          baud_en <= 1'b0;   // 无下降沿，保持计数器停止
        end
      end

      // ----------------------------------------------------------
      // START：起始态
      // 在位中央（baud_pulse 处）再次验证 rx 是否为低电平
      // 若 rx 为高（误触发），则拉低 baud_en 强制回 IDLE
      // （对应图中 START → IDLE 的 !baud_en 路径）
      // ----------------------------------------------------------
      START: begin
        if(baud_pulse && uart_rx_delay[0]) // 起始位中央采样：若 rx 为高则为误触发
          baud_en <= 1'b0;              // 拉低 baud_en，下一拍状态机回到 IDLE
        end                                // 重新等待真正的起始下降沿

      // ----------------------------------------------------------
      // DATA：数据接收态
      // 在每位中央（baud_pulse）移位采样，UART 低位先发故从高位移入
      // 每接收完一位（baud_count == CYCLE-1）bit_count 递增
      // 无校验时预先置 parity_check_success 为 1
      // ----------------------------------------------------------
      DATA: begin
        if(baud_pulse) begin
          // 在位中央采样，将新位从高位移入，低位向右移出（LSB 先接收）
          rx_data_buffer <= {uart_rx_delay[0], rx_data_buffer[DATA_BITS-1 : 1]};
        end
        else if(baud_count == CYCLE - 1) begin
          bit_count <= bit_count + 1;   // 一个数据位结束，位计数器加 1
        end
        // 奇偶校验预处理
        if(PARITY_TYPE == 0) begin
          parity_check_success <= 1'b1;  // 无校验模式，直接标记校验成功
        end
        else begin
          parity_check_success <= 1'b0;  // 有校验模式，等到 PARITY 态再判断
        end
      end

      // ----------------------------------------------------------
      // PARITY：奇偶校验态
      // 在位中央（baud_pulse）采样奇偶位，结合 odd_ones 判断校验是否通过
      //   奇校验（PARITY_TYPE==1）：数据位与奇偶位合计 1 的个数为奇数 → 通过
      //   偶校验（PARITY_TYPE==2）：数据位与奇偶位合计 1 的个数为偶数 → 通过
      // ----------------------------------------------------------
      PARITY: begin
        if(baud_pulse) begin
          if(PARITY_TYPE == 1 && (odd_ones ^ uart_rx_delay[0])) begin
            // 奇校验：rx_data_buffer 中奇数个 1，且奇偶位使总数保持奇数 → 通过
            parity_check_success <= 1'b1;
          end
          else if(PARITY_TYPE == 2 && !(odd_ones ^ uart_rx_delay[0])) begin
            // 偶校验：rx_data_buffer 中偶数个 1，且奇偶位使总数保持偶数 → 通过
            parity_check_success <= 1'b1;
          end
          else begin
            parity_check_success <= 1'b0;  // 校验失败
          end
        end
        if(baud_count == CYCLE - 1) begin
           bit_count = bit_count + 1;   // 奇偶位结束，位计数器加 1
        end
      end

      // ----------------------------------------------------------
      // READ：读取态
      // 校验通过后，置 rx_data_valid 高通知上层读取数据
      // 退出条件（对应图中 READ 节点出发的弧）：
      //   ① rx_data_valid && rx_ready：上层已读走数据 → 清除 valid，回 IDLE
      //   ② bit_count == TOTAL_BITS-1 && baud_count == CYCLE-2：等待超时 → 同上
      // 若校验失败，直接清除 valid 并拉低 baud_en 回 IDLE
      // ----------------------------------------------------------
      READ: begin
        if(parity_check_success) begin
          if(rx_data_valid && rx_ready) begin
            // 上层已就绪并读走数据（READ → IDLE）
            rx_data_valid <= 1'b0;  // 清除数据有效标志
            baud_en    <= 1'b0;  // 拉低 baud_en，状态机回到 IDLE
          end
          else begin
            if(bit_count == TOTAL_BITS - 1 && baud_count == CYCLE - 2) begin
              // 等待超时，上层未在规定时间内读取数据（READ → IDLE）
              rx_data_valid <= 1'b0;  // 清除数据有效标志
              baud_en    <= 1'b0;  // 拉低 baud_en，回 IDLE
            end
            else begin
              // 继续等待上层读取（READ 自环：!rx_data_valid || !rx_ready）
              rx_data_valid <= 1'b1;  // 保持 rx_data_valid 高，通知上层数据就绪
              if(baud_count == CYCLE - 1) begin
                bit_count = bit_count + 1;  // 等待期间继续计位，用于超时判断
              end
            end
          end
        end
        else begin
          // 奇偶校验失败，数据无效，直接回 IDLE
          rx_data_valid <= 1'b0;
          baud_en    <= 1'b0;
        end
      end

    endcase
  end
end

endmodule

// 学习笔记：常见疑问解答                                                                                                                                             
// ------------------------------------------------------------                                                                                                       
// Q1：WAIT_BITS 参数是什么意思？                                                                                                                                     
// ------------------------------------------------------------                                                                                                       
// WAIT_BITS 是进入 READ 状态后，等待上层读取数据的最大时长，单位是"波特率位数"。                                                                                     
// 例如：波特率 9600，WAIT_BITS=8，则每位约 104µs，最长等待 ≈ 833µs。                                                                                                 
// 若上层在此时间内未拉高 rx_ready 读走数据，状态机超时强制回 IDLE，丢弃本帧。                                                                                        
// 对应代码：bit_count == TOTAL_BITS-1 && baud_count == CYCLE-2 时触发超时。                                                                                              
// 其中 TOTAL_BITS = DATA_BITS + PARITY_BIT + STOP_BITS + WAIT_BITS，                                                                                                 
// 前三项是真实帧位，WAIT_BITS 是追加的超时计数配额。                                                                                                                 
// ------------------------------------------------------------                                                                                                       
// Q2：rx_data、rx_data_valid、rx_ready 三个信号有什么区别？                                                                                                          
// ------------------------------------------------------------                                                                                                       
// 三者构成握手协议，各司其职：                                                                                                                                       
//   rx_data       —— 数据线，被动输出接收到的数据内容，本身不表示任何状态                                                                                            
//   rx_data_valid —— 由本模块驱动，高电平表示"我已收完一帧，数据线上内容有效"                                                                                        
//   rx_ready      —— 由上层模块驱动，高电平表示"我现在能接收，请把数据给我"                                                                                          
//                                                                                                                                                                    
// 只有 rx_data_valid && rx_ready 同时为高，才完成一次握手（数据被读走）。                                                                                            
//                                                                                                                                                                    
// 三种时序情况：                                                                                                                                                     
//   ① rx_ready 一直为高：valid 拉高后立即握手，数据瞬间被读走                                                                                                        
//   ② rx_ready 稍晚拉高：valid 保持等待，直到 ready 到来才握手                                                                                                       
//   ③ rx_ready 始终为低：等待 WAIT_BITS 个位时长后超时，丢帧回 IDLE                                                                                                  
// ------------------------------------------------------------                                                                                                       
// Q3：baud_pulse 采样脉冲那段逻辑是在做什么？
// ------------------------------------------------------------                                                                                                       
// 目的：在每个数据位的正中间采样，而不是在边沿采样，以提高抗噪性。                                                                                                   
//                                                                                                                                                                    
// UART 数据位在传输时，边沿附近信号不稳定，中间最稳定：                                                                                                              
//   |<-------- CYCLE 个时钟周期 ------->|                                                                                                                            
//   ‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾                                                                                                                               
//   ^边沿（不稳定）        ^中间（最稳定，在此采样）                                                                                                                 
//                                                                                                                                                                    
// baud_count 从 0 数到 CYCLE-1，当数到 CYCLE/2-1 时产生一拍高脉冲（baud_pulse）。                                                                                      
// 用 CYCLE/2-1 而非 CYCLE/2 是因为寄存器赋值有一拍延迟，提前一拍写入使脉冲                                                                                           
// 恰好出现在第 CYCLE/2 拍，即位的中央。                                                                                                                              
// DATA 和 PARITY 状态下只在 baud_pulse 为高的那一拍读取 rx 信号，每位采样一次。                                                                                      
// ------------------------------------------------------------                                                                                                       
// Q4：超时判断为何用 CYCLE-2 而不是 CYCLE-1？                                                                                                                        
// ------------------------------------------------------------                                                                                                       
// 原因：避免与状态转移块中 "baud_count == CYCLE-1" 条件发生冲突。                                                                                                      
//                                                                                                                                                                    
// 状态转移块的 else-if 链（互斥）：                                                                                                                                  
//   else if(baud_en && baud_count == CYCLE - 1)  → 正常位结束跳转（条件A）                                                                                          
//   ...                                                                                                                                                              
//   else if(bit_count == TOTAL_BITS-1 && baud_count == CYCLE - 2)  → 超时回 IDLE（条件C）                                                                                
//                                                                                                                                                                    
// 若改用 CYCLE-1：baud_count 到 CYCLE-1 时条件A优先命中，                                                                                                              
//   current_state <= next_state（READ 的 next_state 仍是 READ），                                                                                                    
//   条件C 永远不会执行，超时逻辑完全失效，模块卡死在 READ 态。                                                                                                       
//                                                                                                                                                                    
// 用 CYCLE-2：条件A 不满足，条件C 正常触发，状态回 IDLE，                                                                                                            
//   同时输出块也清除 baud_en 和 rx_data_valid，逻辑完整一致。                                                                                                     
// 代价是最后一位提前 2 个时钟结束，对 UART 时序几乎无影响。                                                                                                          
// ------------------------------------------------------------                                                                                                       
// Q5：uart_rx_delay[0] 是什么意思？                                                                                                                                  
// ------------------------------------------------------------                                                                                                       
// uart_rx_delay 是对 uart_rx 输入打两拍的移位寄存器：                                                                                                                
//   uart_rx_delay <= {uart_rx, uart_rx_delay[1]};                                                                                                                    
//                                                                                                                                                                    
// 每拍新值从高位移入：                                                                                                                                               
//   uart_rx_delay[1] = 当前拍的 uart_rx（最新，但可能有亚稳态）                                                                                                      
//   uart_rx_delay[0] = 上一拍的 uart_rx（延迟一拍，亚稳态已消除，稳定可用）                                                                                          
//                                                                                                                                                                    
// 因此代码中凡是需要读取稳定 rx 值的地方都用 uart_rx_delay[0]。                                                                                                      
// rx_negedge 检测也基于此：                                                                                                                                          
//   assign rx_negedge = (uart_rx_delay == 2'b01);  // [1]=0（新）, [0]=1（旧）→ 下降沿                                                                               
// ------------------------------------------------------------                                                                                                       
// Q6：为什么 RX 需要打拍和中央采样，而 TX 不需要？                                                                                                                   
// ------------------------------------------------------------                                                                                                       
// TX 是发送方，信号由本模块自己产生，完全在本时钟域内生成，不存在跨时钟域问题，                                                                                      
// 不需要采样，信号本身就是稳定的。                                                                                                                                   
//                                                                                                                                                                    
// RX 是接收方，uart_rx 来自外部设备，与本地时钟完全没有同步关系：                                                                                                    
//   外部设备（不同时钟） → uart_rx 引脚 → 本模块时钟域（跨域，有亚稳态风险）                                                                                         
//                                                                                                                                                                    
// 两个措施各解决一个问题：                                                                                                                                           
//   uart_rx_delay 打两拍  —— 消除亚稳态（给信号时间稳定下来）                                                                                                        
//   baud_pulse 中央采样   —— 避开位边沿的跳变区，选取最稳定时刻读值                                                                                                  
// ------------------------------------------------------------                                                                                                       
// Q7：rx_data_buffer 存的是串行数据还是并行数据？                                                                                                                    
// ------------------------------------------------------------                                                                                                       
// 存的是并行数据。                                                                                                                                                   
// rx_data_buffer 是 DATA_BITS 位宽的寄存器，通过移位操作将串行输入拼成并行输出。                                                                                     
//                                                                                                                                                                    
// 每次采样将新位从高位移入、整体右移（因为 UART LSB 先发）：                                                                                                         
//   rx_data_buffer <= {uart_rx_delay[0], rx_data_buffer[DATA_BITS-1 : 1]};                                                                                           
//                                                                                                                                                                    
// 以接收 0xA5 = 1010_0101（LSB 先发）为例：                                                                                                                          
//   收第1位(1): 1000_0000                                                                                                                                            
//   收第2位(0): 0100_0000                                                                                                                                            
//   收第3位(1): 1010_0000                                                                                                                                            
//   ...                                                                                                                                                              
//   收第8位(1): 1010_0101  ← 完整字节，通过 assign rx_data = rx_data_buffer 输出  