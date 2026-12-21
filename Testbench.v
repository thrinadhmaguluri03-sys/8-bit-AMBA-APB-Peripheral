`timescale 1ns / 1ps
module apb_peripheral_tb;
reg PCLK;
reg PRESETn;
reg PSEL;
reg PENABLE;
reg PWRITE;
reg [3:0] PADDR;
reg [7:0] PWDATA;
wire [7:0] PRDATA;
wire PREADY;
wire PSLVERR;
integer errors;
integer wait_cycles;
// DUT
apb_peripheral uut (
    .PCLK(PCLK),
    .PRESETn(PRESETn),
    .PSEL(PSEL),
    .PENABLE(PENABLE),
    .PWRITE(PWRITE),
    .PADDR(PADDR),
    .PWDATA(PWDATA),
    .PRDATA(PRDATA),
    .PREADY(PREADY),
    .PSLVERR(PSLVERR)
);
// Clock generation
always #5 PCLK = ~PCLK;
// APB transaction task
task apb_transfer;
    input write_op;
    input [3:0] addr;
    input [7:0] write_value;
    input [7:0] expected_read;
    input expected_error;
    begin
        // SETUP phase
        @(negedge PCLK);
        PSEL    = 1;
        PENABLE = 0;
        PWRITE  = write_op;
        PADDR   = addr;
        PWDATA  = write_value;
        // ACCESS phase
        @(negedge PCLK);
        PENABLE = 1;
        wait_cycles = 0;
        // Wait for transfer completion
        @(posedge PCLK);
        while (PREADY !== 1'b1 &&
               wait_cycles < 10) begin
            wait_cycles = wait_cycles + 1;
            @(posedge PCLK);
        end
        if (PREADY !== 1'b1) begin
            $display("ERROR: APB TIMEOUT");
            errors = errors + 1;
        end
        else begin
            // Check one expected wait state
            if (wait_cycles != 1) begin
                $display("ERROR: WAIT STATE COUNT");
                errors = errors + 1;
            end
            // Check error response
            if (PSLVERR !== expected_error) begin
                $display("ERROR: PSLVERR mismatch");
                errors = errors + 1;
            end
            // Verify read data
            if (!write_op && !expected_error) begin
                if (PRDATA !== expected_read) begin
                    $display(
                        "ERROR: ADDR=%h EXPECTED=%d GOT=%d",
                        addr, expected_read, PRDATA
                    );
                    errors = errors + 1;
                end
                else begin
                    $display(
                        "READ PASS: ADDR=%h DATA=%d",
                        addr, PRDATA
                    );
                end
            end
            if (write_op && !expected_error) begin

                $display(
                    "WRITE COMPLETE: ADDR=%h DATA=%d",
                    addr, write_value
                );
            end
            if (expected_error &&
                PSLVERR === 1'b1) begin
                $display(
                    "INVALID ADDRESS DETECTED: %h",
                    addr
                );
            end
        end
        // Return to IDLE
        @(negedge PCLK);
        PSEL    = 0;
        PENABLE = 0;
        PWRITE  = 0;
        PADDR   = 0;
        PWDATA  = 0;
    end
endtask
initial begin
    PCLK = 0;
    PRESETn = 0;
    PSEL = 0;
    PENABLE = 0;
    PWRITE = 0;
    PADDR = 0;
    PWDATA = 0;
    errors = 0;
    // Reset
    #12;
    PRESETn = 1;
    // Write operations
    $display("TEST 1: WRITE OPERATIONS");
    apb_transfer(1, 4'h0, 8'd25, 0, 0);
    apb_transfer(1, 4'h4, 8'd50, 0, 0);
    apb_transfer(1, 4'h8, 8'd75, 0, 0);
    apb_transfer(1, 4'hC, 8'd100, 0, 0);
    // Read operations
    $display("TEST 2: READ OPERATIONS");
    apb_transfer(0, 4'h0, 0, 8'd25, 0);
    apb_transfer(0, 4'h4, 0, 8'd50, 0);
    apb_transfer(0, 4'h8, 0, 8'd75, 0);
    apb_transfer(0, 4'hC, 0, 8'd100, 0);
    // Invalid address
    $display("TEST 3: INVALID ADDRESS");
    apb_transfer(0, 4'h3, 0, 0, 1);
    // Check reset clears registers
    $display("TEST 4: RESET");
    @(negedge PCLK);
    PRESETn = 0;
    @(negedge PCLK);
    PRESETn = 1;
    apb_transfer(0, 4'h0, 0, 8'd0, 0);
    apb_transfer(0, 4'h4, 0, 8'd0, 0);
    // Final result
    if (errors == 0)
        $display("ALL APB TESTS PASSED");
    else
        $display(
            "APB TEST FAILED: %0d ERRORS",
            errors
        );
    #20;
    $finish;
end
endmodule
