#!/bin/bash

echo "Compiling RISC-V 5-stage pipeline processor..."

iverilog -o sim \
src/pc.v \
src/instruction_memory.v \
src/fetch_unit.v \
src/if_id_reg.v \
src/instruction_decoder.v \
src/control_unit.v \
src/immediate_generator.v \
src/register_file.v \
src/id_ex_reg.v \
src/alu_control.v \
src/alu.v \
src/execute_stage.v \
src/forwarding_unit.v \
src/hazard_detection_unit.v \
src/ex_mem_reg.v \
src/data_memory.v \
src/mem_wb_reg.v \
src/writeback_mux.v \
src/riscv_pipeline.v \
tb/tb_riscv_pipeline.v

echo "Running simulation..."
vvp sim

echo "Simulation complete. Open waveform using:"
echo "gtkwave riscv_pipeline.vcd"