// ALU Module
module ALU (
    input [31:0] A,
    input [31:0] B,
    input [2:0] ALU_Sel,
    output reg [31:0] ALU_Out,
    output Zero
);
    always @(*) begin
        case(ALU_Sel)
            3'b000: ALU_Out = A + B;
            3'b001: ALU_Out = A - B;
            3'b010: ALU_Out = A & B;
            3'b011: ALU_Out = A | B;
            3'b100: ALU_Out = A ^ B;
            3'b101: ALU_Out = ~(A | B);
            3'b110: ALU_Out = A << B;
            3'b111: ALU_Out = A >> B;
            default: ALU_Out = 32'b0;
        endcase
    end
    assign Zero = (ALU_Out == 32'b0);
endmodule

// RAM Module
module RAM (
    input clk,
    input we,
    input [7:0] addr,
    input [31:0] din,
    output reg [31:0] dout
);
    reg [31:0] mem [0:255];

    always @(posedge clk) begin
        if (we)
            mem[addr] <= din;
        dout <= mem[addr];
    end
endmodule

// Top Module
module Top (
    input clk,
    input we, // write enable for RAM
    input [7:0] addr,
    input [31:0] data_in, // input to RAM
    input [2:0] alu_sel,
    output [31:0] alu_out,
    output [31:0] ram_out,
    output zero
);

    wire [31:0] ram_data;

    RAM ram_inst (
        .clk(clk),
        .we(we),
        .addr(addr),
        .din(data_in),
        .dout(ram_data)
    );

    ALU alu_inst (
        .A(data_in),
        .B(ram_data),
        .ALU_Sel(alu_sel),
        .ALU_Out(alu_out),
        .Zero(zero)
    );

    assign ram_out = ram_data;

endmodule


//testbench
// Code your testbench here
// or browse Examples
`timescale 1ns / 1ps

module tb_top;

    // Testbench signals
    reg clk;
    reg we;
    reg [7:0] addr;
    reg [31:0] data_in;
    reg [2:0] alu_sel;
    
    wire [31:0] alu_out;
    wire [31:0] ram_out;
    wire zero;

    // Instantiate the Top module
    Top uut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .data_in(data_in),
        .alu_sel(alu_sel),
        .alu_out(alu_out),
        .ram_out(ram_out),
        .zero(zero)
    );

    // Clock generation
    always #5 clk = ~clk; // 100MHz clock

    initial begin
        // Initialize signals
        clk = 0;
        we = 0;
        addr = 0;
        data_in = 0;
        alu_sel = 0;

        $display("Starting Simulation...");
        
        // Write 25 to RAM[0]
        @(posedge clk);
        addr = 8'd0;
        data_in = 32'd25;
        we = 1;

        @(posedge clk);
        we = 0;

        // ALU operation: ADD data_in (10) + RAM[0] (25)
        @(posedge clk);
        data_in = 32'd10;
        alu_sel = 3'b000; // ADD
        // RAM[0] will be fetched and used as B input

        @(posedge clk);
        $display("ADD Result: %d (10 + 25)", alu_out);

        // ALU operation: SUB data_in (10) - RAM[0] (25)
        @(posedge clk);
        alu_sel = 3'b001; // SUB

        @(posedge clk);
        $display("SUB Result: %d (10 - 25)", alu_out);

        // ALU operation: AND
        @(posedge clk);
        alu_sel = 3'b010;

        @(posedge clk);
        $display("AND Result: %d", alu_out);

        // ALU operation: OR
        @(posedge clk);
        alu_sel = 3'b011;

        @(posedge clk);
        $display("OR Result: %d", alu_out);

        // Check Zero flag
        @(posedge clk);
        if (zero)
            $display("ALU output is ZERO.");
        else
            $display("ALU output is NOT ZERO.");

        $display("Simulation Complete.");
        $stop;
    end
endmodule
