module fetch_unit(
    input  wire        clk,
    input  wire        reset,
    input  wire        stall,

    input  wire        branch_taken,
    input  wire [31:0] branch_target,

    output wire [31:0] pc_current,
    output wire [31:0] pc_plus_4,
    output wire [31:0] instruction
);

wire [31:0] pc_next;

pc pc_inst(
    .clk(clk),
    .reset(reset),
    .stall(stall),
    .pc_next(pc_next),
    .pc_current(pc_current)
);

assign pc_plus_4 = pc_current + 32'd4;

assign pc_next = (branch_taken) ? branch_target : pc_plus_4;

instruction_memory imem_inst(
    .address(pc_current),
    .instruction(instruction)
);

endmodule