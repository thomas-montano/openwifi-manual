# LaTeX conventions

## Files

- `main.tex`: preamble, layout rules, all macros, source commits, title page, and the `\IPCores` list that pulls in every core chapter. Read its comments before you change a layout rule.
- `chapters/common/chapter.tex`: the [shared chapter](manual.md#shared-chapter), in one file. `main.tex` includes it before the core chapters. It has no quick reference and no line in `\IPCores`.
- `chapters/<core>/chapter.tex`: one core chapter. It `\input`s the section files `overview`, `interfaces`, `registers`, `architecture`, `timing`, and `buildsim`.
- `chapters/<core>/quickref.tex`: the [two-page quick reference](manual.md#quick-reference-format) of the core, placed in the group after the title page.
- `chapters/frontmatter/about.tex`: conventions and the lookup guide, shared by all cores.
- `chapters/backmatter/`: the glossary, in alphabetical order, and the open questions appendix, which is generated.
- `figures/<core>/`: one TikZ or tikz-timing file per figure.

- `.latexmkrc`: makes latexmk run makeindex through a filter that keeps only the bold page where a definition and a plain reference share a page (see "Index").
- Build artifacts (`*.aux`, `*.log`, `main.pdf`, and so on) are listed in `.gitignore`, so they are never committed. Never edit them. If a build creates a new kind of artifact, add its pattern to `.gitignore`.

## Macros

Never type a signal, port, register, state, module, or file name as raw `\texttt`. The macros below keep names on one line where TeX can (see the comment at `\sigfmt` in `main.tex`), link to the definition, and add the index entries described in "Index". All of them are defined in `main.tex`, each with a usage comment.

| Macro | Use |
|---|---|
| `\sig[core]{name}` | Any RTL signal. Indexed. |
| `\portdef{name}` | A port in its own port table row. Link target. Indexed in bold as the definition. |
| `\sharedportdef{name}` | A port that every core has, in its row of the shared port table. Link target and bold index line for every core. |
| `\port[core]{name}` | A reference to a port. Links to its row. Not indexed. |
| `\port*[core]{name}` | The same, indexed. Only for a major reference (see "Index"). |
| `\reg[core]{n}`, `\regf[core]{n}{bits}` | Register n, or a field such as `\regf{4}{15:12}`. Links to the register map. Indexed. |
| `\regdef{n}` | Right after the heading of the register map entry of register n. Its label, indexed in bold. An entry for registers 2 and 3 has `\regdef{2}\regdef{3}`. |
| `\state[core]{S_NAME}` | A state of the state machine. Links to the state table. Indexed. |
| `\statein[core]{module}{S_NAME}` | A state whose name repeats within the core. Links to the module-qualified state table entry and indexes it with the module. |
| `\statedef{S_NAME}`, `\statedefin{module}{S_NAME}` | A state in its own state table row, the second for a state name that repeats within the core. Link target. Indexed in bold. |
| `\module[core]{name}`, `\file{path}`, `\vdef{NAME}` | A Verilog module, a file or path, a `` `define `` macro. `\module` and `\vdef` are indexed, except `\module` with the name of a whole core. |
| `\sigfmt{text}` | Typewriter text with the same line-break rule, no link, and no index entry. Use it in captions, headers, and short captions. |
| `\src[dir]{file}{line}`, `\srcr[dir]{file}{from}{to}`, `\srcf[dir]{file}` | Citation into openofdm at `\OfdmCommit`. `dir` defaults to `verilog/`. Pass `[]` for the repository root. |
| `\hwsrc{path}{line}`, `\hwsrcr{path}{from}{to}`, `\hwfile{path}` | Citation into openwifi-hw at `\HwCommit`. Give the full path from the repository root. A file of the current core prints without `ip/<core>/src/` or `ip/<core>/`, and every other file prints with its full path. |
| `\drvsrc[dir]{file}{line}`, `\drvsrcr[dir]{file}{from}{to}` | Citation into the openwifi repository at `\DrvCommit`. `dir` defaults to `driver/`. |
| `\drvfile[dir]{file}` | Link to a file at `\DrvCommit`. The directory defaults to `driver/`. Use `\drvfile[]{driver/sdr.c}` to print the full path. |
| `\lnS{prefix}{from}[to]`, `\lnT`, `\lnP`, `\lnD`, `\lnH` | A citation that prints only line numbers, for a table with one column for each core. The five macros take the same arguments. In this order, they cite the register file, top level, project script, driver module, and header (`hw_def.h` or `side_ch.h`) of the core with that prefix. The table names the file in its caption or row. |
| `\wiki[fragment]{Page-Name}{text}` | Link to a page of the openwifi wiki, or with `fragment` to a heading on that page. |
| `\wikihome` | The address of the openwifi wiki, printed in full. Used once, in "About this manual". |
| `\std{locator}` | Citation of IEEE Std 802.11-2024, such as `\std{17.3.5.5}` or `\std{Table 17-6}`. Prints "802.11-2024, 17.3.5.5". No link. |
| `\todo{text}` | An open question. |
| `\stagefield{Name}` | One field of the stage template. |
| `\leadin[lines]` | In front of a lead-in line that ends with a colon. Keeps it on the page of its block (see "Page layout"). |

Write the file in every line citation, except in a table that uses the `\ln` macros. Where a citation follows one of the same file after a comma, the macros print only its lines, as in `dot11.v:614, 620`.

`[core]` is the label prefix of another core's chapter. Leave it out to refer to the current core, which `main.tex` sets while it typesets each chapter and quick reference. In the shared chapter no core is current. Give `[core]` there for every register, field, state, and signal, for every module that is not a whole core, and for every port outside the shared port table. Write a Verilog macro there with `\sigfmt`, because `\vdef` indexes it under the current core. Add a new macro only in `main.tex`, with a usage comment next to the existing ones. Do not define macros in chapter files.

## Labels

- Every label of a chapter carries the prefix declared for its core with `\IPCore` in `main.tex`: `sec:orx-`, `tab:orx-`, `fig:orx-`, `reg:orx-<n>`, and `st:orx-<state>` for `openofdm_rx`. `\regdef` writes the register labels and `\statedef` the state labels, because `\reg` and `\state` link to those names. For a state name repeated within a core, `\statedefin{module}{state}` writes `st:<prefix>-<module>-<state>`, and `\statein{module}{state}` links to it. `\portdef` builds its target from the prefix by itself. The labels of the shared chapter have the prefix `com`, as in `tab:com-axi`.
- The prefix keeps equal names in two cores apart, such as the register 0 that every core has. Every index line names its core for the same reason. The AXI4-Lite ports share one table row for all cores, and `\sharedportdef` writes the link target of every core there. `\port{s00_axi_aclk}` therefore works in every chapter.
- Open questions remember their core, so their links work in the appendix after all chapters have been typeset.

## Index

- The index has one line for each name and core, as in "byte_count (openofdm_rx), 4, **7**, 10". The lines of a name sort together. A bold page is the definition: the port table row, the state table row, or the register map entry. The bold page of an AXI4-Lite port is in the shared chapter. Registers sit under "registers", then the core, then the number. Each core chapter has one line, such as "xpu (core)", with the page range of the chapter. `main.tex` writes it from the `\IPCores` loop.
- The line names the core that owns the name, not the chapter of the page. Give `[core]` when the name belongs to another core, as in `\reg[xpu]{18}` in the `openofdm_rx` chapter.
- A plain `\port` adds no entry, because ports are named on most pages. Write `\port*` where the text states a fact about the port that its table row does not hold: the board-level connection table, the clocking and reset tables, the strobe and valid conventions, the Output column of the change impact table, the Inputs and Outputs fields of a stage, and the timing row or sentence that says when the port changes. In those places, mark the ports of the core that the chapter documents. A reference to a port of another core stays plain.
- `\sig`, `\state`, `\statein`, `\module`, `\vdef`, `\reg`, and `\regf` index every use. `\module` skips the names of whole cores, listed in `\owcorenames`, because the `(core)` line covers them. `\file` and `\sigfmt` add no entries.
- The quick references and the list of open questions add no entries. They repeat facts that the chapters hold.
- `\SharedModule` in `main.tex` lists the helper modules whose source file is the same in several cores, such as `mv_avg_dual_ch`. The index line of each copy ends with "same file in" and the other cores. When a new core has a copy of a listed module, add the core to its list. List a module only after you have compared the files.
- Never write a raw `\index` in a chapter. Add a new kind of entry only in `main.tex`.
- makeindex would print a page twice where a definition and a plain reference of the same line share it. The filter in `.latexmkrc` drops the plain one before makeindex runs.

## Tables

- Use `longtable` with `booktabs` rules and the `L{}` and `C{}` column types from `main.tex`. Their widths are fractions of the line width, and the fractions of one table add up to 1.
- A captioned table has both `\endfirsthead` and `\endhead`, so its header repeats on the next page.
- End the next-to-last row with `\\*`, so the last row never sits alone on a new page.
- A `longtable` without a caption still steps the table counter. Follow it with `\addtocounter{table}{-1}% uncaptioned longtable: undo its counter step`. Each longtable gets a unique PDF destination from the separate counter in `main.tex`. A duplicate destination can send a table link to an earlier page.
- When rows that belong together leave the first cell empty after the first row, end each row of the group except the last with `\\*`, so a page break never separates them.
- `main.tex` draws a light hairline under every body row, so rows need no markup to look separate. Never add `\midrule`, `\hline`, or a blank row between body rows. The hairline is left out before a row whose source line starts with `&`, which keeps a group together. Start every row that continues a group with `&`, never with `{}` or a macro, or a hairline cuts the group.
- Start a cell that begins with `[` with `{}`, as in `{}[23:16]`. Otherwise LaTeX reads the bracket as an argument of the preceding `\\` and stops with "Illegal unit of measure".
- In typewriter text write a double hyphen as `-{}-`, as in `-{}-pretty`, or it prints as an en dash.

## Page layout

`main.tex` holds the page-break rules, each with a comment that explains it. Keep to them.

- `\sigfmt` never breaks a name of up to 20 characters after `_` or `-`, and breaks longer names only as a last resort. A line full of short names is set looser instead (`\emergencystretch`). An overfull box in a table cell means the column is narrower than a short name. Widen the column or reword the cell. Do not lower the length limit in `main.tex`.
- Use `\Needspace`, never `\needspace`. With the lowercase form, a longtable that has already started puts a copy of its header above the heading.
- A lead-in line that ends with a colon gets `\leadin` in front of it, also directly after a heading, so it stays on the page of its table, list, or listing. Never put a raw `\Needspace` there. `\Needspace` always adds a break point, so directly after a heading it can leave the heading alone at the bottom of a page. `\leadin` skips its test there, and the reserve of the heading applies instead. The listing or longtable after a lead-in skips its own reserve, which would otherwise push the block to the next page without the lead-in.
- The default reserve of `\leadin` holds a lead-in of one or two lines and the first six lines of its block. For a longer block that must stay whole, give the number of lines, as in `\leadin[20]`. When that lead-in directly follows a heading, also put a `\Needspace` of that size plus 4 lines in front of the heading.
- `main.tex` forbids widows and orphans. Do not lower those penalties to fix a page. Move a figure, reword, or reserve space instead.
- After any change that moves page breaks, check every page boundary of the PDF (for example with `pdftotext -layout`), not only the pages you edited.
- The title page is numbered A, the front matter i, ii, and so on, and the chapters 1 onwards. A PDF viewer that shows the physical page number in its link tooltips reports a number higher than the printed page, by the number of front pages. The links are correct. Do not change the numbering because of this.
- Every captioned figure and table appears in the list of figures or tables, where the whole entry is a link. PDF links cannot nest, so a caption that contains a link (`\src`, `\port`, `\cref`, and so on) needs a short form without links: `\caption[Short title]{Full caption with \src{dot11.v}{337}.}`. Give long captions a short form too.
- Keep the author block on the title page as it is.
- The date on the title page is the date the manual is compiled. `\owtoday` in `main.tex` prints it. Never type a fixed date there. The same line names the commit of the manual source. The line above it names the release, or says "Draft" (see [Maintenance](maintenance.md)).

## Figures

- Use TikZ for block and state diagrams and tikz-timing for waveforms. No external images.
- Every documented state machine has a corresponding TikZ state diagram next to its state table. Show every state and its normal transitions. Identify any omitted exceptional transitions in the caption.
- A figure fits the text width of 166 mm.
- Every block shows where its inputs come from and where its outputs go. A block that runs beside the datapath, such as a watchdog, shows what it watches and what it resets. No block is left without a connection. Datapath figures number their stages as the architecture section does.
- No label touches or crosses a box edge or another label, and no edge passes through a node. Check at 300 dpi.
- Every waveform takes the style `cycle wave` (cycle accurate, `xscale=3.4`) or `packet wave` (events of a packet, not to scale), as in `\begin{tikztimingtable}[cycle wave,yscale=1.1]`. Both styles come from `main.tex` and give every waveform the same font and the same width of the label column, `\owwavelabel`. Do not set the scale, the font, or the label width in a figure file, and do not pad labels. A label that is too long for the column gives an overfull box. Widen `\owwavelabel` in `main.tex` then. All panels of one figure show the same number of cycles.
- In tikz-timing, draw a 1-bit signal with `L` and `H`, never as a data box (`D{...}`). A data box on a low line reads as a pulse with a line under it.
- Say in the text whether a cycle-accurate waveform was derived from the RTL or captured from a simulation.
- When the user asks you to decide a visual question, decide, apply it, and say what you chose.
