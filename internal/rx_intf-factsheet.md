# rx_intf fact sheet

Source: openwifi-hw `fa6c896`, `ip/rx_intf/`. Driver: openwifi `c721b67`. Internal working notes, not part of the manual. The openwifi-hw checkout was verified at the pinned commit. All RTL files, the project Tcl, and the unit test were read in full.

## Top level rx_intf.v (526 lines)

- Parameters (10-25): GPIO_STATUS_WIDTH 8, RSSI_HALF_DB_WIDTH 11, ADC_PACK_DATA_WIDTH 64, IQ_DATA_WIDTH 16, RSSI_DATA_WIDTH 10 (unused), AXI data 32 and address 7, S00/M00 AXIS data 64, WAIT_COUNT_BITS 5, MAX_NUM_DMA_SYMBOL 8192, TSF_TIMER_WIDTH 64. MAX_BIT_NUM_DMA_SYMBOL = clogb2(8192) = 14 (126-133).
- Ports (27-123): 73 total. Eight debug outputs, GPIO raw/filtered, ADC clock/reset/data/valid, two TX I/Q inputs and valid, two sample outputs and strobe, 14 receiver inputs, FCS LED, RX interrupt out, S2MM interrupt in, seven XPU connections, AXI4-Lite, AXI4-Stream master.
- trigger_out0 to 7 mirror slv_reg1[7:0] (227-234). No other use of register 1.
- sample0 = {rf_i0_to_acc, rf_q0_to_acc}, sample1 likewise (237-238). I is [31:16], Q [15:0].
- fcs_valid = fcs_in_strobe & fcs_ok, sig_valid = header strobe & header valid (239-242). fcs_invalid and sig_invalid are derived but unused.
- AXIS TLAST = internal TLAST OR auto-recovery TLAST (244-247).
- fcs_valid_internal = fcs_valid if reg5[3]=0, otherwise any fcs_in_strobe (249). Used only by interrupt selection.
- rx_pkt_intr = reg2[0] if reg2[8]=1, else intr_internal (250). intr_internal = delayed rx_pkt_intr_internal if reg2[12]=0, else fcs_valid_internal (252).
- num_dma_symbol_to_ps = monitor_num_dma_symbol_to_ps - 1 if reg5[5]=1, else reg9 - 1 (254). The AXI master uses an inclusive final read pointer.
- reg5[16] enables automatic AXI-master reset (256-257).
- Register fields from the s00 AXI slave drive m00 logic with no synchronizer (249-266, 331-333, 403-519). s00_axi_aclk and m00_axis_aclk must be one clock.
- Automatic recovery TLAST is ORed onto m00_axis_tlast with no TVALID (247). m00_axis_tlast from rx_intf_m_axis includes TREADY (m_axis 63, 67-68).
- adc_data_after_sel swaps the two 32-bit antenna pairs when synchronized reg16[0] is 1 (259). adc_data_internal zeros the low 32 bits while synchronized mute is high and keeps the high pair (260).
- Loopback source reg3[8] selects iq0/1_from_tx_intf and iq_valid_from_tx_intf instead of the ADC-interface output (262-266).
- reg31[31] is assigned 0 (268). Bits [30:0] have no driver in rx_intf.v.
- mute and antenna flag each cross s00_axi_aclk to adc_clk with xpm_cdc_array_single, four destination stages and registered source (270-298).
- fcs_ok_led toggles on a rising edge of fcs_ok, not fcs_valid, on m00_axis_aclk (300-307).
- gpio_status_rf_to_bb: adc_clk/adc_rst to m00_axis clock/reset, valid bw20_iq_valid (309-321).
- adc_intf: adc_clk/adc_rst to m00_axis clock. acc reset = m00 reset & ~reg0[5]. bb_gain = reg11[2:0] (323-336).
- AXI slave instance (338-397): writable registers 0 to 13 and 16, read-only input 31.
- rx_iq_intf reset = m00 reset & ~reg0[3]. fifo_in_en = ~reg4[1], fifo_out_en = ~reg4[2], bb_20M_en = reg4[3], valid delay select = reg3[4] (399-421). These controls are inert with the hard-coded bypass except reg3[8] in the top level.
- byte packer reset = m00 reset & ~reg0[7] & ~pkt_header_valid_strobe. Sequence reset omits header strobe (423-438).
- rx_intf_pl_to_m_axis reset = m00 reset & ~reg0[8] (440-500). Inputs: XPU drop/valid, locked RSSI/GPIO, S2MM interrupt, TSF, reg12 timeout, reg5 start mode, reg6 external trigger and maximum length, reg7 source, reg13 interrupt delay, receiver fields, byte packer output.
- rx_intf_m_axis reset = m00 reset & ~reg0[4] & ~m_axis_auto_rst. START_COUNT_CFG tied 0. endless = reg5[9] (502-524).
- fulln_from_m_axis_to_acc and m_axis_fifo_data_count are declared but have no consumer (194-195, 522-523).

