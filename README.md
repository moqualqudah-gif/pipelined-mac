# Pipelined Multiply-Accumulate Unit

Two versions of a signed multiply-accumulate (MAC) unit in SystemVerilog. I built both to see what one extra pipeline register gains and what it costs.

- `mac.sv`: multiplies and adds in the same clock cycle
- `mac_pipe.sv`: has a register between the multiplier and the adder

I made this for ESE 507 (Advanced Digital System Design) at Stony Brook University. The pipelined version became the starting point for my [convolution engine](https://github.com/moqualqudah-gif/convolution-engine).

## How it works

- Each valid input pair is multiplied and added to the accumulator.
- The output is the accumulator shifted right by `Q`, then limited to the largest or smallest value that fits.
- The data width and accumulator width are parameters.
- In the pipelined version, the valid signal and `Q` are delayed too, so they stay lined up with the product.

## Results

Synthesized in Synopsys Design Compiler with the Nangate 45 nm library, using 16-bit data and a 48-bit accumulator:

| | Baseline | Pipelined |
| --- | --- | --- |
| Clock period | 1.35 ns | 1.25 ns |
| Timing | Met | Met |
| Cell area | 2,386.82 µm² | 2,714.53 µm² |

The register allowed a 7.4% shorter clock period for 13.7% more area.

Both versions passed simulation with nine sets of parameters, including extreme values and saturation. The course provided that testbench, so it is not included here.
