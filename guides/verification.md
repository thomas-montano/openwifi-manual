# Build and verification

## Clean build

Run from the repository root. Use a separate working directory if an editor or another session is building the same files. Build the exact source under review, including pending edits. Never clean another session's output.

Use `latexmk` so the index filter in `.latexmkrc` runs. No shell escape is needed. For a native TeX installation, run these commands in a POSIX shell.

```bash
latexmk -C main.tex
latexmk -pdf -usepretex="\def\owsource{$(git describe --always --dirty --abbrev=7 --exclude='*')}" main.tex < /dev/null
```

The title page should show the manual commit. If an interrupted build leaves a truncated auxiliary file, clean and rebuild.

### Other build environments

Use the available toolchain.

- For MiKTeX with Git Bash, if `latexmk.exe` loses the backslashes or braces in `-usepretex`, call the installed Perl script directly for both commands. The following example assumes MiKTeX's standard script layout.

    ```bash
    script="$(dirname "$(which latexmk)")/../../../scripts/latexmk/latexmk.pl"
    perl "$script" -C main.tex
    perl "$script" -pdf -usepretex="\def\owsource{$(git describe --always --dirty --abbrev=7 --exclude='*')}" main.tex < /dev/null
    ```

- For Podman with the TeX Live image available locally, run the following command twice. For the clean step use `latexmk -C main.tex` instead of the PDF build arguments. For the build, use the command as shown. Git runs on the host. Keep the path quoted and the build offline. `label=disable` prevents SELinux relabeling.

```bash
podman run --rm --network=none --security-opt label=disable -v "$PWD":/work -w /work docker.io/texlive/texlive:latest-full latexmk -pdf -usepretex="\def\owsource{$(git describe --always --dirty --abbrev=7 --exclude='*')}" main.tex < /dev/null
```

## Five checks

Run `sh .github/scripts/gate.sh` from the repository root after the clean build. It owns the log and automated prose checks, including the UTF-8 locale and handling of tool failures. A check that cannot run has not passed. When changing these checks, edit and test the script. Keep CI and local runs on the same script.

The script covers only part of this list. Read [Writing and chapter structure](manual.md) and [LaTeX conventions](latex.md) for the manual checks.

1. **Log:** Zero errors, zero undefined references, zero overfull boxes, and zero duplicate PDF destinations. Underfull boxes are acceptable.
2. **Prose:** Review the changed paragraphs for banned phrases, colon use, the Oxford comma, and clarity. Preserve the technical claims and citations.
3. **Coverage:** Every port of the top-level module of the core has a row in a port table of its chapter or of the shared chapter, every implemented register of its AXI slave has an entry in the register map, and every documented state machine has a corresponding state-machine diagram next to its state table. List the ports and registers from the RTL for this check, not from memory or from the fact sheet. Each port table row names its port with `\portdef`, or with `\sharedportdef` in the shared chapter, each register map entry has its `\regdef`, and each state table row names its state with `\statedef` or `\statedefin`, so that the index has a bold page for every port, register, and state.
4. **Citations:** For each new or changed citation and each revised claim that keeps an existing citation, print the cited lines from the checkout next to the sentence that cites them, and confirm that the code says what the sentence claims. A check that the line exists does not prove that the citation is right. Check a changed statement of the shared chapter in the sources of every core, and every cell of a changed line table against the meaning of its row. Write this check in Python. A shell `read` loop mangles backslashes.
5. **Visual:** Render every page you changed and look at it. Check page layout and figures against the LaTeX guide. A clean log does not mean a clean page.

    ```bash
    # pages 12 to 14 at screen resolution. Use -r 300 to check figure labels.
    pdftoppm -r 110 -f 12 -l 14 -png main.pdf "$SCRATCH/page"
    ```

When a change moves page breaks, inspect all page boundaries. For changes to links, counters, or captions, compare the printed list entries with their PDF destinations.

## Simulations and measurements

Check the available tools, licenses, and input files for the requested run. Keep local paths, scripts, and run notes in an ignored workspace such as `internal/`. If `internal/vivado-runs/README.md` exists, use it to locate prior runs. Confirm results against the actual inputs and outputs. Never cite private scratch notes in the manual.

Build in a disposable copy at the documented revisions. Use independent writable directories for simultaneous runs. Record the revisions, tool version, target, configuration, vector, and testbench changes. Check reset connections, required input metadata, and completion status before accepting a trace. Rerun an invalid test when possible and identify superseded evidence in the run notes.

Limit conclusions to the configuration tested. A routed netlist simulation cannot establish behavior on a physical board. Leave questions that need hardware measurements open until evidence is available.