## AXI slave rx_intf_s_axi.v (779 lines)

- AXI address width 7, ADDR_LSB 2, OPT_MEM_ADDR_BITS 4 (14-16, 134-135). Bits [6:2] select 32 registers (321, 686). Only 7 address bits enter the slave, so the 128-byte map repeats through the 64 KB board window.
- Writable regs 0 to 13 and 16, all reset to 0 (140-171, 293-317). Register 31 is captured from SLV_REG31 every cycle (743-774). Slots 14, 15, 17 to 30 read 0 and ignore writes (546-579, 686-720).
- Byte strobes honored on writable registers (319-440).
- Old Xilinx template: AWREADY and WREADY pulse when both AWVALID and WVALID are high (213-282). BRESP and RRESP always OKAY (591-616, 656-677). RDATA registered (723-740).

## adc_intf.v (177 lines)

- adc_rst is synchronous active high in adc_clk. acc_rstn is synchronous active low in acc_clk (52-56, 120-127).
- bb_gain crosses acc_clk to adc_clk with 3-bit xpm_cdc_array_single, four destination stages and registered source (38-50).
- adc_valid_count is one bit and toggles on each adc_data_valid (109-118). adc_valid_decimate = (count==0), so every second valid event when valid is continuous.
- adc_data_shift updates whenever adc_valid_decimate is high, without a direct adc_data_valid qualifier (52-107).
- Gain is a left shift by 0 to 6 for codes 0 to 6, separately on four 16-bit lanes (58-97). Code 7 uses blocking assignments and a shift of 4 (98-103). No saturation or sign preservation beyond taking the low 16 shifted bits.
- Data crosses through two acc_clk registers (120-134). The valid crosses through two registers and a delayed copy. data_to_bb_valid is high when stage2 is 1 and its delayed copy is 0 (35-36), one pulse per rise of the synchronized decimation level.

## rx_iq_intf.v (273 lines)

- RX_IQ_RATE_ADAPTATION_BYPASS is defined as 1 in the source (10). Active branch (49-59): all I/Q and valid outputs are direct assignments, rf_iq = 0, wifi_rx_iq_fifo_emptyn = 0. No sequential state remains for reset to clear.
- Dormant branch (80-269): 32-entry 64-bit FWFT XPM FIFO, 20 MHz read pacing, occupancy-based rate adaptation, fifo enables, bb_20M_en, and valid delay selection. Do not document this as active behavior. It explains the surviving register fields and driver comments.

## gpio_status_rf_to_bb.v (122 lines)

- Async XPM FIFO, 16 entries of GPIO_STATUS_WIDTH=8, two CDC stages, standard read mode and read latency 1 (42-88). wr_en and rd_en are tied 1. Full, empty, overflow and underflow are unconnected.
- Raw FIFO output is gpio_status_bb_raw (66). Reset is rf_rst=adc_rst (84), not bb_rstn.
- Moving average is mv_avg_dual_ch with DATA_WIDTH0=8, DATA_WIDTH1=2, LOG2_AVG_LEN=5, updated on bb_iq_valid (90-101). Gain input is zero-extended raw [6:0], lock input is inverted raw bit 7 (94-95).
- Filtered output = {~average_lock[0], average_gain[6:0]} (40). Bit 7 is 1 when any of the last 32 raw bit-7 values was 1, and while the sums fill. Reset value 0x80.

## mv_avg_dual_ch.v (118 lines)

- 32-entry FWFT XPM FIFO at the default LOG2_AVG_LEN=5 (22, 50-92).
- Detects writes from increasing wr_data_count (45, 108), then updates running totals (111-114).
- Outputs are running_total >> LOG2_AVG_LEN (47-48). data_out_valid is delayed write-detect pulse (46, 107).
- Needs separated input valid strobes, as in the other cores using this helper.

## byte_to_word_fcs_sn_insert.v (93 lines)

