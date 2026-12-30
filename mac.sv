// Moqu Alqudah
// Unpipelined MAC unit: acc += input0*input1, then shift right by Q and saturate
module mac #(
    parameter WIDTH = 16,
    parameter ACCW  = 48
) (
    input signed [WIDTH-1:0] input0, input1, init_value,
    input [6:0] Q,
    output logic signed [WIDTH-1:0] out,
    input clk, reset, init_acc, input_valid
);
//-------------------------------signals-------------------------------//
    logic signed [2*WIDTH-1:0] product; // multiplier output
    logic signed [ACCW-1:0] sum; // adder output
    logic signed [ACCW-1:0] acc; // accumulator register
    logic signed [ACCW-1:0] shifted; // acc >>> Q
    logic [6:0] q_reg; // Q delayed one cycle to align with acc

//---------------------------------saturation limits-------------------------------//
    // largest and smallest values that fit in WIDTH bits (for saturation)
    localparam signed [ACCW-1:0] MAXOUT = (1 <<< (WIDTH-1)) - 1;
    localparam signed [ACCW-1:0] MINOUT = -(1 <<< (WIDTH-1));  

//-------------------------------datapath---------------------------------//
    assign product = input0 * input1;
    assign shifted = acc >>> q_reg; // uses the delayed Q, not the live input
    assign sum = product + acc;

//--------------------------------Q reg-------------------------------//
    // capture Q only when the inputs are valid, holds otherwise
    always_ff @(posedge clk) begin
        if (reset == 1)
            q_reg <= 0;
        else if (input_valid == 1)
            q_reg <= Q;
    end

//-----------------------------------accumulator-------------------------------//
    // accumulator: reset, then init_acc loads init_value, then valid input adds the product
    always_ff @(posedge clk) begin
        if (reset == 1)
            acc <= 0;
        else if (init_acc == 1)
            acc <= init_value;
        else if (input_valid == 1)
            acc <= sum;
    end

//-------------------------------output logic----------------------------------//
    // saturate the shifted value to the WIDTH-bit output range
    always_comb begin 
        if (shifted > MAXOUT)
            out = MAXOUT;
        else if (shifted < MINOUT)
            out = MINOUT;
        else
            out = shifted;
    end

endmodule
