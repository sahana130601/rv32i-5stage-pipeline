module register_file(
    input  wire        clk,
    input  wire        reg_write,

    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    input  wire [4:0]  rd,

    input  wire [31:0] write_data,

    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

reg [31:0] regs [0:31];

// Read with same-cycle write bypass
assign read_data1 =
    (rs1 == 5'd0) ? 32'b0 :
    (reg_write && (rd != 5'd0) && (rd == rs1)) ? write_data :
    regs[rs1];

assign read_data2 =
    (rs2 == 5'd0) ? 32'b0 :
    (reg_write && (rd != 5'd0) && (rd == rs2)) ? write_data :
    regs[rs2];

// Write on positive clock edge
always @(posedge clk) begin
    if (reg_write && rd != 5'd0) begin
        regs[rd] <= write_data;
    end
end

endmodule