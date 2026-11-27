# xpu fact sheet

Source: openwifi-hw `fa6c896`, `ip/xpu/src/`. Driver: openwifi `c721b67`. Internal working notes, not part of the manual.

## Top level xpu.v (868 lines)

- Parameters (13-26): GPIO_STATUS_WIDTH 8, DELAY_CTL_WIDTH 7, RSSI_HALF_DB_WIDTH 11, IQ_RSSI_HALF_DB_WIDTH 9, C_S00_AXIS_TDATA_WIDTH 64, IQ_DATA_WIDTH 16, WIFI_TX_BRAM_DATA_WIDTH 64, C_S00_AXI_DATA_WIDTH 32, C_S00_AXI_ADDR_WIDTH 8, TSF_TIMER_WIDTH 64, WIFI_TX_BRAM_ADDR_WIDTH 10.
- Ports 27-156. Includes openwifi_hw_git_rev.v, xpu_pre_def.v (2-3). XPU_ENABLE_DBG -> DEBUG_PREFIX (5-9).
- Register comments 159-223.
- 334 sifs_time = slv_reg9[31]? [13:7] : band==1?10:16. 331-335 timing overrides (preamble_sig 20, ofdm sym 4, slot band1: erp_short_slot?9:20 else 9, phy_rx_start_delay band1 24 else 25).
- 323 cw_exp_used = cw_en? cw_exp_dynamic : slv_reg6[19:16]. 324 cw = cw_exp_log. 325 slv_reg63 = OPENWIFI_HW_GIT_REV.
- 327-329 erp_short_slot = slv_reg4[24], band = slv_reg4[19:16], channel = slv_reg4[15:0].
- 337-339 relative_decoding_latency = (n_bit_in_last_sym*25)[14:8]; send_ack_wait_top = band==1? slv_reg18[14:0] : slv_reg18[30:16].
- 341-343 recv_ack_timeout_top_adj = band==1? slv_reg16[14:0]: slv_reg17[14:0]; recv_ack_sig_valid_timeout_top = [30:16]; recv_ack_fcs_valid_disable = ~[31].
- 345 fcs_valid = fcs_in_strobe & fcs_ok. 346 sig_valid = pkt_header_valid_strobe & pkt_header_valid.
- 348 mute_adc_out_to_bb = slv_reg1[0]? slv_reg1[31] : (tx_rf_is_ongoing|cts_toself_rf_is_ongoing|ack_cts_is_ongoing).
- 349 block_rx_dma_to_ps = internal & ~slv_reg1[2].
- 351 slice_en = {3,2,1,0}. 353 mac_addr = {slv_reg31[15:0], slv_reg30}.
- 355-366 FC_DI fields: [1:0] version [3:2] type [7:4] subtype [8] to_ds [9] from_ds [10] more_frag [11] retry [12] pwr [13] more_data [14] protected [15] order [31:16] duration.
- 368 slv_reg62 = {addr2[23:16],addr2[31:24],addr2[39:32],addr2[47:40]}.
- 370 slv_reg57 = {gpio_status_delay[6:0], iq_rssi_half_db(9), 1'b0, ~ch_idle_final, (tx_core|tx_bb|tx_rf|cts_toself_rf|ack_cts ongoing), demod_is_ongoing, ~gpio_status_delay[7], rssi_half_db(11)}.
- 375-376 slv_reg58/59 = tsf low/high.
- 378 pkt_for_me = addr1==mac_addr.
- 380 rssi_half_db_th = slv_reg8[10:0]. 381-385 nav_enable ~6[31], difs ~6[30], eifs ~6[29], aifs 0, cw_en ~6[28]. 386 cw_combined slv_reg19. 387-389 max_num_retrans 11[3:0], ack_tx_disable 11[4], ack_rx_disable 11[5].
- 391-392 eifs_trigger_by_last_rx_fail ~6[27], _tx_fail ~6[26].
- 394-422 edge_to_flip LEDs unless XPU_DISCONNECT_LED.
- Instances and resets: tx_on_detection 424-443 rstn & ~0[0]; cca 445-464 ~0[6]; csma_ca 466-523 ~0[6]; cw_exp 525-535 ~0[5]; tx_control 537-610 ~0[5]; pkt_filter_ctl 612-644 ~0[2]; phy_rx_parse 646-689 ~0[3] & ~pkt_header_valid_strobe; rssi 691-721 ~0[4], fifo_delay_rstn ~7[31]; time_slice_gen 723-743 ~0[7]; tsf_timer 745-754 aresetn only; spi_module 756-769 aresetn only; xpu_s_axi 772-865.
- tx_on_detection: slv_reg10 [7:0] bb_rf_delay, [14:8] rf_end_ext, [22:16] bb_start_tx_chain_on_delay, [30:24] bb_end_tx_chain_off_delay.
- cca wait_after_decode_top = slv_reg6[7:0].
- csma_ca: difs_advance slv_reg5[7:0], backoff_advance slv_reg5[15:8], random_seed {ddc_q[2], ddc_i[0]} (506).
- tx_control 550 tx_pkt_need_ack & ~ack_rx_disable. 569-571 cts_torts_disable 26[31], cts_torts_rate 26[20:16], duration_extra 26[15:0]. 580-582 ampdu_rx_tid_disable ~12[31], tid 12[4:1], start 12[0].
- pkt_filter_ctl 617-620 filter_cfg 27[13:0], high_priority_discard_mask 27[24:16], max_signal_len_th 5[31:16]. 625 self_bssid {29[15:0], 28}.
- rssi 706-707 delay_ctl 7[6:0], rssi_half_db_offset 7[26:16].
- time_slice_gen 730-735 count_total 20, start 21, end 22, [21:20] slice idx, [19:0] value.
- tsf 750-751 load_control slv_reg3[31], load_val {3[31:0]... actually 3[(64-32-1):0]=3[31:0], 2}.
- spi_disable slv_reg13[0] (765).

## AXI slave xpu_s_axi.v (1078 lines)

- ADDR_WIDTH 8, ADDR_LSB 2, OPT_MEM_ADDR_BITS 5 (167-168): 64 slots, bits [7:2].
- Writable regs: 0-13, 16-22, 26-31 (declared 169-ish, reset 394-446 all 0). Write case 452-839, byte strobes honored. 14, 15 inside block comment 550-564.
- slv_reg_wren_signal <= slv_reg_wren (449): one-cycle pulse after ANY register write, any address. Used by time_slice_gen.
- awready: needs awvalid & wvalid & aw_en (322-323). wready 376. bresp OKAY 863. arready 896. rresp OKAY 928. Read mux 945-1011, default 0 (1010). rdata registered 1028.
- RO: 57, 58, 59, 62, 63 captured every cycle 1066-ish (slv_reg57 <= SLV_REG57 at 1066). So reads lag by one cycle.

## tsf_timer.v (56)

- Loads on FALLING edge of tsf_load_control (35, 41): tsf_load_control==0 && reg==1. Comment line 14 and xpu.v:162 say rising edge.
- counter_1M wraps at COUNT_TOP_1M = NUM_CLK_PER_US-1 = 99 (board_def.v:12). tsf increments when counter_1M==0 (45-47), tsf_pulse_1M high one cycle per us.
- On load: tsf_pulse_1M 0, counter reset.

## edge_to_flip.v (27): flips output on each rising edge of input (23).

## Clock macros

- board_def.v: SAMPLING_RATE_MHZ 20 (9), ASSUMED_COUNTER_CLK_MHZ 10 (10), NUM_CLK_PER_SAMPLE (11), COUNT_TOP_1M (12), COUNT_SCALE = NUM_CLK_PER_US/10 (13).
- clock_speed.v generated: NUM_CLK_PER_US 100 (boards/ip_repo_gen.tcl:46-48, boards/openwifi.tcl:21-23).

## csma_ca.v (522)

- Backoff states (76-82): 0 IDLE, 1 BACKOFF_CH_BUSY, 2 BACKOFF_WAIT_1, 3 BACKOFF_WAIT_2, 4 BACKOFF_RUN, 5 BACKOFF_SUSPEND, 6 BACKOFF_WAIT_FOR_OWN. NAV states (84-87): 0 NAV_IDLE, 1 NAV_WAIT_FOR_DURATION, 2 NAV_CHECK_RA, 3 NAV_UPDATE.
- longest_ack_time = 44 us (89).
- is_pspoll (137), is_rts needs signal_len==20 (138).
- ackcts_time = preamble_sig_time + ofdm_symbol_time*ackcts_n_sym (140), n_sym from n_sym_len14_pkt at the RECEIVED rate (159-164).
- nav_for_mac = nav_enable? nav : 0 (141). DIFS = difs_enable? sifs + 2*slot : 0 (143-144). ch_idle_final = ch_idle && nav_for_mac==0 (146). backoff_done = state==WAIT_FOR_OWN (147).
- EIFS/DIFS choice flag = (last_rx_fail && ~rx_len_14_or_32) || last_tx_fail (154). Comment 114 cites 802.11-2020 p1682: single MPDU with length 14 or 32 -> EIFS = DIFS.
- NAV process 167-248: nav_reset -> 0 (181-183); nav_set -> max(nav_new, nav) (185); else decrement per tsf_pulse_1M (187). Units us.
- Header strobe resets NAV FSM (192-200): valid -> WAIT_FOR_DURATION else IDLE. Comment: in case openofdm_rx never gives fcs strobe.
- RTS NAV reset timeout: counts us while is_rts_received (203), nav_reset when count > top (204). top = 2*sifs + ackcts_time + phy_rx_start_delay + 2*slot (237).
- WAIT_FOR_DURATION -> CHECK_RA when FC_DI_valid && duration[15]==0 (214). CHECK_RA -> UPDATE when addr1_valid && addr1 != self (222), comment cites 802.11-2012 9.3.2.4. UPDATE: nav_set <= fcs_valid, exits to IDLE on fcs_valid (226-227). nav_new = pspoll? ackcts_time+sifs : duration[14:0] (228-232).
- LFSR (251-257): reset 0x1020f0cb (253), shift on take_new_random_number, feedback XNOR of bits 31, 21, 1, 0 (256).
- num_slot_random (259-299): cw_exp bits of random_number, some XORed with random_seed {ddc_q[2], ddc_i[0]}. cw_exp 0 -> 0. cw_exp>10 default 3 bits.
- reset also on reset_backoff (304).
- 326 last_rx_fail <= fcs_in_strobe? ~fcs_valid : hold, & eifs_trigger_by_last_rx_fail. 327 rx_len_14_or_32 at fcs strobe. 328 last_tx_fail <= tx_try_complete? tx_status[79:16]==0 : hold, & eifs_trigger_by_last_tx_fail.
- 334 backoff = num_slot_random*slot_time - backoff_advance. 335 eifs_time = eifs_enable? sifs+difs+44 : sifs+2*slot. 337-338 eifs_used/difs_used minus difs_advance (0 stays 0).
- IDLE 340-370: idle: high_trigger|quit_retrans -> WAIT_1 (wait EIFS or DIFS). retrans_trigger -> WAIT_2. busy + any trigger -> CH_BUSY.
- CH_BUSY 372-389: idle -> WAIT_2 with EIFS/DIFS.
- WAIT_1 391-405: count down per us. idle & 0 -> WAIT_FOR_OWN. busy -> CH_BUSY. No random backoff.
- WAIT_2 407-438: new random at timer==2 && pulse (410-411). idle: quit_retrans -> WAIT_1. timer 0 -> RUN, backoff_timer = random? product : 0 (423), logs cw_exp and num_slot. busy -> CH_BUSY.
- RUN 440-473: idle: count down. quit -> WAIT_1 with min(backoff, EIFS/DIFS). 0 -> WAIT_FOR_OWN. busy: 0 -> CH_BUSY, else SUSPEND.
- SUSPEND 475-502: idle: quit -> WAIT_1, else RUN. busy: quit -> CH_BUSY (clears logs), else stay.
- WAIT_FOR_OWN 504-516: on tx_bb_is_ongoing: ack_tx_flag -> CH_BUSY, else IDLE.
- 329-332: cw_exp_log and num_slot_random_log delayed 2 cycles for output.

## cw_exp.v (92)

- cw_combined = slv_reg19. Queue idx 0: [3:0] min, [7:4] max. 1: [11:8], [15:12]. 2: [19:16], [23:20]. 3: [27:24], [31:28] (34-57).
- cw_exp <= cw_min on reset, cw_update (queue index changed, 1 cycle later, 84-89), tx_try_complete, quit_retrans (63-66). +1 on retrans_trigger while < cw_max (68-69).
- xpu.v 323: cw_exp_used = cw_en (~slv_reg6[28])? cw_exp_dynamic : slv_reg6[19:16].

## n_sym_len14_pkt.v (77)

- Data symbols of a 14-byte frame per rate (17-74 in file; table lines 22-73): 6M 6, 9M 4, 12M 3, 18M 2, 24M 2, 36/48/54M 1; HT MCS0 6, MCS1 3, MCS2 2, MCS3 2, MCS4-7 1; default 6.
- Used in csma_ca with the received rate. tx_control's instances are commented out (184-198) and ackcts_time is fixed at 6 symbols (262).

## phy_rx_parse.v (326)

- Reset: rstn & ~slv_reg0[3] & ~pkt_header_valid_strobe (xpu.v:649). Any header strobe, valid or not, clears all fields.
- Parses by ofdm_byte_index = byte_count of openofdm_rx, on byte_in_strobe (99).
- FC_DI bytes 0-3, valid at index 3 (102-114), cleared at 4 (119).
- addr1 (rx_addr) 4-9, valid at 9 (135), cleared at 10 (141). addr2 (tx_addr) 10-15, valid 15 (157).
- BAR (type 01 subtype 1000, 162): ctrl 16-17 valid 17, ssc 18-19 valid 19, cleared 20.
- BA (type 01 subtype 1001, 189): ssn[3:0] = byte18[7:4], ssn[11:4] = byte 19 (192-197), bitmap 20-27 (201-224). tx_addr_valid cleared at 18 (193).
- Else: addr3 16-21 valid 21 (234-253), SC 22-23 valid 23 (256-263). If FC_DI[9:8]==11: addr4 24-29 (267-287), QoS at 30 (290-297). Else QoS at 24 (307-314): tid = byte[3:0], ack policy = byte[6:5]. Parsed for every frame type, gated by is_qosdata in tx_control.
- byte_count restarts at 0 for L-SIG (3 bytes), HT-SIG (6), each delimiter (4), so these bytes also enter the parser until the header strobe resets it. During HT-SIG and delimiters, FC_DI_valid pulses with non-MAC content. Header strobe of the delimiter coincides with that pulse.

## pkt_filter_ctl.v (483)

- filter_cfg bits (76-89, mac80211 FIF_*): [1] ALLMULTI, [2] FCSFAIL (not supported), [3] PLCPFAIL (not supported), [4] BCN_PRBRESP_PROMISC, [5] CONTROL, [6] OTHER_BSS, [7] PSPOLL, [8] PROBE_REQ, [9] UNICAST_FOR_US, [10] BROADCAST_ALL_ONE, [11] BROADCAST_ALL_ZERO, [12] MY_BEACON, [13] MONITOR_ALL. Comment 20: no BSSID filter supported "for now" (but bssid compare exists).
- States 91-96: 0 FILTER_IDLE, 1 WAIT_FOR_ADDR1, 2 WAIT_FOR_ADDR2, 3 WAIT_FOR_ADDR3, 4 FILTER_ACTION, 5 ABNORMAL_STATE.
- high_priority_discard_flag = OR(mask[i] & discard_reg[i]) (110-118). block_tmp = no allow bit set (120-136). block_rx_dma_to_ps = ~MONITOR_ALL & (block_tmp | discard_flag) (138).
- IDLE (155-178): valid cleared. On sig_valid & ~ht_unsupport: clear allow/discard; 14 <= len <= max_signal_len_th (slv_reg5[31:16]) -> ADDR1 else ABNORMAL (162).
- ADDR1 (180-220): on addr1_valid: bssid=addr1 if FC_tofrom_ds=={to,from}=10. ctrl wrapper or ACK -> ACTION. len>=20 -> ADDR2 else ABNORMAL.
- ADDR2 (222-262): on addr2_valid: bssid=addr2 if 01. RTS, PS-Poll, CF-End, CF-End+Ack, BAR, BA -> ACTION. len>=26 -> ADDR3 else ABNORMAL.
- ADDR3 (264-292): on addr3_valid -> ACTION, bssid=addr3 if 00.
- ACTION (294-418): valid<=1. Per flag allow or discard (see lines 304-411). Multicast = addr1[23:0]==0x5E0001 or addr1[15:0]==0x3333 (304). -> IDLE.
- ABNORMAL (420-430): valid 1, allow 0, discard 0x1FF.
- block_rx_dma_to_ps_valid is a one-cycle pulse (set in ACTION/ABNORMAL, cleared in IDLE 157). block_rx_dma_to_ps holds until next sig_valid in IDLE.
- No timeout: if a packet stops before addr1/addr2/addr3 valid, the filter stays waiting, and the next sig_valid is ignored (only IDLE reacts).
- Lines 434-481 are inside `ifdef RTLXXXXXXXXX: dead code. Receiver chapter devguide impact row cites pkt_filter_ctl.v:440 (dead) for "strobe resets the packet filter". WRONG.

## rssi path

- rssi.v: iq_abs_avg -> iq_rssi_to_db -> fifo_sample_delay of gpio_status. rssi_half_db = rssi_half_db_offset + iq_rssi_half_db - {gain[6:0],0} (103), updated on gpio_status_delay_valid (100-104). rssi_half_db_lock_by_sig_valid and gpio_status_lock_by_sig_valid latched on ANY pkt_header_valid_strobe (125-129); gpio lock uses undelayed gpio_status (128). fifo delay reset = slv_reg7[31] stretched over 4 cycles (84, 110-123).
- dc_rm.v: 128-sample moving average subtracted (29-30, 43 LOG2_AVG_LEN 7).
- iq_abs_avg.v: abs (35-36), 32-sample moving average (65, LOG2 5), iq_rssi = (avg|I| + avg|Q|) >> 1 (39).
- iq_rssi_to_db.v: 4-state FSM (25-28), one result per 4 cycles; piecewise quadratic (p1 x^2 + p2 x + p3) >> shift, 5 segments with x thresholds 155, 516, 1733, 5790 (89-118). Output 9-bit signed, 0.5 dB steps (18). Comment 23-24: 8 clocks per sample assumed, shrunk for 100 MHz. Coefficients from test_iq_rssi_interp.m (115), not in openwifi-hw.
- mv_avg_dual_ch.v: xpm_fifo_sync, write detected from wr_data_count rise (file line 45), valid one cycle later (46). average = running_total >> LOG2 (47-48). Running sum starts subtracting after FIFO full (rd_en_start, 109-113).
- fifo_sample_delay.v: delays data by delay_ctl strobes (87), out valid = rd_en_start & in valid (35). Depth 2^7 = 128.
- mv_avg.v: not instantiated anywhere (all instances commented out in iq_abs_avg.v 78-95, dc_rm.v 56-73).

## tx_on_detection.v (162)

- tx_core_is_ongoing = reg | phy_tx_start (61); reg set at phy_tx_start, cleared at phy_tx_done (113-116).
- tx_bb_is_ongoing_internal: after phy_tx_started looks for tx_iq_fifo_empty 1->0 (set), after phy_tx_done looks for 0->1 (clear) (118-126).
- tx_bb_is_ongoing = internal OR 4 delayed copies (64), comment 63: so tx_control decides before tx end; pulse_tx_bb_end inside it.
- pulse_tx_bb_start (65), pulse_tx_bb_end (66).
- tx_rf_is_ongoing: up at bb_rf_delay*10 cycles after bb start, down at (bb_rf_delay+rf_end_ext)*10 after bb end (140-151). Counter restarts at each pulse (140-141), saturates at ext+1 (145).
- tx_chain_on: up at bb_start_tx_chain_on_delay*10 after start, down at bb_end_tx_chain_off_delay*10 after end (154-157).
- Units 0.1 us via COUNT_SCALE (99-104).

## spi.v (140)

- Includes spi_command.v (2). CLK_DIV = ceil(NUM_CLK_PER_US/100) = 1 at 100 MHz (3): SPI clock = clk/(2*clk_div) = 50 MHz.
- spi0_csn from PS synchronized with xpm_cdc_array_single, 4 FFs (25-37).
- Muxes FPGA SPI onto the AD9361 SPI when spif_csn==0, else passes PS SPI (62-64).
- States DISABLED 0, IDLE 1, ACTIVE 3 (40-42). 24-bit words SPI_HIGH, SPI_LOW (44-46).
- IDLE: spi_disable -> request LOW. tx_chain_on falling -> HIGH, rising -> LOW (89-95). Sends only when PS csn inactive (97); HIGH only if tx_chain_on low (98). Comments 81, 89: HIGH = TX LO off/RF port B; LOW = TX LO on/port A.
- ACTIVE: 24 bits, LSB first (data[data_counter]) (110-121). After: disabled & LOW -> DISABLED (127-128).
- Reset state IDLE (68).

## time_slice_gen.v (116)

- 4 slices. count_total/start/end of the slice named in [21:20] of slv_reg20/21/22 are captured on slv_reg_wren_signal, i.e. after ANY AXI write (88-101).
- Reset does not clear the stored counts (62-75), clears counters, sets slice_en to 1 (77-85).
- counterN counts us (tsf_pulse_1M), wraps at count_total (104-107). slice_enN = start <= counter <= end (109-112). cycle_start0 = counter0==count_total0 (58).
- All zero -> slice always enabled.

## Build

- Tracked files: 21 in ip/xpu/src (incl. unused mv_avg.v), xpu.tcl, unit_test/{fifo_sample_delay, mv_avg}. No .gitignore in openwifi-hw. Generated (untracked): src/xpu_pre_def.v, clock_speed.v, board_def.v, openwifi_hw_git_rev.v, spi_command.v, and in the board flow also fpga_scale.v, has_side_ch_flag.v.
- xpu.tcl (830 lines): header says Vivado 2017.4.1 generated 2025 (4-9). flow year from running Vivado (24). args: 1 BOARD_NAME default zed_fmcs2 (39-43), 2 NUM_CLK_PER_US default 100 (44-48), 3-7 -> `define XPU_<ARG> (57-89). Appends (mode "a") to src/xpu_pre_def.v (57), last line `define <BOARD_NAME> (88). Sources ../parse_board_name.tcl (49).
- 98-103: writes src/clock_speed.v (only NUM_CLK_PER_US), copies ../board_def.v. 105-110 git rev. 112-124 spi_command.v, grounded_rf_port 0 -> SPI_HIGH 0x088A01, SPI_LOW 0x008A01 (port control alternative 0xC22001/0xC02001).
- create_project with part_string (around 196). xpm_libraries XPM_CDC XPM_MEMORY (235). File list 248-269 (20 files, no mv_avg.v). top xpu (286), sim top xpu (328). No testbench of xpu. synth/impl flows "Vivado Synthesis <year>".
- ip/create_vivado_proj.sh: sources Vivado 2022.2 settings (44), passes args unquoted (77). Does not delete xpu_pre_def.v, so standalone runs accumulate defines.
- Board flow: boards/create_ip_repo.sh writes ip_config/xpu_pre_def.v: `define <board> (48) and `define XPU_<DEF> for args after "xpu" (52-73). ip_repo_gen.tcl: NUM_CLK_PER_US 100 (46), SMALL_FPGA in clock_speed.v when fpga_size_flag 0 (49-51), spi_command.v (55-66), copies files into ip/xpu/src (82-88), package_ip_complex.tcl (92) sources xpu.tcl with argv [BOARD_NAME] (package_ip_complex.tcl:16-18) -> xpu.tcl overwrites clock_speed.v (no SMALL_FPGA; xpu does not use it) and appends to xpu_pre_def.v. Packaged as user.org:user:xpu (package_ip_complex.tcl:24).
- Macros used in xpu RTL: XPU_ENABLE_DBG (debug attrs), XPU_DISCONNECT_LED (394), RTLXXXXXXXXX (dead block). NUM_CLK_PER_US, COUNT_SCALE, COUNT_TOP_1M, SPI_HIGH/LOW, OPENWIFI_HW_GIT_REV.
- unit_test: fifo_sample_delay_tb (delay_ctl 4, NUM_SAMPLE 1000, SPEED_100M, one strobe per 5 cycles), mv_avg_tb (tests unused mv_avg and mv_avg_dual_ch LOG2 4, reads test_vec/data_in.txt 2000 lines, Matlab test_data_in_out.m). Both .tcl hard-code xczu9eg-ffvb1156-2-e and "Vivado Synthesis 2018" flows.

## Board wiring (system.bd, parsed with Python)

- ip/openwifi_ip.tcl is OUT OF DATE (connects xpu_0/high_tx_allowed0..3, which xpu.v lacks). Use boards/*/src/system.bd.
- 105 ports of xpu.v, 21 of them AXI/clock/reset. All 12 boards connect the same 81 functional ports + s00_axi + aclk + aresetn. LEDs differ: zed_fmcs2, zcu102_fmcs2: demod_is_ongoing_led -> led3. adrv9361z7035: cycle_start0_led -> led0, phy_tx_started_led -> led1, sig_valid_led -> led2. Others: no LED connected.
- Base: SEG_xpu_0_reg0 0x83C40000, 64K on all Zynq-7000 boards; 0xA0070000 on zcu102_fmcs2. axi_interconnect_1/M06_AXI.
- Clock s00_axi_aclk on the openwifi_ip clock net (same as openofdm_rx). ps_clk = sys_ps7/FCLK_CLK0 (zed), sys_ps8/pl_clk0 (zcu102), also the CPU interconnect clock. spi0_sclk/mosi/csn from sys_ps7 SPI0 (zed) or sys_ps8 emio_spi0 (zcu102); spi_* outputs to openwifi_ip/spi0_clk_o, spi0_sdo_o, spi0_csn_0_o (zed).
- gpio_status <- rx_intf_0/gpio_status_bb = {~agc_lock avg, agc_gain avg[6:0]} (rx_intf/src/gpio_status_rf_to_bb.v:40).
- ddc_i/ddc_q <- xlslice_0/1 of rx_intf sample0; ddc_iq_valid <- rx_intf_0/sample_strobe.
- Inputs from openofdm_rx: byte_count, byte_out->byte_in, byte_out_strobe->byte_in_strobe, demod_is_ongoing, fcs_ok, fcs_out_strobe->fcs_in_strobe, ht_aggr->rx_ht_aggr, ht_aggr_last->rx_ht_aggr_last, ht_unsupport, n_bit_in_last_sym, n_ofdm_sym, phy_len_valid, pkt_header_valid, pkt_header_valid_strobe, pkt_len, pkt_rate.
- From openofdm_tx: phy_tx_done, phy_tx_started. From tx_intf: phy_tx_start, bram_addr_to_xpu->bram_addr, cts_toself_bb/rf_is_ongoing, douta, high_trigger, quit_retrans, reset_backoff, tx_iq_fifo_empty, tx_pkt_need_ack, tx_pkt_retrans_limit, tx_queue_idx_to_xpu->tx_queue_idx, use_ht_aggr->tx_ht_aggr.
- To tx_intf: ack_tx_flag, addra->addra_from_xpu, backoff_done, band, channel, cw, dina->dina_from_xpu, mac_addr, num_slot_random, retrans_in_progress, slice_en, start_retrans, start_tx_ack, tsf_pulse_1M, tsf_runtime_val, tx_bb_is_ongoing, tx_control_state_idle, tx_status, tx_try_complete, wea->wea_from_xpu.
- To rx_intf: block_rx_dma_to_ps(+valid), gpio_status_lock_by_sig_valid, mute_adc_out_to_bb, rssi_half_db_lock_by_sig_valid, tsf_pulse_1M, tsf_runtime_val.
- To openofdm_rx: rssi_half_db, channel -> Fc_in_MHz.
- To side_ch: FC_DI(+valid), addr1/2/3(+valid), block_rx_dma_to_ps(+valid), ch_idle_final, pkt_for_me, retrans_in_progress, rssi_half_db, tsf_runtime_val, tx_bb_is_ongoing, tx_control_state, tx_rf_is_ongoing.
- channel = slv_reg4[15:0] = actual RX LO in MHz (driver sdr.c:265), feeds openofdm_rx Fc_in_MHz and tx_intf.

## Driver (openwifi c721b67)

- hw_def.h:316-350 register macros: 0 MULTI_RST, 1 SRC_SEL, 2 TSF_LOAD_VAL_LOW, 3 TSF_LOAD_VAL_HIGH, 4 BAND_CHANNEL, 5 DIFS_ADVANCE, 6 FORCE_IDLE_MISC, 7 RSSI_DB_CFG, 8 LBT_TH, 9 CSMA_DEBUG, 10 BB_RF_DELAY, 11 ACK_CTL_MAX_NUM_RETRANS, 12 AMPDU_ACTION, 13 SPI_DISABLE, 16 RECV_ACK_COUNT_TOP0, 17 RECV_ACK_COUNT_TOP1, 18 SEND_ACK_WAIT_TOP, 19 CSMA_CFG, 20-22 SLICE_COUNT_TOTAL/START/END, 26 CTS_TO_RTS_CONFIG, 27 FILTER_FLAG, 28-29 BSSID_FILTER_LOW/HIGH, 30-31 MAC_ADDR_LOW/HIGH, 58-59 TSF_RUNTIME_VAL_LOW/HIGH, 62 MAC_ADDR_READ_BACK, 63 FPGA_GIT_REV. 57 has no macro. compatible "sdr,xpu" (hw_def.h:314, xpu.c:269).
- hw_def.h:25-32 band enum: 0 900M, 1 2_4GHZ, 2 3_65GHZ, 3 5_0GHZ, 4 5_8GHZ, 5 5_9GHZ, 6 60GHZ. xpu.v only tests band==1.
- hw_def.h:260 OPENWIFI_MAX_SIGNAL_LEN_TH 1700. hw_def.h:308-312 UNICAST_FOR_US..MONITOR_ALL bits 9-13.
- xpu.c TSF load 170-174: low, high|0x80000000, high&~0x80000000 -> load at the falling edge.
- xpu.c MAC addr 256-258: low = bytes 0-3, high = bytes 4-5.
- hw_init 278-404: reg0 0 x8, 0xFFFFFFFF x32, 0 x8 (285-290); reg26 = 0xB<<16 (330); reg10 = (16<<24)|(0<<16)|(26<<8)|9 (339), comment 338 CMW measurement LO and port timing; slices all queues total 16 start 0 end 16 (342-346); reg0 1<<7 then 0 (349-350); reg7 = 0x80000000|(150<<16)|39 then without bit 31 (372-375); reg8 = 174 (378-379); reg6 = (1<<26)|75 (383); reg9 = 0 (386); reg18 = 51|51<<16 (392); reg16/17 = (1<<31)|(565<<16)|13 (393-394); reg5 = (1700<<16)|2 (400).
- sdr.c: 235-238 SPI disable around TX quad calibration. 254-257 LBT th after tuning: auto -62 dBm via rssi_dbm_to_rssi_half_db, or drv_xpu reg 0. 265 reg4 = (use_short_slot<<24)|(band<<16)|actual_rx_lo. 1649 hw_init in openwifi_start, 1651 MAC addr, 1723 TSF load 0, 1730 SPI disable 0 (enable FPGA SPI), 1756 SPI disable 1 (stop). 1805-1815 get/set TSF. 1988-1989 BSSID. 2008-2014 short slot. 2052-2075 CW per queue: exp = log2(cw+1), queue n at bits [8n+7:8n]. 2094-2116 filter flags: FIF_ALLMULTI always, UNICAST|BCAST1|BCAST0, MONITOR_ALL when [7:4] all set or rx_monitor_all, MY_BEACON unless BCN_PRBRESP_PROMISC, PSPOLL always, | HIGH_PRIORITY_DISCARD_FLAG.
- sdr.h:164 HIGH_PRIORITY_DISCARD_FLAG = (~0x040)<<16 -> slv_reg27[24:16] = 0x1BF (no forced drop of OTHER_BSS).
- sdrctl: category "xpu" -> xpu_api->reg_write(addr) (sdrctl_intf.c:298-299), read 406-407; "drv_xpu" reg 0 = LBT threshold in -dBm, 0 = auto (sdrctl_intf.c:353-363). cmd.c:67, 73 (set), 133, 139 (get).

## tx_control.v (646), read in full

- States 92-98: 0 IDLE, 1 PREP_ACK, 2 SEND_DFL_ACK, 3 SEND_BLK_ACK, 4 RECV_ACK_WAIT_TX_BB_DONE, 5 RECV_ACK_WAIT_SIG_VALID, 6 RECV_ACK.
- 163 tx_control_state_idle = IDLE && ~retrans_started. 165 retrans_limit = max_num_retrans[3]? [2:0] : tx_pkt_retrans_limit.
- 167-174 frame type tests. is_management excludes subtype 1110 (169). is_blockackresp needs len 32, is_rts len 20, is_ack len 14.
- 176 ack_cts_is_ongoing = PREP_ACK|SEND_DFL_ACK|SEND_BLK_ACK. 177-179 ackcts parity, len 14, BA len 32.
- 259 ackcts_rate = cts_torts_rate[3:0] (slv_reg26[19:16]); [20] unused (commented 257). 262 ackcts_time = preamble_sig + 6*ofdm_sym = 44 us. 264 duration_standard = duration_received - ackcts_time - sifs_time.
- 266 tx_status = {blk_ack_bitmap_lock[63:0], blk_ack_resp_ssn_lock[11:0], num_retrans_lock[3:0]}.
- 271 send_ack_wait_top_scale = (W - r)*COUNT_SCALE, registered every cycle. 272-273 other scales.
- 275-276 blk_ack_bitmap_mem cleared on rising edge of ampdu_rx_start (slv_reg12[0]).
- IDLE 279-401 priorities: (309) aggr_last & fcs_valid & qosdata & for me & tid match -> PREP_ACK (BA), lock 321. (325) aggr_last & fcs strobe & fail -> PREP_ACK only if rx_ht_aggr_flag. (336) fcs_valid & ackable & for me: aggr & tid -> record bitmap only (339-348); else lock (350), PREP_ACK unless ack_tx_disable (351). (356) phy_tx_done & ~cts_toself_bb -> need ack? RECV_ACK_WAIT_TX_BB_DONE (addra 2) : complete. (376) quit_retrans. (386) backoff_done & retrans_in_progress & ~retrans_started -> start_retrans pulse.
- Ackable (336): (data & ~qos) | (qos & ~^ack_policy, i.e. policy 00 or 11) | mgmt | BAR | PS-Poll | (RTS & ~cts_torts_disable).
- BA paths (309, 325) do NOT check ack_tx_disable.
- PREP_ACK 403-459: tx_core_is_ongoing -> drop, IDLE (404-407). ack_tx_flag 1 (409). BA if aggr_last_flag or BAR (420): duration = duration_extra (421), bitmap copy one bit per cycle bitmap_count 0..63 (426-437), clears 32 entries 64 ahead. Else CTS (1100) for RTS, ACK (1101) (442), duration = extra + max(0, standard) for (data|mgmt) with more_frag, or RTS (448-449), else extra (451). Counter 455, exit 456 to SEND_BLK_ACK if aggr_last_flag|BAR else SEND_DFL_ACK, start_tx_ack 457.
- Timing: F = cycle with fcs_in_strobe. F+1 PREP_ACK count 0. F+1+N count==N. F+2+N start_tx_ack=1, state 2 or 3. N = 10*(W - r) at 100 MHz. r taken from n_bit_in_last_sym during F-1.
- BA bitmap needs N >= 63 -> W - r >= 7 -> W >= 32 (r <= 25).
- SEND_DFL_ACK 461-476: start_tx_ack 0, IDLE on phy_tx_done. dina by bram_addr: 0 -> {32'h0, 14'd0, parity, len 14, 1'b0, rate} (469), 2 -> {RA[31:0], duration, 8'd0, subtype, type, 2'd0} (472), 3 -> {48'h0, RA[47:32]} (474). Word 1 not written.
- SEND_BLK_ACK 478-498: len 32 (484), word 3 {self mac, RA[47:32]} (488), word 4 {bitmap[31:0], ssn, tid, 4'd0, 7'd0, 4'b0010, 1'd0} (491/493): tid lands in [19:16] = fragment number subfield, BA control TID_INFO [15:12] = 0. word 5 {32'h0, bitmap[63:32]} (496). Clears aggr flags on phy_tx_done (481-482).
- RECV_ACK_WAIT_TX_BB_DONE 500-531: tx_dpram_op_counter; non-aggr: at counter 2 wea=1, dina = douta with bit 11 set (507-509): retry bit of FC in BRAM word 2. -> WAIT_SIG_VALID on pulse_tx_bb_end (524-525).
- RECV_ACK_WAIT_SIG_VALID 533-583: count from 0; sig_valid & len 14|32 before top -> RECV_ACK, recv_ack_timeout_top = 6*4us*100 + adj*10 for 14, 12*4us*100 + adj*10 for 32 (552-555). count==top -> IDLE, retry (num_retrans+1, retrans_trigger) or give up if num_retrans==limit or limit==0 (556-573).
- RECV_ACK 585-640: count; success if count<top & (((fcs_valid_disable | fcs_in_strobe) & is_ack) | (fcs_valid & is_blockackresp)) & addr1==self (597). ACK accepted on FCS strobe even if fcs_ok=0 when bit31=1. BA needs fcs_ok. Lock bitmap/ssn (602-608), ACK: bitmap_lock=1. Timeout 612-629.
- tx_try_complete, start_retrans, retrans_trigger are one-cycle pulses (cleared in IDLE 286-290).
