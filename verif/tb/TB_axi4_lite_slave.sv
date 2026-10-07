module TB_axi4_lite_slave;
localparam DATA_WIDTH = 32;
localparam ADDR_WIDTH = 32;



reg clk;
reg arstn;

// Address write
logic a4l_AWVALID;
logic [ADDR_WIDTH-1:0] a4l_AWADDR;
logic [2:0] a4l_AWPROT;
logic a4l_AWREADY;

//Write Data Channels

  // Write Data Channels

logic a4l_WVALID,
logic [DATA_WIDTH-1:0] a4l_WDATA,
logic [DATA_WIDTH/8:0] a4l_WSTRB,
logic a4l_WREADY,

// Read Address Channels

logic a4l_ARVALID,
logic [ADDR_WIDTH-1:0] a4l_ARADDR,
logic [2:0] a4l_ARPROT,
logic a4l_ARREADY,

// Read Data channels

logic a4l_RREADY,
logic [DATA_WIDTH-1:0] a4l_RDATA,
logic a4l_RVALID,
logic [1:0] a4l_RRESP,



// Write Response Channels

logic a4l_BREADY,
logic a4l_BVALID,
logic [1:0] a4l_BRESP


axi4_lite_slave_core #(.DATA_WIDTH(DATA_WIDTH), 
                    .ADDR_WIDTH(ADDR_WIDTH))
                    uut_0 (
                        .clk(clk),
                        .arstn(arstn),

                        .a4l_AWVALID(a4l_AWVALID),
                        .a4l_AWADDR(a4l_AWADDR),
                        .a4l_AWPROT(a4l_AWPROT),
                        .a4l_AWREADY(a4l_AWREADY),

                        .a4l_WVALID(a4l_WVALID),
                        .a4l_WDATA(a4l_WDATA),
                        .a4l_WSTRB(a4l_WSTRB),
                        .a4l_WREADY(a4l_WREADY),

                        .a4l_ARVALID(a4l_ARVALID),
                        .a4l_ARADDR(a4l_ARADDR),
                        .a4l_ARPROT(a4l_ARPROT),
                        .a4l_ARREADY(a4l_ARREADY),

                        .a4l_RREADY(a4l_RREADY),
                        .a4l_RDATA(a4l_RDATA),
                        .a4l_RVALID(a4l_RVALID),
                        .a4l_RRESP(a4l_RRESP),


                        .a4l_BREADY(a4l_BREADY),
                        .a4l_BVALID(a4l_BVALID),
                        .a4l_BRESP(a4l_BRESP)
                    );
            



always #5 clk = ~clk; //100 Mhz clk




endmodule