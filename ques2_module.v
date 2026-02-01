`timescale 1ns / 1ps

module ques2_module (
    output [14:0] ARADDR,
    output [2:0] ARPROT,
    input ARREADY,
    output ARVALID,
    input [31:0] RDATA,
    output RREADY,
    input [1:0] RRESP,
    input RVALID,
    input clk,
    input Rst_n
);

    reg [3:0] counter;
    parameter address_send = 2'b00, data_receive = 2'b01, wait_state = 2'b10, done_state = 2'b11;
    reg state, next_state;

    always@(*) begin
        case(state)
            address_send: next_state = data_receive;
            data_receive: next_state = ARREADY ? wait_state : data_receive;
            wait_state: next_state = RVALID ? done_state : wait_state;
            done_state: next_state = address_send;
        endcase
    end
    
    always@(posedge clk) begin
        if(!Rst_n) begin
            RREADY <= 0;
            ARPROT <= 3'd0;
            ARVALID <= 0;
            ARADDR <= 15'd0;
        end
        else begin
            state <= next_state;
            case(state)
                address_send: begin
                    ARADDR <= ARADDR + 15'd4; // Increment address by 4 for next read
                    ARVALID <= 1;
                end
                data_receive: begin
                    ARVALID <= 0;
                end
                wait_state: begin
                    RREADY <= 1;
                end
                done_state: begin
                    RREADY <= 0;
                end
            endcase
        end
    end

endmodule