- Two-stage byte/strobe/count delay (23-28, 47-64).
- byte_in_final = {fcs_ok, rx_pkt_sn} when fcs_in_strobe is high, otherwise delayed byte (35). byte_in_strobe_final remains the delayed byte strobe (36).
- rx_pkt_sn is 7 bits, reset only by rstn_sn, increments on rx_pkt_sn_plus_one (29, 39-45). The first passed frame increments it before its FCS, so its inserted sequence value is 1.
- Packing shifts bytes through byte_buf. At delayed byte_count[2:0]=7 it emits {final byte, prior 7 bytes}, first byte in [7:0] (67-76).
- If delayed byte_count==num_byte and no byte strobe, emits a final partial word for nonzero residue and zero-pads high bytes (77-88).
- word_out_strobe is otherwise 0 (89-91).
- With openofdm_rx FCS two cycles after the last byte (cycle F): word_out_strobe is high in F+1 for a length multiple of 8, in F+2 otherwise. openofdm_rx holds byte_count = pkt_len for one cycle only (dot11.v 1127-1129), so the partial word fires once.
- The original last FCS byte is replaced, not appended. Frame length remains pkt_len.

## rx_intf_pl_to_m_axis.v (306 lines)

- State codes (86-91): 0 WAIT_FOR_PKT, 1 DMA_HEADER0_INSERT, 2 DMA_HEADER1_INSERT_AND_START, 3 WAIT_FILTER_FLAG, 4 WAIT_DMA_TLAST, 5 WAIT_RST_DONE. WAIT_S2MM_INTR/COUNT_TO_TOP localparams at 83-84 are unused.
- Output mux (110-111): start mode 101 selects FSM-generated data/ready. Other modes select byte packer when src_sel=0 or rf_iq/rf_iq_valid when src_sel=1. Since active rx_iq_intf ties rf_iq=0, raw-I/Q data are zero while valid continues.
- rx_pkt_sn_plus_one = state WAIT_FILTER_FLAG & drop_valid & ~drop (113).
- Start modes (115-146): 000 fcs_valid, 001 sig_valid, 010 external trigger, 101 internal start_m_axis, all others 0.
- TSF captured on sig_valid (148-160).
- WAIT_FOR_PKT accepts sig_valid, ht_unsupport=0, and 14 <= pkt_len <= max_signal_len_th (184-195). monitor length = ceil(pkt_len/8)+2.
- HEADER0 loads captured TSF and ready=1 (198-209). HEADER1 loads metadata word (211-222).
- Metadata word (215): [63:56] phase_offset_taken[7:0], [55] ht_aggr_last, [54] ht_aggr, [53] ht_sgi, [52] pkt_rate[7], [51:48] pkt_rate[3:0], [47:32] pkt_len, [31:24] 8'd1, [23:16] gpio_status_lock_by_sig_valid, [15:11] 0, [10:0] rssi_half_db_lock_by_sig_valid.
- WAIT_FILTER passes data_from_acc to output. Timeout has priority. Pass starts AXI and goes WAIT_DMA_TLAST. Drop asserts m_axis_rst and goes WAIT_RST_DONE (224-254).
- WAIT_DMA_TLAST returns to WAIT_FOR_PKT on m_axis_tlast. Timeout asserts m_axis_rst and m_axis_tlast_auto_recover (256-273).
- Timeout counter increments on tsf_pulse_1M, tests old value > 13-bit top, and is enabled by ~reg12[31] (229, 248, 262, 268). At top=8191 the 13-bit counter cannot exceed the top.
- WAIT_RST_DONE holds reset for eight cycles, rst_count 0 through 7, clears automatic TLAST and monitor length, then returns to WAIT_FOR_PKT (275-290).
- Interrupt: rising s2mm_intr clears count and rx_pkt_intr (295-303). Otherwise count increments to count_top_scale_plus1 and rx_pkt_intr is high when old count==count_top_scale. count_top_scale = reg13[14:0]*COUNT_SCALE and plus1 are registered (181-182). Driver value 300 and COUNT_SCALE 10 give about 30 us.

## rx_intf_m_axis.v (224 lines)

- States (44-46): 0 IDLE, 1 INIT_COUNTER, 2 SEND_STREAM.
- init_txn_pulse = rising edge of start_1trans (57-70, 73-85).
- IDLE to INIT_COUNTER on pulse. START_COUNT_CFG=0 makes INIT_COUNTER one cycle, then SEND_STREAM (87-130).
- read_pointer resets on reset or start pulse, increments only on tx_en=TREADY & TVALID, tx_done after pointer passes final count (146-166).
- TVALID = SEND_STREAM & (pointer <= final count or endless) & ~EMPTY (66).
- axis_tlast = pointer==final count & tx_en & ~endless. External TLAST = axis_tlast & ~delayed copy (63, 67, 132-144).
- TSTRB is all ones always (64). TDATA is FWFT XPM FIFO output.
- FIFO 8192 x 64, FWFT, read latency 0, read count enabled (180-222). wr_en=ACC_DATA_READY with no full gating. full and overflow have no core-level consumer.
- Maximum one 64-bit beat per cycle when ready and nonempty.

