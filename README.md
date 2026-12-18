# openwifi FPGA Reference Manual

Reference manual for the IP cores of the [openwifi](https://github.com/open-sdr/openwifi) FPGA design: `openofdm_rx`, the 802.11a/g/n OFDM receiver, `xpu`, the real-time MAC core, `rx_intf`, the receive sample and DMA interface, `openofdm_tx`, the 802.11a/g/n OFDM transmitter, `tx_intf`, the transmit frame and DAC interface, and `side_ch`, the side channel for CSI and IQ capture. It documents the RTL at the fixed commits listed on its title page.

Chapter sources are in `chapters/`, with figures in `figures/`.

## Get the PDF

Download it from [Releases](../../releases). The latest release is always at `https://github.com/thomas-montano/openwifi-manual/releases/latest/download/openwifi-fpga-manual.pdf`. The [development draft](https://github.com/thomas-montano/openwifi-manual/releases/download/draft/openwifi-fpga-manual.pdf) is rebuilt from every push to `main`. The title page of a released PDF names its release. A PDF built anywhere else says "Draft".

## Build

```bash
latexmk -pdf main.tex
```

## License

The manual is licensed under [CC BY 4.0](LICENSE). Code excerpts quoted from openofdm (Apache 2.0) and openwifi-hw (AGPL 3.0) keep the licenses of those repositories.
