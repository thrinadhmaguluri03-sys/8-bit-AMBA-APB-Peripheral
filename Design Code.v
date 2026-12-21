module apb_peripheral(
    input PCLK,
    input PRESETn,
    input PSEL,
    input PENABLE,
    input PWRITE,
    input [3:0] PADDR,
    input [7:0] PWDATA,
    output reg [7:0] PRDATA,
    output PREADY,
    output PSLVERR
);
// Four 8-bit registers
reg [7:0] reg0;
reg [7:0] reg1;
reg [7:0] reg2;
reg [7:0] reg3;
// Wait-state control
reg access_seen;
// Valid address detection
wire valid_addr;
assign valid_addr =
    (PADDR == 4'h0) ||
    (PADDR == 4'h4) ||
    (PADDR == 4'h8) ||
    (PADDR == 4'hC);
// One wait state before completion
assign PREADY = PSEL && PENABLE && access_seen;
// Error only during completed access
assign PSLVERR = PREADY && !valid_addr;
// Wait-state controller
always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn)
        access_seen <= 1'b0;
    else if (!PSEL || !PENABLE)
        access_seen <= 1'b0;
    else if (PREADY)
        access_seen <= 1'b0;
    else
        access_seen <= 1'b1;
end
// Write operation
always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
        reg0 <= 8'd0;
        reg1 <= 8'd0;
        reg2 <= 8'd0;
        reg3 <= 8'd0;
    end
    else if (PSEL && PENABLE && PREADY && PWRITE) begin
        case (PADDR)
            4'h0: reg0 <= PWDATA;
            4'h4: reg1 <= PWDATA;
            4'h8: reg2 <= PWDATA;
            4'hC: reg3 <= PWDATA;
            default: ;
        endcase
    end
end
// Read operation
always @(*) begin
    PRDATA = 8'd0;
    if (PSEL && !PWRITE) begin
        case (PADDR)
            4'h0: PRDATA = reg0;
            4'h4: PRDATA = reg1;
            4'h8: PRDATA = reg2;
            4'hC: PRDATA = reg3;
            default: PRDATA = 8'd0;
        endcase
    end
end
endmodule

