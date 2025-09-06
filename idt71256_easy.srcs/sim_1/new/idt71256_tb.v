module tb_main;
reg clk;                          // 时钟（测试台生成）
wire [14:0] idt_address;          // 地址总线（DUT输出）
wire idt_cs;                      // 片选（DUT输出）
wire idt_oe;                      // 读使能（DUT输出）
wire idt_we;                      // 写使能（DUT输出）
wire [7:0] idt_data;             // 双向数据总线：必须明确声明为 inout 类型！

// 2. 双向总线驱动逻辑修正：用“使能信号”控制测试台是否驱动总线（避免不定态）
//reg [7:0] tb_data_out;            // 测试台要输出到总线的数据
//reg tb_data_en;                   // 测试台总线驱动使能（1=驱动，0=高阻）
// 双向总线赋值规则：测试台使能时驱动，否则释放（由DUT驱动）
//assign idt_data = tb_data_en ? tb_data_out : 8'hzz;
//assign data_inout=link?data_in_t:1’bz;
assign idt_data = idt_we?   8'h5a:8'bzzzzzzzz;
// initial begin
// force idt_data=8'ha5;
// end 
// 3. 生成MHz时钟（周期2ns）
initial begin
    clk = 1'b0;
    forever #1 clk = ~clk;  // 每10ns翻转一次
end


// 5. 实例化DUT（确保端口名与DUT完全一致，无拼写错误！）
main u_main(
    .clk(clk),                  // 时钟连接
    .idt_address(idt_address),  // 地址总线连接
    .idt_cs(idt_cs),            // 片选连接
    .idt_oe(idt_oe),            // 读使能连接
    .idt_we(idt_we),            // 写使能连接
    .idt_data(idt_data)         // 双向数据总线：必须与DUT端口名完全一致！
);

endmodule