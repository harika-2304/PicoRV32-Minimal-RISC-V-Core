module picorv32 #(
    parameter XLEN = 32
)(
    input wire clk,
    input wire reset,
    output reg [XLEN-1:0] pc,
    input wire [31:0] instr,
    output reg [XLEN-1:0] mem_addr,
    output reg [XLEN-1:0] mem_wdata,
    input wire [XLEN-1:0] mem_rdata,
    output reg mem_we
);

    reg [XLEN-1:0] regs [0:31];

    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    wire [XLEN-1:0] imm_i =
        {{20{instr[31]}}, instr[31:20]};

    wire [XLEN-1:0] imm_s =
        {{20{instr[31]}}, instr[31:25], instr[11:7]};

    integer i;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc <= 0;
            mem_addr <= 0;
            mem_wdata <= 0;
            mem_we <= 0;
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 0;
        end else begin
            mem_we <= 0;
            case (opcode)

                // ADDI
                7'b0010011: begin
                    if (funct3 == 3'b000 && rd != 0)
                        regs[rd] <= regs[rs1] + imm_i;
                    pc <= pc + 4;
                end

                // ADD and SUB
                7'b0110011: begin
                    if (rd != 0) begin
                        if (funct3 == 3'b000) begin
                            if (funct7 == 7'b0100000)
                                regs[rd] <= regs[rs1] - regs[rs2];
                            else
                                regs[rd] <= regs[rs1] + regs[rs2];
                        end
                        else if (funct3 == 3'b111)
                            regs[rd] <= regs[rs1] & regs[rs2];
                        else if (funct3 == 3'b110)
                            regs[rd] <= regs[rs1] | regs[rs2];
                    end
                    pc <= pc + 4;
                end

                // LOAD WORD
                7'b0000011: begin
                    mem_addr <= regs[rs1] + imm_i;
                    if (funct3 == 3'b010 && rd != 0)
                        regs[rd] <= mem_rdata;
                    pc <= pc + 4;
                end

                // STORE WORD
                7'b0100011: begin
                    mem_addr <= regs[rs1] + imm_s;
                    mem_wdata <= regs[rs2];
                    mem_we <= 1;
                    pc <= pc + 4;
                end

                default: pc <= pc + 4;

            endcase
            regs[0] <= 0;
        end
    end

endmodule