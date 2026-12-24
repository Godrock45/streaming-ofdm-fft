# Streaming 64-point OFDM FFT

A 64-point FFT in SystemVerilog, the size used by Wi-Fi 802.11a/g OFDM. It takes one complex sample per clock and puts one out per clock.

## Design

- Radix-2 single-path delay feedback, decimation in frequency
- Six stages with delays of 32, 16, 8, 4, 2 and 1 samples
- 16-bit Q1.15 data and Q1.14 twiddles
- Each stage divides by 2, so the output is the FFT divided by 64
- Four complex multipliers; the last two stages only need 1 and -j
- Latency of 73 clocks with no gaps in the input

```
in -> stage32 -> stage16 -> stage8 -> stage4 -> stage2 -> stage1 -> out
```

## Interface

| Signal | Meaning |
| --- | --- |
| `clk`, `rst` | clock, synchronous active-high reset |
| `in_valid`, `in_re`, `in_im` | input sample, gaps allowed |
| `out_valid`, `out_re`, `out_im` | output sample |
| `out_bin` | frequency bin of this output |

Outputs come out in bit-reversed order. The last 63 outputs of a frame leave as the next frame goes in.

## Test

Needs Icarus Verilog 12, Python 3 and NumPy.

```
python run.py
```

The testbench compares every output with a bit-exact Python model, with 0%, 30% and 70% idle input cycles. Inputs are QPSK, 16QAM and 64QAM OFDM symbols, tones, an impulse, DC, full-scale noise and clamping cases.

SQNR against a floating-point FFT is 63 to 68 dB on the OFDM symbols.
