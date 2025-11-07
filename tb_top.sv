`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.10.2025 12:25:49
// Design Name: 
// Module Name: tb_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// Interface
interface multiplier_if(input logic clk);
    logic rst;
    logic [63:0] A;
    logic [63:0] B;
    logic [127:0] P;
    modport DUT(input clk, rst, A, B, output P);
    modport TB(input clk, output rst, A, B, input P);
endinterface

// Transaction class
class multiplier_transaction;
    rand bit [63:0] A, B;
    bit [127:0] expected;
    bit [127:0] P;

    constraint limit_values {
        A[63:32] == 0;
        B[63:32] == 0;
    }

    function void compute_expected();
        expected = A * B;
    endfunction

    function void display(string tag = "");
        $display("[%s] A=%h B=%h Exp=%h Got=%h => %s",
                 tag, A, B, expected, P, (expected === P) ? "PASS" : "FAIL");
    endfunction
endclass

// Generator class
class multiplier_generator;
    multiplier_transaction tr;

    function new();
        tr = new();
    endfunction

    function multiplier_transaction generated();
        assert(tr.randomize());
        tr.compute_expected();
        return tr;
    endfunction
endclass

// Driver class
class multiplier_driver;
    virtual multiplier_if.TB vif;

    function new(virtual multiplier_if.TB vif);
        this.vif = vif;
    endfunction

    task apply(multiplier_transaction tr);
        @(posedge vif.clk);
        vif.A <= tr.A;
        vif.B <= tr.B;
        vif.rst <= 0;
        repeat (2) @(posedge vif.clk);
    endtask
endclass

// Monitor class
class multiplier_monitor;
    virtual multiplier_if.TB vif;

    function new(virtual multiplier_if.TB vif);
        this.vif = vif;
    endfunction

    task capture(multiplier_transaction tr);
        @(posedge vif.clk);
        tr.P = vif.P;
    endtask
endclass

// Environment class
class multiplier_env;
    multiplier_generator gen;
    multiplier_driver drv;
    multiplier_monitor mon;

    function new(virtual multiplier_if.TB vif);
        gen = new();
        drv = new(vif);
        mon = new(vif);
    endfunction

    task run();
        multiplier_transaction tr;
        repeat (10) begin
            tr = gen.generated();
            drv.apply(tr);
            mon.capture(tr);
            tr.display("ENV");
        end
    endtask
endclass

// Top-level testbench
module tb_top;
    logic clk;
    multiplier_if mif(clk);

    // DUT connection
    multiplier64x64 dut(
        .clk(clk),
        .rst(mif.rst),
        .A(mif.A),
        .B(mif.B),
        .P(mif.P)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Simulation logic
    initial begin
        multiplier_env env;

        // Reset phase
        mif.rst = 1;
        mif.A = 0;
        mif.B = 0;
        repeat (2) @(posedge clk);
        mif.rst = 0;

        env = new(mif);
        env.run();

        $finish;
    end
endmodule
