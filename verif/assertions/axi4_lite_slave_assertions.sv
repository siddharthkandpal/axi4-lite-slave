// SVA assertions for axi4 lite slave 
// Date created: 11/20/2026
`timescale 1ns/1ps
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
property valid_held(logic valid, logic ready);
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
// formals are typed because verilator wont take $stable on an untyped arg
property payload_stable(logic valid, logic ready, logic [DATA_WIDTH-1:0] payload);
  valid && !ready |=> $stable(payload);
endproperty

//slave side, asserting what slave drives
payload_rdata: assert property (payload_stable(a4l_RVALID, a4l_RREADY, a4l_RDATA));
payload_rresp: assert property (payload_stable(a4l_RVALID, a4l_RREADY, a4l_RRESP));
payload_bresp: assert property (payload_stable(a4l_BVALID, a4l_BREADY, a4l_BRESP));

// master side, assuming master driving safely

payload_awaddr: assume property (payload_stable(a4l_AWVALID, a4l_AWREADY, a4l_AWADDR));
payload_wdata: assume property (payload_stable(a4l_WVALID, a4l_WREADY, a4l_WDATA));
payload_araddr: assume property (payload_stable(a4l_ARVALID, a4l_ARREADY, a4l_ARADDR));
payload_awprot: assume property (payload_stable(a4l_AWVALID, a4l_AWREADY, a4l_AWPROT));
payload_wstrb: assume property (payload_stable(a4l_WVALID, a4l_WREADY, a4l_WSTRB));
payload_arprot: assume property (payload_stable(a4l_ARVALID, a4l_ARREADY, a4l_ARPROT));

// Checking valids while arstn is low
arstn_valid_low: assert property(disable iff (0) !arstn |-> !a4l_RVALID && !a4l_BVALID);


// Channel dependency rules, IHI0022H A3.3.1
// the ones above each check a single channel. these check the order between
// channels. a slave that just asserts BVALID at power up passes everything
// above and fails these.
// one outstanding transaction at a time so a flag per channel is enough.

logic aw_done, w_done, ar_done;

always_ff @(posedge clk or negedge arstn) begin
    if (!arstn) begin
        aw_done <= 1'b0;
        w_done  <= 1'b0;
        ar_done <= 1'b0;
    end else begin
        if (a4l_AWVALID && a4l_AWREADY) aw_done <= 1'b1;
        if (a4l_WVALID && a4l_WREADY)   w_done  <= 1'b1;

        // clear last so it wins if a handshake lands on the same edge
        if (a4l_BVALID && a4l_BREADY) begin
            aw_done <= 1'b0;
            w_done  <= 1'b0;
        end

        if (a4l_ARVALID && a4l_ARREADY) ar_done <= 1'b1;
        if (a4l_RVALID && a4l_RREADY)   ar_done <= 1'b0;
    end
end

// BVALID only legal once AW and W have both been accepted. Fig A3-7
bvalid_after_aw_w: assert property (a4l_BVALID |-> (aw_done && w_done));

// RVALID only legal once AR has been accepted. Fig A3-5
rvalid_after_ar:   assert property (a4l_RVALID |-> ar_done);

// flags clear on the response handshake, so a duplicate BVALID with no new
// address+data fails this too. same for RVALID. covers double responses.

// not checked: the deadlock rule, master cant wait for READY before driving
// VALID. thats causality inside the master, not a relation between signals.


endmodule
`default_nettype wire

