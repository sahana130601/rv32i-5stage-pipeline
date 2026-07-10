module hazard_detection_unit(
    // Source registers of instruction currently in ID stage
    input  wire [4:0] id_rs1,
    input  wire [4:0] id_rs2,

    // Destination register of instruction currently in EX stage
    input  wire [4:0] ex_rd,

    // EX-stage instruction is load?
    input  wire       ex_MemRead,

    // Control outputs
    output reg        stall,
    output reg        id_ex_flush
);

always @(*) begin
    // Default: no hazard
    stall       = 1'b0;
    id_ex_flush = 1'b0;

    // Load-use hazard detection
    if (ex_MemRead && (ex_rd != 5'd0) &&
        ((ex_rd == id_rs1) || (ex_rd == id_rs2))) begin

        stall       = 1'b1;   // stop PC and IF/ID register
        id_ex_flush = 1'b1;   // insert NOP into EX stage
    end
end

endmodule
