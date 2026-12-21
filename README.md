## 8-bit-AMBA-APB-Peripheral

## Project Overview

This project focuses on designing an 8-bit AMBA Advanced Peripheral Bus (APB) interface using Verilog HDL. The main objective is to understand peripheral communication through register-based read and write transactions.

The design includes four 8-bit memory-mapped registers, address decoding, wait-state handling, and invalid-address error detection.

## Design Implementation

The APB peripheral uses a 4-bit address bus and an 8-bit data bus. Four registers are mapped to addresses 0x0, 0x4, 0x8, and 0xC.

The design supports three APB transaction phases: IDLE, SETUP, and ACCESS. Read and write operations are controlled using PSEL, PENABLE, PWRITE, and PREADY.

An internal wait-state controller delays transaction completion by one clock cycle. Invalid register addresses generate an error response through PSLVERR.

## Functional Verification

A Verilog testbench was developed to test register read/write operations, reset functionality, wait-state behavior, and invalid-address detection.

The testbench checks the expected data and error responses during APB transactions. Functional verification results can be examined using Vivado simulation waveforms.

## Synthesis and PPA Analysis

The design uses conditional register updates to avoid unnecessary switching activity and support power-efficient RTL implementation.

A 10 ns clock constraint (100 MHz) is used as the timing target.

AMD Vivado is used to evaluate hardware utilization, timing performance, and estimated power consumption.

The measured PPA results will be documented after synthesis and implementation.

## Tools Used
Verilog HDL
AMD Vivado 2026.1
GitHub

## Conclusion

This project provides practical experience in RTL design, AMBA APB communication, register-based data transfer, protocol verification, and FPGA synthesis.

It demonstrates the implementation of a peripheral interface with read/write control, wait-state generation, and error detection.