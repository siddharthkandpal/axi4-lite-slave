`timescale 1ns/1ps
`default_nettype none

//Axi 4 lite Slave for a cache coherent integration module later on.


module axi4_lite_slave_core #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
)
(
    input wire clk,
    input wire arstn,


    //Write Address Channels

    input wire  a4l_AWVALID,
    input wire  [ADDR_WIDTH-1:0] a4l_AWADDR,
    input wire  [2:0] a4l_AWPROT,
    output logic a4l_AWREADY,

    // Write Data Channels

    input wire a4l_WVALID,
    input wire [DATA_WIDTH-1:0] a4l_WDATA,
    input wire [DATA_WIDTH/8-1:0] a4l_WSTRB,
    output logic a4l_WREADY,

    // Read Address Channels

    input wire a4l_ARVALID,
    input wire [ADDR_WIDTH-1:0] a4l_ARADDR,
    input wire [2:0] a4l_ARPROT,
    output logic a4l_ARREADY,

    // Read Data channels

    input wire a4l_RREADY,
    output logic [DATA_WIDTH-1:0] a4l_RDATA,
    output logic a4l_RVALID,
    output logic [1:0] a4l_RRESP,



    // Write Response Channels

    input wire a4l_BREADY,
    output logic a4l_BVALID,
    output logic [1:0] a4l_BRESP


    // 
);

localparam IDLE = 2'd0;
localparam READ = 2'd1;
localparam WRITE = 2'd2;
localparam WRITE_RESP = 2'd3;
localparam DEPTH = 32;
localparam IDX_WIDTH = $clog2(DEPTH);

// Since theres no BURST, there is no problem for imcoming data after a set of transaction and IDLE can be skipped


// STATE : IDLE- SEE R/W - iNTERMEDIARY - SEE READ(READ) - SEE(WRITE) - DONE(DONE)
//change: IDLE will have to wait for RW/ for write, take the address, then once you bave it, we will send the READY after. so that might need a state.

//IDLE - conditions meet: take in read or write address:
// next, take in that read/write address and
reg [1:0] state, nstate;
wire latch_read_address, latch_write_address;
reg [IDX_WIDTH-1:0] r_addr_q, w_addr_q;
reg [DATA_WIDTH-1:0] axi4l_ram [0:DEPTH-1];

always@(posedge clk or negedge arstn) begin
    if (!arstn) begin
        state <= IDLE;
    end else begin
        state <= nstate;    
    end
end

assign latch_read_address = (a4l_ARVALID && a4l_ARREADY); // read latch goes low, address not subject to change once state changes
assign latch_write_address = (a4l_AWVALID && a4l_AWREADY);
assign a4l_RDATA = axi4l_ram[r_addr_q];
 
// So valid is active high, and we have valids high when in IDLE?
// TO DO: Separate cases for read after write, write after read and both coming in together.
always@(*) begin
    nstate = state;
    a4l_AWREADY = 1'b0;
    a4l_ARREADY = 1'b0; // change to combinatorial. the signals will take one extra clk propagation delay.            wready  = 1'b0;
    a4l_BVALID = 1'b0;
    a4l_WREADY = 1'b0;
    a4l_BRESP  = 2'd0;
    a4l_RRESP  = 2'd0;
    a4l_RVALID = 1'b0;


        case(state)
            IDLE: begin
                a4l_AWREADY = 1'b1;
                a4l_ARREADY = 1'b1; // change to combinatorial. the signals will take one extra clk propagation delay.
                a4l_WREADY  = 1'b0;
                a4l_BVALID = 1'b0; // axi spec demands these both be low when reset is low. asserted async, Valid sent on read with data
                a4l_RVALID = 1'b0; // axi spec demands these both be low when reset is low. asserted async, Valid sent on read with data
                if (a4l_ARVALID && a4l_ARREADY) begin
                    nstate = READ;
                end else if (a4l_AWVALID && a4l_AWREADY) begin
                    nstate = WRITE;
                end else nstate = IDLE;
            end

            READ: begin
                a4l_AWREADY = 1'b0;
                a4l_ARREADY = 1'b0;
                a4l_WREADY  = 1'b0; 
                a4l_BVALID = 1'b0;
                a4l_RVALID = 1'b1;
                if (a4l_RVALID && a4l_RREADY)
                nstate = IDLE;
                else nstate = READ;
            end

            WRITE: begin
                a4l_AWREADY  = 1'b0;
                a4l_ARREADY  = 1'b0; // change to combinatorial. the signals will take one extra clk propagation delay.
                a4l_WREADY   = 1'b1;
                a4l_BVALID = 1'b0;
                a4l_RVALID = 1'b0;
                if (a4l_WVALID && a4l_WREADY) 
                nstate = WRITE_RESP;
                else nstate = WRITE;
            end

            WRITE_RESP: begin
                a4l_AWREADY = 1'b0;
                a4l_ARREADY = 1'b0; // change to combinatorial. the signals will take one extra clk propagation delay.
                a4l_WREADY = 1'b0;
                a4l_BVALID = 1'b1;
                a4l_RVALID = 1'b0;
                if (a4l_BVALID && a4l_BREADY) 
                nstate = IDLE;
                else nstate = WRITE_RESP;
            end
            
            default: begin
                nstate = IDLE;
            end
        endcase
end


integer i;


always@(posedge clk or negedge arstn) begin
    if (!arstn) begin
        r_addr_q <= 'd0;
        w_addr_q <= 'd0;
        for (i = 0; i < DEPTH; i = i + 1)
            axi4l_ram[i] <=  {24'hF4F4F4 , i[7:0]}; //init ram.
    end
    else begin
            if (latch_read_address) 
                r_addr_q <= a4l_ARADDR[6:2];

            if (latch_write_address) 
                w_addr_q <= a4l_AWADDR[6:2];

            if (a4l_WVALID && a4l_WREADY) begin
                if (a4l_WSTRB[0])
                    axi4l_ram[w_addr_q][7:0] <= a4l_WDATA[7:0];
            
                if (a4l_WSTRB[1])
                    axi4l_ram[w_addr_q][15:8] <= a4l_WDATA[15:8];

                if (a4l_WSTRB[2])
                    axi4l_ram[w_addr_q][23:16] <= a4l_WDATA[23:16];

                if (a4l_WSTRB[3])
                    axi4l_ram[w_addr_q][31:24] <= a4l_WDATA[31:24];
            end

    end
end


endmodule

`default_nettype wire
