`timescale 1ns/1ns

module testbench;

logic clk;
logic rst_n;

logic valid;
logic rd_wr; // 0-write, 1-read
logic [1:0] addr; // 0-ctl, 1-counter_value, 2-limit, 3-data_in
logic [7:0] d_in;  
logic [7:0] d_out; 
logic [7:0] counter_value;
logic overflow_o;

// Generator Clock
initial begin
    clk = 1'b1;
    forever #5 clk = ~clk; 
end

// Generator Reset
initial begin
    rst_n = 0'b0;
    #15 rst_n = 1'b1;
end

// Instantiere DUT
programable_counter dut (
    .clk_i(clk),
    .rst_ni(rst_n),
    .valid_i(valid),
    .rd_wr_i(rd_wr),
    .addr_i(addr),
    .d_in(d_in),
    .d_out(d_out),
    .count_o(counter_value),
    .overflow_o(overflow_o)
);

// test logic
initial begin
    // Initial values
    valid = 0;
    rd_wr = 0;
    addr = 2'b00;
    d_in = 8'd0;

    // Wait for reset deassertion
    @(posedge rst_n);
    repeat(2) @(posedge clk);
    
    // write limit register
    write_reg(2'd2, 8'd20, 1);
    
    // write data_in register
    write_reg(2'd3, 8'd15, 0);
    

    // read limit register
    read_reg(2'd2,1);
    $display("[%t] Limit register citit: %d", $time, d_out);
    
    // read data_in register
    read_reg(2'd3,0);
    $display("[%t] Data_in register citit: %d", $time, d_out);
    
    write_reg(2'd0, 8'b1__0__00___1_____00__1, 0); // enable=1, up_down=0 (up), clk_div=0, load=0, continue_at_overflow=0 
//                     en_up_div__c-ovf_//_load
   #90;
    write_reg(2'd0, 8'b1__1__00___1_____00__1, 0); // enable=1, up_down=0 (up), clk_div=0, load=0, continue_at_overflow=0 
    #200;





    // write limit register
    write_reg(2'd2, 8'd18, 1);
    
    // write data_in register
    write_reg(2'd3, 8'd30, 0);
    #10;

    write_reg(2'd0, 8'b1__1__00___0_____00__1, 0); // enable=1, up_down=0 (up), clk_div=0, load=0, continue_at_overflow=0 
    #200;


//     // write ctl register to enable counting up
// //                     en_up_div__c-ovf_//_load
//     #60;
//     write_reg(2'd0, 8'b1__1__00___0_____00__0, 0); // enable=1, up_down=1 (down), clk_div=0, load=0, continue_at_overflow=0


//     #200;
//     write_reg(2'd0, 8'b1__1__00___1_____00__1, 0);
    //lets check if we set continue_at_overflow it will continue counting after overflow


//     write_reg(2'd0, 8'b1__1__01___0_____00__1, 0); // enable=1, up_down=0 (up), clk_div=0, load=0, continue_at_overflow=0 
// //                     en_up_div__c-ovf_//_load
//     #50;
//     write_reg(2'd0, 8'b1__1__00___0_____00__1, 0);
    read_reg(2'd0,0);
    $display("[%t] Control Register citit: %d", $time, d_out);

    #600;
    $stop;
end

//--------------------- need to test more cases -----------------------  




// --- DEFINE TASKS ---

task write_reg(input [1:0] addr_p, input [7:0] data_p, input back_to_back = 0);
    @(posedge clk);
    valid <= 1;
    rd_wr <= 0;
    addr  <= addr_p;
    d_in  <= data_p;
    
    if(!back_to_back) begin
        @(posedge clk);
        valid <= 0;
        d_in  <= 8'd0;
    end
endtask

task read_reg(input [1:0] addr_p, input back_to_back = 0);
    @(posedge clk);
    valid <= 1;
    rd_wr <= 1;
    addr  <= addr_p;
    if(!back_to_back) begin
        @(posedge clk);
        valid <= 0;
    end
endtask

endmodule