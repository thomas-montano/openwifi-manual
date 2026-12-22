# openwifi FPGA Reference Manual

The manual documents six IP cores in the [openwifi FPGA design](https://github.com/open-sdr/openwifi-hw). The title page identifies the exact receiver, hardware, and [driver](https://github.com/open-sdr/openwifi) revisions. The receiver revision differs from the one recorded by the hardware submodule.

## Get the PDF

[Download the latest release](https://github.com/thomas-montano/openwifi-manual/releases/latest/download/openwifi-fpga-manual.pdf). Its title page names the release tag and the manual commit. [Releases](../../releases) lists every published version.

The [development draft](https://github.com/thomas-montano/openwifi-manual/releases/download/draft/openwifi-fpga-manual.pdf) follows the current `main` commit. A successful build of that commit updates this PDF. Its title page says "Draft" and identifies the manual commit.

## Find a topic

Each core has a two-page quick reference after the title page. The **About this manual** bookmark leads to the notation and lookup tables. The index groups names by core and marks definitions in bold. Appendix B lists open questions and the evidence needed to resolve them.

| Chapter source | Reference topics |
| --- | --- |
| [`common`](chapters/common/) | Addresses, clocks, register interface, and build flow of all cores |
| [`openofdm_rx`](chapters/openofdm_rx/) | 802.11a/g/n OFDM reception, decoding, and FCS timing |
| [`xpu`](chapters/xpu/) | Real-time MAC, channel access, filtering, and ACK timing |
| [`rx_intf`](chapters/rx_intf/) | Receive samples, metadata, and DMA transfers |
| [`openofdm_tx`](chapters/openofdm_tx/) | 802.11a/g/n OFDM transmission and symbol timing |
| [`tx_intf`](chapters/tx_intf/) | Transmit queues, frame assembly, and DAC output |
| [`side_ch`](chapters/side_ch/) | CSI and IQ capture, triggers, and data formats |

The [openwifi wiki](https://thomas-montano.github.io/OpenWifi-Wiki/) covers setup, simulation, and deployment.

## Build

Run the following command from the repository root with a LaTeX distribution, Perl, and `latexmk` installed.

```bash
latexmk -pdf main.tex
```

This produces `main.pdf` with the index. The [verification guide](guides/verification.md) gives the clean build command that records the manual commit, the automated gate, and the manual checks. [Chapter sources](chapters/) and [figures](figures/) follow the [writing](guides/manual.md) and [LaTeX](guides/latex.md) guides.

## License

The manual is licensed under [CC BY 4.0](LICENSE). Code excerpts quoted from openofdm (Apache 2.0) and openwifi-hw (AGPL 3.0) keep the licenses of those repositories.
