module programable_counter (
    input logic clk_i,
    input logic rst_ni,
    
    //input interface
    input logic valid_i,
    input logic rd_wr_i, // 0-write, 1-read
    input logic [1:0] addr_i, // 0-ctl, 1-counter_value, 2-limit, 3-data_in
    input logic [7:0] d_in,  // data to be written
    output logic [7:0] d_out,  // data to be read

    //output interface
    output logic [7:0] count_o,
    output logic overflow_o

);

reg [7:0] ctl; // control register  [ 7: enable, 6: mode(0-up,1-down), 5-4: clk_div, 3:continue_at_overflow, 2-1: none, 0: load ]
//                                    LSB ------------------------------------------------------------------------------- MSB
reg [7:0] counter_value;   // counts in range 0-255
reg [7:0] data_in;         // data to be loaded into counter
reg [7:0] limit;           // max value for counter  //min value is 0

wire enable;
wire up_down; // 0-up, 1-down
wire [1:0] clk_div;        // 0 - 1clk, 1 - 2clk, 2 - 4clk, 3 - 8clk
wire continue_at_overflow;
wire load;

//pentru divizare ceas
logic [2:0] cnt_aux; // numara pana la 8 pentru divizare
logic aux_en;
//
logic start_is_past_limit;

assign enable = ctl[7];
assign up_down = ctl[6];
assign clk_div = ctl[5:4];
assign continue_at_overflow = ctl[3];
//assign none = ctl[2:1]; good for future use
assign load = ctl[0];

assign count_o = counter_value;

// if user tries to load a value that is not possible with current direction  ex: up and data_in > limit
// we consider that the counter will start from 0 (up) or 255 (down)
// this is checked when loading into counter
assign start_is_past_limit = (up_down == 0) ? (data_in >= limit) : (data_in <= limit);


always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        ctl <= '0;
    else if(valid_i == 1 && rd_wr_i == 0 && addr_i == 0)
        ctl <= d_in;
    else
        ctl <= ctl& {7'b1111111, 1'b0};  // ramane ce a fost inainte cu & fara sa afecteze restul bitilor si modific load 0
end

// counter logic
always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        counter_value <= 8'd0;
    // else if(valid_i == 1 && rd_wr_i == 0 && addr_i == 1) //should be only read!!!! if we want to write then nothing happens
        // counter_value <= d_in; only hardware load
    else if(load == 1) begin // if load bit is set get data from data_in register
        counter_value <= data_in;
    end
    else if(load == 0) begin
        if(continue_at_overflow == 1) begin
            if(enable == 1 && aux_en == 1) begin  // enable si aux_en de la clk_div
                if(up_down == 0) begin // up
                    if(counter_value >= limit) 
                        counter_value <= start_is_past_limit ? 8'd0 : data_in;
                    else 
                        counter_value <= counter_value + 1;
                end
                else begin // down
                    if(counter_value <= limit)
                        counter_value <= start_is_past_limit ? 8'hFF : data_in;
                    else 
                        counter_value <= counter_value - 1;
                end
            end
        end
        else begin
            if(enable == 1 && aux_en == 1) begin
                if(up_down == 0) begin // up
                    if(counter_value < limit) 
                        counter_value <= counter_value + 1;
                end
                else begin // down
                    if(counter_value > limit)
                        counter_value <= counter_value - 1;
                end
            end
        end
    end
end


/// limit register logic
always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        limit <= 8'hFF;
    else if(valid_i == 1 && rd_wr_i == 0 && addr_i == 2)
        limit <= d_in;
end

//data_in register logic
always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        data_in <= 8'd0;
    else if(valid_i == 1 && rd_wr_i == 0 && addr_i == 3)
        // data_in <= d_in > limit ? limit : d_in;
        data_in <= d_in; // we allow loading any value, even if it's past limit, the check will be done when loading into counter
end

//d_out logic
always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        d_out <= 8'd0;
    else if(valid_i == 1 && rd_wr_i == 1) begin
        case(addr_i)
            2'b00: d_out <= ctl;
            2'b01: d_out <= counter_value;
            2'b10: d_out <= limit;
            2'b11: d_out <= data_in;
            default: d_out <= 8'd0;
        endcase
    end
    else
        d_out <= 8'd0;
end

        
//overflow logic
// always_ff @(posedge clk_i or negedge rst_ni) begin
//     if(~rst_ni)
//         overflow_o <= 1'b0;
//     else if(enable == 1 && load == 0) begin
//         if(up_down == 0) begin // up
//             if(counter_value >= limit - 1'b1) begin
//                 overflow_o <= 1'b1;
//             end
//             else begin
//                 overflow_o <= 1'b0;
//             end
//         end
//         else if(up_down == 1) begin // down
//             if(counter_value <= 8'd0 + 1'b1) begin // limit + 1'b1 
//                 overflow_o <= 1'b1;
//             end
//             else begin
//                 overflow_o <= 1'b0;
//             end
//         end
//     end
//     else begin
//         overflow_o <= 1'b0;
//     end     
// end



// combinational overflow logic because we want to know imediately when overflow happens
// if load is set, overflow is 0 no matter what
// overflow happens only when enabled and not loading
// can t be done with register overflow because we have user that updates ctl, data_in and/or limit registers and we want to know imediately if overflow happens after that
// so we can react based on prediction with calculating next value of counter
assign overflow_o = (enable && aux_en && !load) ? 
                    ( 
                        (up_down == 0 && counter_value >= limit) || // up 
                        (up_down == 1 && counter_value <= limit)    // down
                    ) : 1'b0;


//logica pentru divizare ceas

always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        cnt_aux <= 3'd1; // modificat de la 0 la 1 ca sa nu avem problema la % de 0
    else if(enable == 1) begin
            cnt_aux <= cnt_aux + 1;
    end
end

always_ff @(posedge clk_i or negedge rst_ni) begin
    if(~rst_ni)
        aux_en <= 1'b0;
    else if ( enable == 1 || (load==0 && !clk_div == 2'b00)) // only count when enabled and not loading
        case(clk_div)
            2'b00: aux_en <= 1'b1; // 1 clk
            2'b01: aux_en <= cnt_aux % 2; // 2 clk
            2'b10: aux_en <= (cnt_aux % 4 == 0); // 4 clk
            2'b11: aux_en <= (cnt_aux % 8 == 0); // 8 clk
        endcase
    else
        aux_en <= 1'b0; // if not enabled or loading then aux_en is 0
end
endmodule
