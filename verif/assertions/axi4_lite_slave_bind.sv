// axi4_lite_slave_bind.sv
// Binds the SVA checker onto every instance of axi4_lite_slave_core.
//
// The port expressions on the right hand side resolve inside the slave's
// scope, so the checker sees the slave's own signals and the slave itself is
// not modified. Parameters resolve there too.
//
// Connections are written out instead of using .* on purpose. With .* a
// renamed signal silently goes unconnected; written out, it fails to compile.

bind axi4_lite_slave_core axi4_lite_slave_assertions #(
    .DATA_WIDTH (DATA_WIDTH),
    .ADDR_WIDTH (ADDR_WIDTH)
) u_slave_sva (
    .clk          (clk),
    .arstn        (arstn),

    // write address
    .a4l_AWVALID  (a4l_AWVALID),
    .a4l_AWADDR   (a4l_AWADDR),
    .a4l_AWPROT   (a4l_AWPROT),
    .a4l_AWREADY  (a4l_AWREADY),

    // write data
    .a4l_WVALID   (a4l_WVALID),
    .a4l_WDATA    (a4l_WDATA),
    .a4l_WSTRB    (a4l_WSTRB),
    .a4l_WREADY   (a4l_WREADY),

    // read address
    .a4l_ARVALID  (a4l_ARVALID),
    .a4l_ARADDR   (a4l_ARADDR),
    .a4l_ARPROT   (a4l_ARPROT),
    .a4l_ARREADY  (a4l_ARREADY),

    // read data
    .a4l_RREADY   (a4l_RREADY),
    .a4l_RDATA    (a4l_RDATA),
    .a4l_RVALID   (a4l_RVALID),
    .a4l_RRESP    (a4l_RRESP),

    // write response
    .a4l_BREADY   (a4l_BREADY),
    .a4l_BVALID   (a4l_BVALID),
    .a4l_BRESP    (a4l_BRESP)
);
