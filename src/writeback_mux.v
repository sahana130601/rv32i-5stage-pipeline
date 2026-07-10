module writeback_mux(
    input  wire [31:0] wb_read_data,
    input  wire [31:0] wb_alu_result,
    input  wire [31:0] wb_pc_plus_4,

    input  wire        wb_MemToReg,
    input  wire        wb_Jump,

    output wire [31:0] write_data
);

assign write_data = (wb_Jump)     ? wb_pc_plus_4  :
                    (wb_MemToReg) ? wb_read_data  :
                                     wb_alu_result;

endmodule