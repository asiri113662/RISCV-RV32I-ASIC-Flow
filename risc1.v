// program counter
module program_counter(
    input clk,
    input rst,
    input [31:0] pc_in,
    output reg [31:0] pc_out
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= 32'b0;
        else
            pc_out <= pc_in;
    end
endmodule

// pc+4
module pcplus4(
    input [31:0] frompc,
    output [31:0] nextopc
);
    assign nextopc = frompc + 32'd4;
endmodule

// instruction memory
module instruction_mem(
    input clk,
    input rst,
    input [31:0] instruction_add,
    output reg [31:0] instruction_out
);
    integer i;
    reg [31:0] inst_mem [63:0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 64; i = i + 1)
                inst_mem[i] <= 32'b0;
            instruction_out <= 32'b0;
        end else begin
            instruction_out <= inst_mem[instruction_add[7:2]];
        end
    end
endmodule

// register file
module register_file(
    input clk,
    input rst,
    input reg_write,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);
    integer i;
    reg [31:0] register [31:0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                register[i] <= 32'b0;
        end else if (reg_write && (rd != 5'b0)) begin
            register[rd] <= write_data;
        end
    end

    assign read_data1 = (rs1 == 5'b0) ? 32'b0 : register[rs1];
    assign read_data2 = (rs2 == 5'b0) ? 32'b0 : register[rs2];
endmodule

// immediate generator
module imm_gen(
    input [6:0] opcode,
    input [31:0] instruction,
    output reg [31:0] imm_out
);
    always @(*) begin
        case (opcode)
            7'b0000011, // Load (lw)
            7'b0010011: // I-type ALU (addi)
                imm_out = {{20{instruction[31]}}, instruction[31:20]};
            7'b0100011: // Store (sw)
                imm_out = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            7'b1100011: // Branch (beq)
                imm_out = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            default:
                imm_out = 32'b0;
        endcase
    end
endmodule

// control unit
module control_unit(
    input [6:0] instruction,
    output reg branch,
    output reg mem_read,
    output reg mem_to_reg,
    output reg [1:0] aluop,
    output reg mem_write,
    output reg alusrc,
    output reg reg_write
);
    always @(*) begin
        {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b000000_00;
        case (instruction)
            7'b0110011: {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b001000_10; // R-type
            7'b0010011: {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b101000_00; // I-type
            7'b0000011: {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b111100_00; // load
            7'b0100011: {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b100010_01; // store
            7'b1100011: {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b000001_01; // branch
            default:    {alusrc, mem_to_reg, reg_write, mem_read, mem_write, branch, aluop} = 8'b000000_00;
        endcase
    end
endmodule

// alu unit
module alu_unit(
    input [31:0] a,
    input [31:0] b,
    input [3:0] control_line,
    output reg [31:0] alu_result,
    output reg zero
);
    always @(*) begin
        case (control_line)
            4'b0000: begin zero = 1'b0; alu_result = a & b; end
            4'b0001: begin zero = 1'b0; alu_result = a | b; end
            4'b0010: begin zero = 1'b0; alu_result = a + b; end
            4'b0110: begin
                alu_result = a - b;
                zero = (alu_result == 32'b0) ? 1'b1 : 1'b0;
            end
            default: begin zero = 1'b0; alu_result = 32'b0; end
        endcase
    end
endmodule

// alu control unit
module alu_control_unit(
    input [1:0] aluop,
    input funct7,
    input [2:0] funct3,
    output reg [3:0] control_line
);
    always @(*) begin
        case ({aluop, funct7, funct3})
            6'b00_0_000,
            6'b00_1_000: control_line = 4'b0010; // ADD (load/store/addi)
            6'b01_0_000,
            6'b01_1_000: control_line = 4'b0110; // SUB (branch)
            6'b10_0_000: control_line = 4'b0010; // ADD (R-type)
            6'b10_1_000: control_line = 4'b0110; // SUB (R-type)
            6'b10_0_111: control_line = 4'b0000; // AND (R-type)
            6'b10_0_110: control_line = 4'b0001; // OR  (R-type)
            default:     control_line = 4'b0010;
        endcase
    end
endmodule

// data memory
module data_memory(
    input clk,
    input rst,
    input mem_write,
    input mem_read,
    input [31:0] address,
    input [31:0] write_data,
    output [31:0] mem_data_out
);
    integer i;
    reg [31:0] dmem [63:0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 64; i = i + 1)
                dmem[i] <= 32'b0;
        end else if (mem_write) begin
            dmem[address[7:2]] <= write_data;
        end
    end

    assign mem_data_out = mem_read ? dmem[address[7:2]] : 32'b0;
endmodule

// multiplexers
module mux1(
    input select,
    input [31:0] a1,
    input [31:0] b1,
    output [31:0] mux1_out
);
    assign mux1_out = (select == 1'b0) ? a1 : b1;
endmodule

module mux2(
    input select,
    input [31:0] a2,
    input [31:0] b2,
    output [31:0] mux2_out
);
    assign mux2_out = (select == 1'b0) ? a2 : b2;
endmodule

module mux3(
    input select,
    input [31:0] a3,
    input [31:0] b3,
    output [31:0] mux3_out
);
    assign mux3_out = (select == 1'b0) ? a3 : b3;
endmodule

// unique and gate name
module riscv_and_gate(
    input branch,
    input zero,
    output gate_out
);
    assign gate_out = branch & zero;
endmodule

// unique adder name
module riscv_adder(
    input [31:0] pc_out,
    input [31:0] imm_out,
    output [31:0] sum
);
    assign sum = pc_out + imm_out;
endmodule

// all modules instantiate here
module top(
    input clk,
    input rst,
    output [31:0] pc_out_debug,
    output [31:0] alu_result_debug,
    output [31:0] write_back_debug
);
    wire [31:0] pc_top, instruction_top, rd1_top, rd2_top, imm_top, mux1_top, sum_top, nextopc_top, pcin_top, address_top, mem_data_top, write_back_top;
    wire reg_write_top, alusrc_top, zero_top, branch_top, sel2_top, memtoreg_top, memwrite_top, memread_top;
    wire [1:0] aluop_top;
    wire [3:0] control_top;

    assign pc_out_debug     = pc_top;
    assign alu_result_debug = address_top;
    assign write_back_debug = write_back_top;

    // program counter
    program_counter pc (.clk(clk),.rst(rst),.pc_in(pcin_top),.pc_out(pc_top));

    // pc_adder
    pcplus4 pc_adder (.frompc(pc_top),.nextopc(nextopc_top));

    // instruction memory
    instruction_mem inst_mem (.clk(clk),.rst(rst),.instruction_add(pc_top),.instruction_out(instruction_top));

    // register file
    register_file reg_file (.clk(clk),.rst(rst),.reg_write(reg_write_top),.rs1(instruction_top[19:15]),.rs2(instruction_top[24:20]),.rd(instruction_top[11:7]),.write_data(write_back_top),.read_data1(rd1_top),.read_data2(rd2_top));

    // immediate generator
    imm_gen imm_gen_inst (.opcode(instruction_top[6:0]),.instruction(instruction_top),.imm_out(imm_top));

    // control unit
    control_unit ctrl_unit (.instruction(instruction_top[6:0]),.branch(branch_top),.mem_read(memread_top),.mem_to_reg(memtoreg_top),.aluop(aluop_top),.mem_write(memwrite_top),.alusrc(alusrc_top),.reg_write(reg_write_top));

    // alu control unit
    alu_control_unit alu_ctrl (.aluop(aluop_top),.funct7(instruction_top[30]),.funct3(instruction_top[14:12]),.control_line(control_top));

    // alu unit
    alu_unit alu_inst (.a(rd1_top),.b(mux1_top),.control_line(control_top),.alu_result(address_top),.zero(zero_top));

    // alu mux
    mux1 alu_mux (.select(alusrc_top),.a1(rd2_top),.b1(imm_top),.mux1_out(mux1_top));

    // branch adder
    riscv_adder branch_adder (.pc_out(pc_top),.imm_out(imm_top),.sum(sum_top));

    // and gate
    riscv_and_gate br_and (.branch(branch_top),.zero(zero_top),.gate_out(sel2_top));

    // next pc mux
    mux2 pc_mux (.select(sel2_top),.a2(nextopc_top),.b2(sum_top),.mux2_out(pcin_top));

    // data memory
    data_memory data_mem (.clk(clk),.rst(rst),.mem_write(memwrite_top),.mem_read(memread_top),.address(address_top),.write_data(rd2_top),.mem_data_out(mem_data_top));

    // write-back mux
    mux3 wb_mux (.select(memtoreg_top),.a3(address_top),.b3(mem_data_top),.mux3_out(write_back_top));
endmodule