## Register field inventory

- reg0: [3] rx_iq reset, [4] M AXIS reset, [5] ADC acc-side reset, [7] byte packer and sequence reset, [8] DMA control reset. Other bits stored only (top 331, 403, 425-426, 449, 509).
- reg1: [7:0] debug trigger outputs only (227-234). Driver calls it MIXER_CFG, but mixer write is commented out (driver rx_intf.c 273).
- reg2: [0] forced interrupt level, [8] force select, [12] select FCS interrupt instead of delayed S2MM (250-252). Driver 0x100 disables and 0 enables normal interrupt.
- reg3: [4] dormant valid delay select, [8] active TX-to-RX I/Q loopback source (262-266, 418).
- reg4: [1] FIFO input enable, [2] output enable, [3] 20M enable, all dormant under bypass (410-412 and rx_iq_intf 49-59).
- reg5: [2:0] start mode, [3] any-FCS interrupt select, [5] automatic length, [9] endless M AXIS, [16] automatic reset enable (249, 254, 256, 475, 519). Other driver-commented bits have no load.
- reg6: [0] external start, [31:16] maximum packet length (476, 482).
- reg7: [0] packet versus raw-I/Q source outside start mode 101 (477, 110-111).
- reg8: stored and read back, no load. Driver writes 8 but automatic length uses monitor (325).
- reg9: manual total DMA beats when reg5[5]=0 (254). Driver writes 8 but normal mode uses automatic.
- reg10: stored and read back, no load. Driver writes 0x100 or 0x10 (327, 339).
- reg11: [2:0] ADC left shift (333). Driver writes 4 (328).
- reg12: [12:0] filter/TLAST timeout in microseconds, [31]=1 disables automatic recovery (473-474).
- reg13: [14:0] S2MM delay in 0.1 us before COUNT_SCALE multiplication (479, 181). Driver writes 300 (297).
- reg16: [0] antenna pair swap, synchronized into adc_clk (295). Driver maps odd RX antenna number to 0 and even to 1 (sdr.c 1520, 1559).
- reg31: input-only slot, bit31 tied 0, other bits undriven in top level (268; slave 773).

## DMA buffer and Linux interpretation

- Beat 0 bytes 0 to 7: 64-bit TSF captured at valid header.
- Beat 1 bytes 8 to 15: metadata above. Byte 10 lies inside AGC field at [23:16]. Driver treats the u16 at offset 10 as packet-existing flag plus AGC, and clears the whole u16 after processing (sdr.c 501, 509, 662). RTL sets [31:24]=1, not a bit adjacent to GPIO. Byte 11 is 1, so the u16 at offset 10 is 0x0100 | gpio_status.
- Bytes 12 to 13: pkt_len. Bytes 14 to 15: rate flags, phase offset in byte 15.
- Payload begins byte 16. Linux reads TSF, RSSI, length, rate, flags, CFO and FCS at sdr.c 514-529, and copies pkt_len bytes from offset 16 at 585.
- Final payload byte: bit7 FCS result, bits6:0 sequence. Linux masks bit7 (529-534). Sequence use is commented out.
- Final AXI beat zero-pads unused high bytes and still has TSTRB=all ones.
- Normal total bytes = 16 + 8*ceil(pkt_len/8). At pkt_len=1700: 1720 bytes. RX_BD_BUF_SIZE=2048 (sdr.h 144), leaving 328 bytes. Driver overflow test is len > 2048-16 = 2032 (sdr.c 519).
- Cyclic DMA uses RX_BD_BUF_SIZE segments (sdr.c 447).

## Driver rx_intf.c and sdr.c

