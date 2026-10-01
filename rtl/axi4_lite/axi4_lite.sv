`default_nettype none

//Axi 4 lite Slave for a cache coherent integration module later on.


module axi4_lite_slave #(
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
    output wire a4l_AWREADY,

    // Write Data Channels

    input wire a4l_WVALID,
    input wire [DATA_WIDTH-1:0] a4l_WDATA,
    input wire [STRB_WIDTH-1:0] a4l_WSTRB,
    output wire a4l_WREADY,

    // Read Address Channels

    input wire a4l_ARVALID,
    input wire [ADDR_WIDTH-1:0] a4l_ARADDR,
    input wire [2:0] a4l_ARPROT,
    output wire a4l_ARREADY,

    // Read Data channels

    input wire a4l_RREADY,
    output wire [DATA_WIDTH-1:0] a4l_RDATA,
    output wire a4l_RVALID,
    output wire [1:0] a4l_RRESP,



    // Write Response Channels

    input wire a4l_BREADY,
    output wire a4l_BVALID,
    output wire [1:0] a4l_BRESP


    // 
);

localparam STRB_WIDTH = 4;
localparam IDLE = 3'd0;
localparam ADDRESS_RW = 3'd1;
localparam READ = 3'd2;
localparam WRITE = 3'd3;
localparam DONE = 3'd4;

// Since theres no BURST, there is no problem for imcoming data after a set of transaction and IDLE can be skipped


// STATE : IDLE- SEE R/W - iNTERMEDIARY - SEE READ(READ) - SEE(WRITE) - DONE(DONE)
//change: IDLE will have to wait for RW/ for write, take the address, then once you bave it, we will send the READY after. so that might need a state.

//IDLE - conditions meet: take in read or write address:
// next, take in that read/write address and
reg [2:0] state, nstate;
wire latch_read_address, latch_write_address;

always@(posedge clk or negedge arstn) begin
    if (!arstn) begin
        a4l_BVALID <= 'd0;
        a4l_RVALID <= 'd0;
        state <= IDLE;
    end else begin
        state <= nstate;    
    end
end

assign latch_read_address = (a4l_ARVALID && a4l_ARREADY);
assign latch_write_address = (a4l_AWVALID && a4l_AWREADY);


assign 
// So valid is active high, and we have valids high when in IDLE?
always@(*) begin
    nstate = state;
        case(state)
            IDLE: begin
                if (a4l_ARVALID && a4l_ARREADY) begin
                    nstate = READ;
                end else if (a4l_AWVALID && a4l_AWREADY) begin
                    nstate = WRITE;
                end else nstate = IDLE;
            end

            READ: begin
                if (a4l_RVALID && a4l_RREADY)
                nstate = DONE;
                else nstate = READ;
            end

            WRITE: begin
                if (a4l_BVALID && a4l_BREADY) 
                nstate = DONE;
                else nstate = WRITE;
            end
            
            default: begin
                nstate = IDLE;
            end
end













endmodule

`default_nettype wire
