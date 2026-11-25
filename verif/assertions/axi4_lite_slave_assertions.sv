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


// property to not lose out on data since we cant have valid drop when asseted if not a handshake (1 and 0)
property valid_held(valid, ready);
  valid && !ready |=> valid;
endproperty

//slave side, asserting what slave drives
bvalid_held: assert property (valid_held(a4l_BVALID, a4l_BREADY));
rvalid_held: assert property (valid_held(a4l_RVALID, a4l_RREADY));

//master side, assuming what master drives
awvalid_held: assume property (valid_held(a4l_AWVALID, a4l_AWREADY));
arvalid_held: assume property (valid_held(a4l_ARVALID, a4l_ARREADY));
wvalid_held:  assume property (valid_held(a4l_WVALID, a4l_WREADY));

// property to check payload stability when valid -> 1 & ready is 0.
property payload_stable(valid, ready, payload);
  valid && !ready |=> $stable(payload);
endproperty

//slave side, asserting what slave drives
payload_rdata: assert property (payload_stable(a4l_RVALID, a4l_RREADY, a4l_RDATA));
payload_rresp: assert property (payload_stable(a4l_RVALID, a4l_RREADY, a4l_RRESP));
payload_bresp: assert property (payload_stable(a4l_BVALID, a4l_BREADY, a4l_BRESP));

// master side, assuming master driving safely

payload_awdata: assume property (payload_stable(a4l_AWVALID, a4l_AWREADY, a4l_AWADDR));
payload_wdata: assume property (payload_stable(a4l_WVALID, a4l_WREADY, a4l_WDATA));
payload_ardata: assume property (payload_stable(a4l_ARVALID, a4l_ARREADY, a4l_ARDATA));
payload_awprot: assume property (payload_stable(a4l_AWVALID, a4l_AWREADY, a4l_AWPROT));
payload_wprot: assume property (payload_stable(a4l_WVALID, a4l_WREADY, a4l_WSTRB));
payload_arprot: assume property (payload_stable(a4l_ARVALID, a4l_ARREADY, a4l_ARPROT));





endmodule
`default_nettype wire

