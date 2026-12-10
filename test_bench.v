`timescale 1ns / 1ps

module tb_riscv;
    reg clk;
    reg rst;
    wire [31:0] pc_out_debug;
    wire [31:0] alu_result_debug;
    wire [31:0] write_back_debug;

    // Top module instantiation
    top uut (
        .clk(clk),
        .rst(rst),
        .pc_out_debug(pc_out_debug),
        .alu_result_debug(alu_result_debug),
        .write_back_debug(write_back_debug)
    );

    // 10ns Clock generation (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        // Waveform dump 
        $dumpfile("riscv_sim.vcd");
        $dumpvars(0, tb_riscv);

    
        rst = 1;
        #12;
        rst = 0;

        
        // [0] addi x1, x0, 10   -> x1 = 10
        uut.inst_mem.inst_mem[0] = 32'h00A00093;

        // [1] addi x2, x0, 5    -> x2 = 5
        uut.inst_mem.inst_mem[1] = 32'h00500113;

        // [2] add  x3, x1, x2   -> x3 = x1 + x2 (10 + 5 = 15)
        uut.inst_mem.inst_mem[2] = 32'h002081B3;

        // [3] sub  x4, x1, x2   -> x4 = x1 - x2 (10 - 5 = 5)
        uut.inst_mem.inst_mem[3] = 32'h40208233;

        // [4] sw   x3, 0(x0)    -> Data Memory[0] = x3 (15)
        uut.inst_mem.inst_mem[4] = 32'h00302023;

        // [5] lw   x5, 0(x0)    -> x5 = Data Memory[0] (15)
        uut.inst_mem.inst_mem[5] = 32'h00002283;

        // [6] nop (addi x0, x0, 0)
        uut.inst_mem.inst_mem[6] = 32'h00000013;

        
        #90;
        $finish;
        
    end

endmodule