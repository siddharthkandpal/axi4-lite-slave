`timescale 1ns/1ps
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

logic a4l_WVALID;
logic [DATA_WIDTH-1:0] a4l_WDATA;
logic [DATA_WIDTH/8-1:0] a4l_WSTRB;
logic a4l_WREADY;

// Read Address Channels

logic a4l_ARVALID;
logic [ADDR_WIDTH-1:0] a4l_ARADDR;
logic [2:0] a4l_ARPROT;
logic a4l_ARREADY;

// Read Data channels

logic a4l_RREADY;
logic [DATA_WIDTH-1:0] a4l_RDATA;
logic a4l_RVALID;
logic [1:0] a4l_RRESP;



// Write Response Channels

logic a4l_BREADY;
logic a4l_BVALID;
logic [1:0] a4l_BRESP;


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

reg [DATA_WIDTH-1:0] tx_data_buf [0:15];
reg [DATA_WIDTH-1:0] rx_data_buf [0:15];
reg [DATA_WIDTH-1:0] expected_data_buf [0:15];

reg [DATA_WIDTH-1:0] test_bytes_address;
integer i;
reg [4:0] pass_count, fail_count;


initial
begin
  $dumpfile("TB_axi4_lite_slave.vcd");
  $dumpvars(0, TB_axi4_lite_slave);
  #1000000;
  $fatal(1, " Sim timeout - elapsed time %0t", $time);
end

task axi_read( input [ADDR_WIDTH-1:0] read_addr, output [DATA_WIDTH-1:0] read_data);
begin
// check if awready is high, send valid and awaddress, next check if wready is high, send the data, then send the ready resposne.
  @(posedge clk);
  #1;
  a4l_ARVALID = 1'b1;
  a4l_ARADDR = read_addr;

  while (!a4l_ARREADY) @(posedge clk);

  @(posedge clk);
  #1;
  a4l_ARVALID = 1'b0;
  a4l_RREADY = 1'b1;
  while (!a4l_RVALID) @(posedge clk);
  @(negedge clk);
  read_data = a4l_RDATA;

  @(posedge clk);
  #1;
  a4l_RREADY = 1'b0;



end
endtask

task data_compare (input [DATA_WIDTH-1:0] data_1, input [DATA_WIDTH-1:0] data_2);
begin
  if (data_1 == data_2) begin
    $display("[%0t] Axi_4_lite loop successful, data match. Expected = %h, Actual = %h ", $time, data_1, data_2);
    pass_count  += 'd1;
  end else begin
    $display("[%0t] Axi_4_lite loop unsuccessful, data mismatch. Expected = %h, Actual = %h ", $time, data_1, data_2);
    fail_count += 'd1;
  end
end
endtask
    

task axi_read_write_simulataneous (input [ADDR_WIDTH - 1 : 0] write_addr, input [DATA_WIDTH -1 : 0] write_data, input [DATA_WIDTH/8 - 1 : 0] write_strb, input [ADDR_WIDTH-1:0] read_addr, output [DATA_WIDTH-1:0] read_data);
reg wready_seen;
begin


@(posedge clk);
#1;
  a4l_AWVALID = 1'b1;
  a4l_ARVALID = 1'b1;
  a4l_AWADDR = write_addr;
  a4l_ARADDR = read_addr;


  while (!(a4l_AWREADY && a4l_ARREADY)) @(posedge clk); // all of them are ready

  if (!(a4l_AWVALID && a4l_AWREADY && a4l_ARVALID && a4l_ARREADY)) begin
    $display("[%0t] FAIL: not a simultaneous handshake, test premise not met", $time);
    fail_count += 'd1;
  end

  @(posedge clk); //handshake comoplete
  #1;

//Write
  a4l_AWVALID = 1'b0;
  a4l_AWADDR = 'd0;
  a4l_WDATA = write_data;
  a4l_WSTRB = write_strb;
  a4l_WVALID = 1'b1;

//Read and also waiting for master to be ready to take in write
  a4l_ARVALID = 1'b0;
  a4l_RREADY = 1'b1;
  while (!a4l_RVALID) @(posedge clk);
  @(negedge clk);
  read_data = a4l_RDATA;

  @(posedge clk);
  #1;
  a4l_RREADY = 1'b0;

  wready_seen = 1'b0;
  repeat (20) begin
    @(posedge clk);
    if (a4l_WREADY) wready_seen = 1'b1;
  end

  if (!wready_seen) begin
    $display("[%0t] FAIL: AW accepted but WREADY never came in 20 cycles", $time);
    fail_count += 'd1;
  end
  else begin

 //Continue write 
    a4l_WDATA = 'd0;
    a4l_WVALID = 1'b0;
    a4l_WSTRB = 'd0;
    a4l_BREADY = 1'b1;

    while(!a4l_BVALID) @(posedge clk);

    @(negedge clk);

    if (a4l_BRESP === 2'd0) begin
      $display("[%0t] Write successful, addr = %h, data = %h ", $time, write_addr, write_data);
      pass_count  += 'd1;
    end else begin
      $display("[%0t] Write unsuccessful, addr = %h, data = %h ", $time, write_addr, write_data);
      fail_count += 'd1;
    end

    @(posedge clk);

    #1;
    a4l_BREADY = 1'b0;
  end



end 
endtask

task axi_write (input [ADDR_WIDTH - 1 : 0] write_addr, input [DATA_WIDTH -1 : 0] write_data, input [DATA_WIDTH/8 - 1 : 0] write_strb);
begin
  // check if awready is high, send valid and awaddress, next check if wready is high, send the data, then send the ready resposne.
  @(posedge clk);
  #1;
  a4l_AWVALID = 1'b1;
  a4l_AWADDR = write_addr;

  while (!a4l_AWREADY) @(posedge clk);
  @(posedge clk);

  #1;
  a4l_AWVALID = 1'b0;
  a4l_AWADDR = 'd0;
  a4l_WDATA = write_data;
  a4l_WSTRB = write_strb;
  a4l_WVALID = 1'b1;

  while (!a4l_WREADY) @(posedge clk);
  @(posedge clk);

  #1;
  a4l_WDATA = 'd0;
  a4l_WVALID = 1'b0;
  a4l_WSTRB = 'd0;
  a4l_BREADY = 1'b1;

  while(!a4l_BVALID) @(posedge clk);

  @(negedge clk);
  
  if (a4l_BRESP === 2'd0) begin
    $display("[%0t] Write successful, addr = %h, data = %h ", $time, write_addr, write_data);
    pass_count  += 'd1;
  end else begin
    $display("[%0t] Write unsuccessful, addr = %h, data = %h ", $time, write_addr, write_data);
    fail_count += 'd1;
  end


  @(posedge clk);

  #1;
  a4l_BREADY = 1'b0;


end
endtask



initial
begin
  clk  = 'd0;
  arstn = 'd0;
  a4l_AWVALID  = 'd0;
  a4l_AWADDR = 'd0;
  a4l_AWPROT = 'd0;
  a4l_WVALID = 'd0;
  a4l_WDATA = 'd0;
  a4l_WSTRB = 'd0;
  a4l_ARVALID = 'd0;
  a4l_ARADDR = 'd0;
  a4l_ARPROT = 'd0;
  a4l_RREADY = 'd0;
  a4l_BREADY = 'd0;
  pass_count = 'd0;
  fail_count = 'd0;
  test_bytes_address = 32'd0;

  for (i = 0; i < 16; i = i + 1) begin
    rx_data_buf[i] = 0;
    tx_data_buf[i] = 0;
    expected_data_buf[i] = 0;
  end

  // assign the input data.

  tx_data_buf[0] = 32'h01234567;
  tx_data_buf[1] = 32'h89ABCDEF;
  tx_data_buf[2] = 32'hDEADBEEF;
  tx_data_buf[3] = 32'hFEEDDEAD;
  tx_data_buf[4] = 32'hDEAFBEEF;
  tx_data_buf[5] = 32'h00AA00BB;

  #20 arstn = 1'b1;

    for (i = 0; i < 6; i = i + 1) 
  begin
    axi_write(test_bytes_address, tx_data_buf[i], 4'b1111);
    expected_data_buf[i] = tx_data_buf[i];
    test_bytes_address +=  + 'd4;
  end

  #20;
  test_bytes_address = 32'd0;



  for (i = 0; i < 6; i = i + 1) 
  begin
    axi_read(test_bytes_address, rx_data_buf[i]);
    test_bytes_address +=  + 'd4;
    data_compare(rx_data_buf[i], expected_data_buf[i]);
  end


#1000
  #20;
  $display("--- simultaneous AR + AW ---");
  axi_read_write_simulataneous(32'd4, 32'hCAFEBABE, 4'b1111, 32'd0, rx_data_buf[6]);

  $display("End of simulation");
  $finish;  


end


endmodule