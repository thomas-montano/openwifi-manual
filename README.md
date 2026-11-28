# openwifi FPGA Reference Manual

Reference manual for the IP cores of the [openwifi](https://github.com/open-sdr/openwifi) FPGA design: `openofdm_rx`, the 802.11a/g/n OFDM receiver, and `xpu`, the real-time MAC core. It documents the RTL at the fixed commits listed on its title page.

## Get the PDF

Download it from [Releases](../../releases). The latest release is always at `https://github.com/thomas-montano/openwifi-manual/releases/latest/download/openwifi-fpga-manual.pdf`. The title page of a released PDF names its release. A PDF built anywhere else says "Draft".

## Build

```bash
latexmk -pdf main.tex
```

This needs a full TeX Live installation. Shell escape is not needed. To build in a container instead:

```bash
podman run --rm --network=none -v "$PWD":/work -w /work docker.io/texlive/texlive:latest-full latexmk -pdf main.tex
```

## License

The manual is licensed under [CC BY 4.0](LICENSE). Code excerpts quoted from openofdm (Apache 2.0) and openwifi-hw (AGPL 3.0) keep the licenses of those repositories.
