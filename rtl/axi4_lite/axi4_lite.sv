//Axi 4 lite master for a cache coherent integration module later on.


module axi4_lite_slave ()
(
    input clk,
    input rstn,


    //Write Address Channels

    input a4l_AWVALID,
    input a4l_AWADDR,
    input a4l_AWPROT,
    output a4l_AWREADY,

    // Write Data Channels

    input a4l_WVALID,
    input a4l_WDATA,
    input a4l_WSTRB,
    output a4l_WREADY,

    // Read Address Channels

    input a4l_ARVALID,
    input a4l_ARADDR,
    input a4l_ARPROT,
    output a4l_ARREADY,

    // Read Data channels

    input a4l_RREADY,
    output a4l_RDATA,
    output a4l_RVALID,
    output a4l_RRESP,



    // Write Response Channels

    input a4l_BREADY,
    output a4l_BVALID,
    output a4l_BRESP


    // 
);

//To be completed
// Code signals here, read the ARM specification from 2010 and code a controller & Master here. 

