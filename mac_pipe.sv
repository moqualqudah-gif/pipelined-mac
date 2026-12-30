// Moqu Alqudah
// Pipelined MAC unit: same as mac.sv, with a pipeline register between multiplier and adder
module mac_pipe #(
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
    logic signed [2*WIDTH-1:0] pipe; // pipeline register: product delayed one cycle
    logic [6:0] q_reg; // Q delayed one cycle to align with pipe
    logic [6:0] q_reg2; // Q delayed two cycles to align with acc
    logic input_valid_d; // input_valid delayed one cycle (accumulator enable)

//---------------------------------saturation limits-------------------------------//
    // largest and smallest values that fit in WIDTH bits (for saturation)
    localparam signed [ACCW-1:0] MAXOUT = (1 <<< (WIDTH-1)) - 1;
    localparam signed [ACCW-1:0] MINOUT = -(1 <<< (WIDTH-1));  

//-------------------------------datapath---------------------------------//
    assign product = input0 * input1;
    assign shifted = acc >>> q_reg2; // uses Q delayed two cycles
    assign sum = pipe + acc; // adds the registered product, not the live one

//-------------------------------pipeline register---------------------------------//
    // no enable: acc only reads pipe when input_valid_d is 1
    always_ff @(posedge clk) begin
        if (reset == 1)
            pipe <= 0;
        else 
            pipe <= product;
    end

//-------------------------------valid delay---------------------------------//
    // delay input_valid one cycle to match the pipeline register
    always_ff @(posedge clk) begin
        if (reset == 1)
            input_valid_d <= 0;
        else
            input_valid_d <= input_valid;
    end

//-------------------------------Q reg---------------------------------//
    // capture Q only when the inputs are valid, hold otherwise
    always_ff @(posedge clk) begin
        if (reset == 1)
            q_reg <= 0;
        else if (input_valid == 1)
            q_reg <= Q;   
    end

    // second Q stage: advances with input_valid_d, in step with the accumulator
    always_ff @(posedge clk) begin
        if (reset == 1)
            q_reg2 <= 0;
        else if (input_valid_d == 1)
            q_reg2 <= q_reg;   
    end

//-----------------------------------accumulator-------------------------------//
    // accumulator: reset, then init_acc loads init_value, then the delayed valid adds the pipelined product
    always_ff @(posedge clk) begin
        if (reset == 1)
            acc <= 0;
        else if (init_acc == 1)
            acc <= init_value;
        else if (input_valid_d == 1)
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
