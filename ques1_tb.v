`timescale 1ns / 1ps

module ques1_tb;

    // ========================
    // 1. Signal Declarations
    // ========================
    reg sys_clock;
    reg reset_rtl;
//    reg aw_done;
//    reg w_done; 
    // read addres signal
    reg [14:0]ARADDR;
    reg [2:0]ARPROT;
    reg ARVALID;
    wire ARREADY;

    // read data signal
    wire [31:0]RDATA;
    wire RVALID;
    wire [1:0]RRESP;
    reg RREADY;

    // Write address signal
    reg [14:0]AWADDR;
    reg AWVALID;
    reg [2:0]AWPROT;
    wire AWREADY;

    // Write data signal
    reg [31:0]WDATA;
    reg WVALID;
    reg [3:0]WSTRB;
    wire WREADY;

    // Write response signal
    wire BRESP; 
    wire BVALID;
    reg BREADY;
    

    // ========================
    // 2. Instantiate the Wrapper
    // ========================
    
    AXI_slave_wrapper uut (
    .ARADDR(ARADDR),
    .ARPROT(ARPROT),
    .ARREADY(ARREADY),
    .ARVALID(ARVALID),
    .AWADDR(AWADDR),
    .AWPROT(AWPROT),
    .AWREADY(AWREADY),
    .AWVALID(AWVALID),
    .BREADY(BREADY),
    .BRESP(BRESP),
    .BVALID(BVALID),
    .RDATA(RDATA),
    .RREADY(RREADY),
    .RRESP(RRESP),
    .RVALID(RVALID),
    .WDATA(WDATA),
    .WREADY(WREADY),
    .WSTRB(WSTRB),
    .WVALID(WVALID),
    .clk(sys_clock),
    .rst(reset_rtl));
    // ========================
    // 3. Clock Generation
    // ========================
    initial begin
        sys_clock = 0;
        ARADDR = 0;
        ARVALID = 0;
        RREADY = 0;
        AWADDR = 0;
        AWVALID = 0;
        WDATA = 0;
        WVALID = 0;
        BREADY = 0;
        AWPROT = 3'b000;
        ARPROT = 3'b000;
        WSTRB = 4'b1111;
        // 100 MHz clock (10ns period)
        forever #5 sys_clock = ~sys_clock; 
    end
    // ========================
    // 4. Stimulus & Forcing Signals
    // ========================
    initial begin
        reset_rtl = 0;      // Force Reset HIGH (Active)
        #200;               // Wait 200ns for Clock Wizard to lock
        
        reset_rtl = 1;      // Release Reset (LOW)
        $display("Time %0t: Reset Released.", $time);
        #50;

        // Address phase
        @(posedge sys_clock);
        AWADDR  <= 15'd1;
        AWVALID <= 1;

        // Data phase
        WDATA  <= 32'h0F0F0F0F;
        WVALID <= 1;
        
        BREADY <= 1;

        // Wait for handshakes
        @(posedge sys_clock);
        while (!WREADY) @(posedge sys_clock);
        WVALID <= 0;
        while (!AWREADY)  @(posedge sys_clock);
        AWVALID  <= 0;
        WDATA  <= 32'd0;
        AWADDR  <= 15'd0;
        

        //@(posedge sys_clock);
        
        @(posedge sys_clock);
        while (!BVALID) @(posedge sys_clock);
        //@(posedge sys_clock);
        BREADY <= 0;

        // Read transaction

        @(posedge sys_clock);
        ARADDR  <= 15'd1;
        ARVALID <= 1;
        RREADY  <= 1;
        
        @(posedge sys_clock);
        while (!ARREADY) @(posedge sys_clock);
        ARVALID <= 0;
        ARADDR  <= 0;

        while (!RVALID) @(posedge sys_clock);
        //@(posedge sys_clock);
        RREADY <= 0;

        #50;
        $display("Time %0t: Simulation Complete.", $time);
        $finish;
    end

endmodule