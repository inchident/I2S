# I2S Audio Transceiver in Verilog

This repository contains a Verilog implementation of an Inter-IC Sound (I2S) serial bus transceiver. The design includes fully independent Transmitter (TX) and Receiver (RX) modules for handling digital audio data, alongside comprehensive self-checking testbenches for verification.

[cite_start]The current implementation supports standard 16-bit stereo audio data[cite: 133, 178].

## Architecture Overview

Instead of treating the slow I2S clocks as actual routing clocks—which can lead to timing violations and Clock Domain Crossing (CDC) issues—this architecture uses a high-speed system clock (`clk`) to oversample the bit clock (`bclk`) and left/right word clock (`lrclk`). 

* [cite_start]**Edge Detection:** The design uses 2-bit synchronizers to detect the rising and falling edges of `bclk` and the toggling of `lrclk`[cite: 135, 179].
* **Transmitter (`i2s_tx.v`):** Performs parallel-to-serial conversion. [cite_start]It loads 16-bit left/right data and shifts the serial bits out (`sdout`) on the falling edge of `bclk`[cite: 149, 150]. [cite_start]A `tx_ready` flag pulses to indicate when a new word has been loaded and the host can prepare the next data[cite: 148, 149].
* **Receiver (`i2s_rx.v`):** Performs serial-to-parallel conversion. [cite_start]It samples incoming serial data (`sdin`) on the rising edge of `bclk`[cite: 193]. [cite_start]Once a full 16-bit word is assembled, it latches the data to the respective `left_data` or `right_data` bus and asserts a `data_valid` flag[cite: 194, 195, 196].

## Protocol Compliance
This design adheres to the standard I2S specification:
* [cite_start]**MSB First:** Data is transmitted and received starting with the Most Significant Bit[cite: 146, 209].
* **1-Clock Delay:** The MSB is transmitted one `bclk` cycle after the `lrclk` transition[cite: 145].
* [cite_start]**Channel Select:** `lrclk = 0` indicates the Left channel, and `lrclk = 1` indicates the Right channel[cite: 140, 141].

## Repository Structure

```text
├── src/
│   ├── i2s_tx.v      # I2S Transmitter module
│   ├── i2s_rx.v      # I2S Receiver module
├── tb/
│   ├── tb_tx.v       # Self-checking testbench for Transmitter
│   ├── tb_rx.v       # Self-checking testbench for Receiver
└── README.md