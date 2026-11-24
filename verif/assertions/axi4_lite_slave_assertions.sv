// SVA assertions for axi4 lite slave 
// Date created: 11/20/2026
`default_nettype none

module axi4_lite_slave_assertions #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 32
)
(
//add I/Os
    
input wire clk,
input wire arstn,

// Address write
input wire  a4l_AWVALID,
input wire [ADDR_WIDTH-1:0] a4l_AWADDR,
input wire [2:0] a4l_AWPROT,
input wire a4l_AWREADY,

//Write Data Channels

  // Write Data Channels

input wire a4l_WVALID,
input wire [DATA_WIDTH-1:0] a4l_WDATA,
input wire [DATA_WIDTH/8-1:0] a4l_WSTRB,
input wire a4l_WREADY,

// Read Address Channels

input wire a4l_ARVALID,
input wire [ADDR_WIDTH-1:0] a4l_ARADDR,
input wire [2:0] a4l_ARPROT,
input wire a4l_ARREADY,

// Read Data channels

input wire a4l_RREADY,
input wire [DATA_WIDTH-1:0] a4l_RDATA,
input wire a4l_RVALID,
input wire [1:0] a4l_RRESP,



// Write Response Channels

input wire a4l_BREADY,
input wire a4l_BVALID,
input wire [1:0] a4l_BRESP

);



default clocking xd @(posedge clk); endclocking
default disable iff (!arstn);




endmodule
`default_nettype wire

