# Writing and chapter structure

Use the chapter contract below to decide where a fact belongs. Keep procedures in the [openwifi wiki](https://thomas-montano.github.io/OpenWifi-Wiki/).

## Complete, not verbose

The manual holds every fact a developer needs, and nothing that slows down finding it. Both halves are requirements.

- **Complete:** A reader never needs the RTL to answer a question about the ports, registers, states, timing, number formats, budgets, or build scripts of a core, or about what a change to it must keep. Where the manual cannot answer, an open question says so. Read the source in full so that gaps are found, not guessed.
- **Not verbose:** State each fact once, in the shortest form that is still exact. A table row beats a sentence, and a sentence beats a paragraph. Cut sentences that add no fact, background the reader cannot act on, and any account of how the manual was written. Leave out repository history unless it affects a current build, simulation, interface, or debug procedure. Do not restate the 802.11 standard. Cite the clause and explain what the hardware does.
- **Live code only:** Describe the code that runs in an openwifi build at the pinned commits. Dead code gets no description. Dead code is commented-out code, a preprocessor branch that no build enables, a file outside the project source list or never elaborated, a file that the board flow copies but the core does not include, an internal signal without a load, a macro that no file tests, and driver code that no call reaches, such as a `switch` case for a mode the driver never passes or a block under `#if 0`. A port, register, or top-level parameter without an effect is visible from outside the core, so it keeps its row or entry, with one short statement that it has no effect. A register bit without an effect gets no row, because every register map says that unlisted bits have no effect. RTL that works but that the driver does not use, such as a start mode that only `sdrctl` selects, is live code.
- **Layered:** The quick reference answers the common questions. A summary table at the start of a section answers most of the rest, and the detail follows it. Put each fact where readers will look for it, and point to it with `\cref` from everywhere else. A fact that holds for every core goes into the [shared chapter](#shared-chapter). Only the quick reference repeats values, on purpose.

## Reference or procedure

1. **What makes it wrong?** If a change to the RTL, the build scripts, or the driver at the pinned commits would make it wrong, it belongs in the manual. If a change to the tools, the boards, the deployment flow, or the way people work would make it wrong, it belongs in the wiki.
2. **Is it looked up or followed?** A reader looks up reference and follows a procedure step by step. Reference belongs in the manual and procedures belong in the wiki. A sequence is reference when its order is itself a fact about the core, such as the initialization sequence or the edit points of a new register.

### Wiki content

- Step-by-step procedures: set up a build host, build and deploy a bitstream, run a first simulation, use the Vivado GUI or the waveform viewer, insert an ILA, tune a link, debug a failure on a board, measure the ACK timing on the air.
- Board setup, SD images, the Linux side, and `sdrctl` or `side_ch_ctl` sessions.
- The system overview for a new contributor: what each core does and how the cores connect. The overview of a manual chapter gives the exact board-level connection of every port instead.
- Troubleshooting organized by symptom.

### Where the two meet

- A command line in the manual shows how a script that the repository ships is called, or the syntax of one register access. A few lines that make one call are a fact about the script. Steps that the reader runs in order are a procedure, which belongs in the wiki.
- The manual links to a wiki page with `\wiki` instead of repeating its steps. The wiki links to the manual for the tables a procedure uses and copies only what the reader needs to finish the task.
- When you remove a procedure from the manual, keep every fact in it. Move each fact to the section where readers look for it, with its citation, and report what you removed so that it can be ported to the wiki. For example, the limits and the correction rule of the `xpu` response delay are in its timing section, while the measurement on the air is in the wiki and in the openwifi application note.
- Do not add a procedure to the manual, even a short one. Put the facts it needs in a reference table and stop there.

## Checking sources

- The `master` branch of `open-sdr/openofdm` is the 2017 USRP N210 design. It is not the IP. Never document it. Files of that design remain in the `dot11zynq` branch, such as `docs/`, `verilog/Makefile`, `verilog/Xilinx/12.2/`, and the ISE core files in `verilog/coregen/`. Exclude those files too.

The openwifi wiki is not a source of truth for the RTL. Cite it with `\wiki` only for facts the code cannot hold, such as the Viterbi evaluation license timeout. Write "The openwifi wiki reports ..." so readers can tell the claim was not checked against the code.

Use `\std` for the subclause, table, or figure that defines a field, code, or rule implemented by the hardware. Explain where the RTL differs. The standard defines the expected behavior. The RTL establishes the implementation.

## Chapter contract

Every core chapter has these parts, in this order. Change the outline only where the core gives a reason, and say so in the report.

1. **Quick reference:** Use the [quick reference format](#quick-reference-format) in `quickref.tex`.
2. **Overview:** Function, supported modes, limitations, pitfalls (one table, each row verified against the implementation or identified as an open question, and pointing to its detail), and position in the openwifi chain with the board-level connection of every port.
3. **Interfaces:** Clocking and reset (every clock, every clock domain crossing, every reset source and what it clears), port tables (name, direction, width, clock, reset value, description, without the AXI4-Lite ports of the shared chapter), parameters, macros, strobe and valid conventions, how a packet or transaction ends as seen on the ports, and the change impact on neighboring cores (one table: for each output, which consumers depend on it and what they assume).
4. **Register map:** A summary table, then for each register its offset, access, reset value, every bit field, the RTL signal each field drives, and when the driver writes it, and the values it uses. Include an example of register access only where the one in the shared chapter does not apply, as for a driver category of `sdrctl`, for `side_ch_ctl`, or for a field the driver rewrites. Tables that interpret values read on a board, where a register needs one. The initialization sequence of the driver. At the end, the free slots, writable and read-only, and what a new field of this core must respect. The edit points are in the shared chapter.
5. **Architecture:** A table of number formats, the RTL conventions of the core (naming, reset style, stream handshake, debug attributes), one subsection per processing stage in signal-flow order, every documented state machine as a diagram and a state table, and the constraints a new or changed stage must keep. Every stage uses the same fields in this order: Purpose, Algorithm, Inputs, Outputs, Fixed point, Latency, Throughput, Configuration, Source. Throughput is the number of clock cycles the stage needs per input sample or item, compared with the number available (5 cycles per sample at 100 MHz and 20 Msps).
6. **Timing:** Waveforms and milestone tables for the normal case and for every failure path, the latency of each block, the end-to-end latency, and the budgets the system sets. A budget states the deadline, who sets it, how much the core uses, and the margin. An example is the time from the end of a frame on the air to the FCS result, which `xpu` needs to send an ACK within SIFS. Where a value is calibrated on the air, the facts the calibration relies on: target, correction rule, limits, and where the driver keeps the value.
7. **Build and simulation:** Source tree, the generated files and script arguments that only this core has, sub-IP for each device family, the critical path and what uses the most resources, testbenches and their fixed settings, test vectors, simulation settings and scripts, expected output, and dump files. The project script, the packaging into the bitstream, and the table of resource use and timing slack are in the shared chapter.

### Shared chapter

`chapters/common/chapter.tex`, "Common to all cores", comes before the core chapters. It holds the addresses and clocks, the AXI4-Lite ports and rules, the register access from Linux, the lines to edit for a new register, the strobe and FIFO conventions, the helper modules, the build flow, and the table of resource use and timing slack (with the Vivado version it came from).

- Put a fact there when it holds for every core, or when one table with a row or column for each core replaces the same passage in several chapters. A core chapter states only what differs and links to the shared section.
- Check a shared statement in the sources of every core. Name an exception in the statement, or keep the fact in the core chapters.
- Give each row of a line table one meaning, so that all its cells cite the same code.
- Keep what only one core has in the chapter of that core, such as the two extra files that `xpu.tcl` writes.

There is no developer guide section. Its reference content is spread over the parts above, and its procedures belong in the wiki.

The appendices are shared by all chapters: glossary, open questions, and revision history.

Report missing parts of an existing chapter unless the task includes filling those gaps.

## Quick reference format

Use `quickreference` from `main.tex`. Its arguments are the escaped core name and the name of the connection diagram file without `.tex`. The four table environments below take body rows only. Keep the diagram, key facts, and ports on the first page. The register summary and source files share the second page.

- **Connection diagram:** Use the same TikZ figure in the quick reference and the overview. The `core connections` style puts the featured core in green, other openwifi cores in blue, and external components in dashed boxes. Put the driver above the core. Label each arrow and use the same terms at both ends. Identify repeated blocks by role. Internal datapaths belong in Architecture.
- **Key facts:** Start `quickfacts` with Function and the rows specific to the core, such as modes or data formats. Finish with Timing, Pitfalls, `Clocks, resets`, Registers, Sub-IP, and Source. Link to the timing details, pitfalls, reset description, and register map. Include the AXI address width, implemented slots, access ranges, compatible string, and board base addresses.
- **Ports:** Group `quickports` rows by function or peer. List inputs before outputs and identify each stream as master or slave. Give widths where they explain data packing. Keep the AXI4-Lite bus last.
- **Registers:** Pass the driver citations and any conditions on the values to `quickregisters`. List implemented registers in offset order, one per row. Put read and write side effects in Access. Give hexadecimal driver words eight digits. List unimplemented slots in the last row.
- **Source files:** Start `quicksources` with the top level and AXI register file. Follow with the processing modules, project files, and any testbenches. Finish with the driver and tools. Link files at the pinned revisions with `\srcf`, `\hwfile`, or `\drvfile`.

## Writing rules

These rules apply to everything under `chapters/` and `figures/`, to the comments in `main.tex`, to commit messages, and to project guidance. Never change a technical claim or remove a fact as part of a style edit.

The wiki shares the hard rules, sentence guidance, and terms. Its voice and markup differ. Flag changes to shared rules in the report so the wiki can follow.

### Hard rules

- **No em dashes:** Do not use `---` or `—`, and do not use an en dash as a pause. Use a comma, a pair of commas, or a new sentence. En dashes (`--`) are fine for ranges in tables, such as `0x18--0x40`.
- **No semicolons in prose:** Split the sentence, or use a list. Semicolons in code and listings are fine.
- **No forced line breaks in prose:** One paragraph, list item, or table row is one source line. Do not hard-wrap prose to a column width. This includes commit message bodies. Comments in `.tex` files are exempt.
- **Run-in labels end with a colon:** A bold label at the start of a list item, a `\paragraph`, or a stage field ends with a colon inside the bold, as in `\item \textbf{Streams:}`. `\stagefield` adds the colon itself. The text after the label starts with a capital letter. It can be a phrase, such as "32 bits, I in [31:16] and Q in [15:0].", or full sentences. In one list, give every item a label or none. A short label inside a table cell, a figure, or a code comment needs no bold, and neither does a file name that starts a list item. The text after such a label starts in lowercase, as in `1: the NAV is ignored.` or `Channel busy: any of them goes to 1.`
- **Colons in sentences:** Apart from run-in labels, a colon has two uses. It ends a lead-in to a table, list, listing, or equation. It also introduces a list or a value at the end of a sentence: "The layout depends on the frame type: Block ACK Request, Block ACK, or any other frame." Never join two clauses with a colon. Write two sentences. Never use a colon in place of a semicolon or an em dash.
- **Oxford comma:** Put a comma before the "and" or "or" that ends a list of three or more items, as in "ACK, RTS, and Block ACK".
- **Plain, non-idiomatic English:** Many readers are not native speakers. Write "set up", not "stand up". Write "simple", not "trivial". Do not use contractions. Write "for example" and "that is", not "e.g." and "i.e.". Use American spelling, as in "behavior" and "initialize".
- **Nothing that reads as machine-written:** State the fact and move on. Avoid all of the following.
  - Essay framing, such as "A recurring theme:", "It is worth noting that", "Crucially,", "Ultimately,", or "In essence,".
  - Dash asides and rhetorical build-ups.
  - "not X but Y" or "X is not Y. It is Z." fragment pairs.
  - Lists of three used for rhythm rather than content.
  - "leverage", "seamless", "delve", "testament", "underscore", and "robust" when they praise rather than name a technical property.
  - "by construction", "the central design idea", and "the key insight".
  - Empty justification tails, such as "This is what makes X work" or "exactly the kind of X". A short causal clause can stay in the same sentence when it helps readers follow the reasoning.
  - Conversational set-ups, such as "Here's how", "The short version", "In short", and "In other words".
- **Expand slashes in running prose:** "read and write", "pass or fail", "2.4 and 5 GHz". Slashes stay in file paths, code, standard technical names (CSMA/CA, RTS/CTS, I/O, 802.11a/g/n), upstream product names (FMCOMMS2/3/4), and compact table headers and cells.
- **Write ranges in prose with "to":** "registers 6 to 16", "40 to 50 cycles".

### Sentence construction and rhythm

The target is plain technical English of the kind found in a vendor IP product guide. Use these guidelines with judgment. Preserve every fact, number, unit, citation, and defined term when you apply them.

- **Sentence length:** Aim for sentences under 30 words, but keep related ideas together when a slightly longer sentence reads more clearly. Split sentences that make the reader track several separate claims.
- **Direct sentences:** Make the subject and action clear. Use a subordinate clause or appositive when it expresses a relationship more naturally than two short sentences.
- **Paragraph shape:** Lead with the main point, then add the context or consequence the reader needs. Do not add a concluding sentence merely to complete a pattern. Keep paragraphs short to medium.
- **No hype:** "significant" is fine for a measured effect. Marketing register is not.
- **Mirrored definitions:** Avoid repeating the same sentence pattern across adjacent explanations when it becomes distracting. Keep parallel phrasing in tables and reference lists when it helps readers compare entries.
- **Long `and` chains:** Split separate claims that pile up in one sentence. Related actions by the same subject can share a sentence. Mix short sentences with longer ones without making the passage choppy.
- **Announced enumerations:** Use "first" and "second" when they help readers follow a longer explanation. Skip the announcement when the points are already easy to follow.
- **Rhetorical tricolons:** A three-item technical list is fine when all three items are needed. When three-part lists recur mainly for cadence, keep two items and move the third into the next sentence, or change the grammatical shape.
- **Sentence openings:** Avoid chains of sentences starting with "It", "This", "This allows", or "For this reason". Name the subject, combine related actions, or change the order when that improves the flow. Do not replace one repeated phrase with another.

### Voice and content

- Text is descriptive, in the present tense: "The state machine leaves `S_SYNC_SHORT` when the power trigger falls." The manual has no step-by-step procedures (see "Reference or procedure"). Use the imperative in warnings and in the constraints on a new or changed stage. Use "you" only in warnings, as in "Delete the file before you switch boards." Never use "we".
- Start each stage constraint with an instruction, after the bold label if there is one. Explain why it matters and link to the relevant section, table, or source lines. For example, "Recalibrate register 18 of `xpu` after adding latency before `openofdm_rx`. The extra cycles delay the ACK (`\cref{sec:xpu-ackmeasure}`)."
- State limitations, failure modes, and pitfalls directly. Put the ones that can break a build or waste a day in a `warnbox`.
- Every claim that is not obvious cites its file and line with the `\src` family of macros.
- Write hexadecimal as `0x14`, bit fields as `[23:16]`, and cycle counts in clock cycles of the core. Put a thin space before units (`5.1\,\textmu s`).
- Write "IQ", "Msps", "RX", "TX", and "Wi-Fi", not "I/Q", "MSPS", "Rx", "Tx", and "WiFi". Keep the spelling of a name that the code or the standard defines, such as `rx_iq_intf` or CF-Ack.
- `openwifi`, `openwifi-hw`, `openofdm`, `mac80211`, `cfg80211`, `nl80211`, `hostapd`, `wpa_supplicant`, `sdrctl`, and `side_ch_ctl` are always lowercase, even at the start of a sentence. Spell board names exactly as `parse_board_name.tcl` does (`zed_fmcs2`, `zcu102_fmcs2`). Spell signal, module, and file names exactly as the RTL does.
- Headings use sentence case. Names keep their own case.
