module main(
    input clk,
    output reg [7:0] idt_address,
    output reg idt_cs,
    output reg idt_we,
    output reg idt_oe,
    inout [7:0] idt_data
);

// 状态定义
parameter idle = 0;
parameter state_read_addr_valid = 1;
parameter state_read_down = 2;
parameter state_read_read_data = 3;
parameter state_read_up = 4;
parameter state_read_done = 5;

// 写操作状态定义 川川是大帅逼
parameter state_write_addr_valid = 6;
parameter state_write_down = 7;
parameter state_write_valid = 8;
parameter state_write_up = 9;
parameter state_write_done = 10;

reg [5:0] pr_state = idle;
reg [5:0] nx_state = idle;

reg [7:0] readdata;
reg [7:0] data_to_write = 8'hA5; // 要写入的数据A5
reg [7:0] target_address = 15'b1; // 目标地址1

reg [15:0] cnt=0;

//assign idt_data = (idt_we == 0) ? 8'hA5 : 8'bzzzzzzzz;
assign idt_data = 8'bzzzzzzzz;
//assign idt_data = (pr_state == idle) ? 8'hA5 : 8'bzzzzzzzz;

always @(posedge clk) begin
    pr_state <= nx_state;
end

// 状态转移逻辑
always @(*) begin
    case(pr_state)
        idle: nx_state <= (cnt == 5) ? state_read_addr_valid : idle;
        
        // 读操作状态转移
        state_read_addr_valid: nx_state <= (cnt == 10) ? state_read_down : state_read_addr_valid;
        state_read_down: nx_state <= (cnt == 15) ? state_read_read_data : state_read_down;
        state_read_read_data: nx_state <= (cnt == 40) ? state_read_up : state_read_read_data;
        state_read_up: nx_state <= (cnt == 60) ? state_read_done : state_read_up;
        //state_read_done:   nx_state <= state_write_addr_valid; 
        state_read_done:   nx_state <= idle;
        
        // // 写操作状态转移
        // state_write_addr_valid: nx_state <= (cnt == 60) ? state_write_cs_down : state_write_addr_valid;
        // state_write_cs_down: nx_state <= (cnt == 65) ? state_write_we_down : state_write_cs_down;
        // state_write_we_down: nx_state <= (cnt == 70) ? state_write_data_valid : state_write_we_down;
        // state_write_data_valid: nx_state <= (cnt == 81) ? state_write_we_up : state_write_data_valid;
        // state_write_we_up: nx_state <= (cnt == 95) ? state_write_cs_up : state_write_we_up;
        // state_write_cs_up: nx_state <= (cnt == 100) ? state_write_done : state_write_cs_up;
        state_write_done: nx_state <= idle; 
        default: nx_state <= idle;
    endcase
end

// 计数器逻辑
always @(posedge clk) begin
    if (pr_state == state_read_done) 
        cnt <= 0;
    else
        cnt <= cnt +1;
end

// 地址控制
always @(posedge clk) begin
    if (pr_state == idle)
        idt_address <= target_address; // 设置目标地址
end

// CS、OE、WE 控制
always @(posedge clk) begin
    case(pr_state)
        idle: begin
            idt_cs <= 1;
            idt_oe <= 1;
            idt_we <= 1;
        end
        // 读操作控制
        state_read_down: begin idt_oe <= 0; idt_cs <= 0; idt_we <= 1; end
        
        state_read_up: begin 
            idt_cs <= 1;
            idt_oe <= 1;
            idt_we <= 1;
        end
        // // 写操作控制
        // state_write_cs_down: begin idt_cs <= 0; idt_oe <= 0; end 
        // state_write_we_down: idt_we <= 0;
        // state_write_we_up: idt_we <= 1;
        // state_write_cs_up: begin idt_cs <= 1; idt_oe <= 1; end
        default: ; // 保持当前值
    endcase
end

// 读取数据
always @(posedge clk) begin
    if (pr_state == state_read_read_data)
        readdata <= idt_data;
end

// 调试模块
ila_0 ila_0(
    .clk(clk),
    .probe0(pr_state),
    .probe1(idt_address),
    .probe2(idt_cs),
    .probe3(idt_oe),
    .probe4(idt_we),
    .probe5(idt_data),
    .probe6(readdata),
    .probe7(first_read_done),
    .probe8(cnt)
);

endmodule