- Compatible sdr,rx_intf (rx_intf.c 163-167). Probe maps register region and calls hw_init normal antenna 0, lengths 8,8 (403-420).
- hw_init first writes reg12=7000, reset sequence 0 eight times, all ones 32 times, 0 eight times, holds M AXIS reset (179-189).
- Loopback branch (193-224): reg3=0x15, reg7=1, reg5=0x37 then 0x1037, reg4 bit3, reg8/9 lengths, reset bits2 and4, ext trigger pulse. Reg5[12] has no current RTL load and reg3 low bits have no active load except bit4 dormant. Treat current loopback behavior as needing simulation, not as established by comments.
- Normal branch (289-335): reg0=0 and M AXIS held, reg2=0x100, reg13=300, reg4=0, reg5=0x10025, reg6=1700<<16=0x06A40000, reg7=0, reg8=8, reg9=8, reg10=0x100, reg11=4, pulse reg0 bits2 and4, hold M AXIS. Reg16 is deliberately not rewritten.
- Bypass mode writes reg10=0x10, which has no load (338-340).
- sdr.c openwifi_start calls hw_init then holds interrupt/M AXIS during DMA setup (1645-1658), and enables normal interrupt and releases M AXIS at 1720-1722. Stop reverses these at 1773-1774.
- sdrctl category name rx_intf (cmd.c 59-60, 125-126), read/write paths sdrctl_intf.c 290-291 and 398-399.

## Board integration

- All 12 board system.bd files were parsed. Common: ADC external adc_clk/data/valid/reset and gpio_status; AXI4-Lite on axi_interconnect_1/M04_AXI; M00 AXIS to axi_dma_1/S_AXIS_S2MM; s2mm_intr from axi_dma_1/s2mm_introut; rx_pkt_intr to external rx_pkt_intr.
- Common receiver inputs from openofdm_rx, XPU filter and metadata inputs, TX loopback from tx_intf iq*_for_check.
- sample0 to openofdm_rx sample_in, side_ch sample0_in and xlslices for XPU I/Q. sample1 to side_ch only. sample_strobe to openofdm_rx, XPU and side_ch.
- s00_axi_aclk and m00_axis_aclk same clock net, likewise resets, in every board. adc_clk is separate and shared with tx_intf dac_clk.
- trigger_out0 to 7 have no net in all board designs.
- fcs_ok_led to led2 only on zed_fmcs2 and zcu102_fmcs2, open on other ten.
- gpio_status_bb always to XPU. On e310v2, neptunesdr, plutosky_r2 and zc702_fmcs2 it also goes to side_ch gpio_status and gpio_status_bb_raw is open. On the other eight, raw goes to side_ch gpio_status.
- Base 0x83C20000 on all eleven Zynq-7000 designs, 0x00A0040000 on zcu102_fmcs2, 64 KB (zed system.bd 7803-7806; zcu102 6618-6621).

## Build and simulation

- rx_intf.tcl args: board default zed_fmcs2, NUM_CLK_PER_US default 100, up to five macro args (27-52). Macros become RX_INTF_<ARG> (56-84).
- Appends src/rx_intf_pre_def.v (57), rewrites clock_speed.v (98-101), copies board_def.v (102). Board name macro appended too.
- Project uses ten RTL files (234-245). src/mv_avg.v is not listed and uninstantiated. No XCI files or constraints.
- Project and simulation top rx_intf, no simulation sources (259, 285, 301). Creates but does not launch synthesis/implementation.
- create_vivado_proj.sh sources Vivado 2022.2 settings (44), passes unquoted args (77).
- Board flow writes NUM_CLK_PER_US=100 and board_def files (boards/ip_repo_gen.tcl 45-53, 72-92), packages user.org:user:rx_intf:1.0 through package_ip_complex.tcl 16-24.
- Active XPM: three CDC arrays (1-bit mute, 1-bit antenna, 3-bit gain), 16x8 async AGC FIFO, 32x10 sync AGC-average FIFO, 8192x64 sync DMA FIFO. Dormant 32x64 rate-adapter FIFO excluded by preprocessor.
- Only unit test adc_intf_tb. adc_clk 40 MHz, acc_clk raw 100 MHz delayed 3.3 ns, adc_valid=1, gain=0, incrementing adc_data (adc_intf_tb.v 22-71). No dump active, no checks or pass criterion. Tcl hard-codes xczu9eg-ffvb1156-2-e and Vivado 2018 flows (90, 310, 376). Creates project, does not launch simulation.

## Facts requiring measurement or simulation

- Absolute and variable latency from adc_data/adc_valid to sample_strobe for the board clock relationships, and whether the two-register data/valid CDC has constraints outside this repository.
- Latency from gpio_status_rf to raw and filtered GPIO outputs, including async FIFO and 32-sample averaging.
- Cycle-accurate DMA start and TLAST behavior across all start modes, residues, TREADY stalls, and filter outcomes.
- Behavior when the DMA FIFO fills, since full and overflow are unconnected at core level.
- Current AXIS and raw-I/Q loopback behavior, given active bypass and stale driver-only controls.
- Synthesis read value of reg31[30:0], which are undriven in the top level.
- Resource use and worst negative slack for zynq and zynquplus with Vivado 2022.2.
