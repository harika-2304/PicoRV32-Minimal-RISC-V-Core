`timescale 1ns/1ps

module picorv32_tb;

    reg clk = 0;
    reg reset = 1;

    wire [31:0] pc;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire mem_we;
    reg [31:0] mem_rdata = 0;
    reg [31:0] instr;

    picorv32 uut (
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instr(instr),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_rdata(mem_rdata),
        .mem_we(mem_we)
    );

    always #5 clk = ~clk;

    always @(*) begin
        case (pc)
            0:  instr = 32'h00A00093; // ADDI x1, x0, 10
            4:  instr = 32'h00500113; // ADDI x2, x0, 5
            8:  instr = 32'h002081B3; // ADD x3, x1, x2
            12: instr = 32'h40208233; // SUB x4, x1, x2
            16: instr = 32'h0020F2B3; // AND x5, x1, x2
            20: instr = 32'h0020E333; // OR x6, x1, x2
            default: instr = 32'h00000013;
        endcase
    end

    initial begin
        $dumpfile("picorv32.vcd");
        $dumpvars(0, picorv32_tb);

        #20 reset = 0;
        #100;

        $display("x1 = %0d", uut.regs[1]);
        $display("x2 = %0d", uut.regs[2]);
        $display("x3 = %0d", uut.regs[3]);
        $display("x4 = %0d", uut.regs[4]);
        $display("x5 = %0d", uut.regs[5]);
        $display("x6 = %0d", uut.regs[6]);

        if (uut.regs[3] == 15 &&
            uut.regs[4] == 5 &&
            uut.regs[5] == 0 &&
            uut.regs[6] == 15)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule