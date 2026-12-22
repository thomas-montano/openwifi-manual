# Project maintenance

Read the [chapter contract](manual.md), [LaTeX conventions](latex.md), and [verification guide](verification.md) for manual changes. Keep fact sheets under the ignored `internal/` directory.

## Adding a core

1. Read all of the RTL, the Tcl, the block-design connections, and the driver code of the core before you write. Record each fact with its file and line in `internal/<core>-factsheet.md`, and write the chapter from that fact sheet.
2. Create `chapters/<core>/` with `chapter.tex`, `quickref.tex`, and the section files, and create `figures/<core>/`. Follow the structure of `chapters/openofdm_rx/`.
3. Add one line to `main.tex`: `\IPCore{<folder>}{<prefix>}`, for example `\IPCore{xpu}{xpu}`. That line includes the chapter, places its quick reference after the title page, and sets the label prefix (see [LaTeX conventions](latex.md)). Extend `\owtopicpages` in `main.tex` and the lookup table in `chapters/frontmatter/about.tex` in the same order. Check that the new column links to the correct pages. The title page does not list the chapters.
4. Compare the register file, top level, project script, and driver module of the core with the [shared chapter](manual.md#shared-chapter). Add the core to its tables: a row in `tab:com-cores` and `tab:com-resources`, and a column in `tab:com-axi-lines`, `tab:com-addreg`, and `tab:com-proj-lines`. Where the core differs, name the exception there or describe it in the core chapter.
5. Cores that live in openwifi-hw cite with the `\hwsrc` macros. For a core from another repository, add URL and commit macros next to the existing ones in `main.tex`, a citation macro for it, and a row in the commit table of the title page.
6. Add new terms to the glossary in alphabetical order. Do not touch the revision history. It changes only at a release (see "CI and releases").
7. If the core has a copy of a helper module from another core, compare the two files. If they are the same, add the core to the `\SharedModule` line of that module in `main.tex` (see [LaTeX conventions](latex.md)) and to `tab:com-helpers`.
8. Run the full gate.

## New editions

The manual is fixed at the commits on its title page. Moving any of them makes a new edition.

1. Move to new source revisions only at the user's request. Use fresh read-only checkouts or have the user update the cited checkouts.
2. Update the commit macros in `main.tex`. The date on the title page updates by itself (see [LaTeX conventions](latex.md)).
3. Diff the old and new commits. Check every line citation into a changed file again, because line numbers shift, and update every fact that changed. Compare the files of every `\SharedModule` again. The line tables of the shared chapter cite the register file, top level, project script, and driver module of every core, so check their columns for each of these files that changed.
4. If the user asks for a release of the new edition, write its row in the revision history (see "CI and releases"). Otherwise leave the revision history as it is.
5. Run the full gate.

When the standard edition changes, update `\StdEdition` in `main.tex` and recheck every `\std` locator in the new edition.

## Git conventions

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/), as in the openwifi wiki.

- **Subject:** `<type>(<optional scope>): <subject>`, as in `docs(openofdm_rx): name mv_avg_dual_ch in the chapter`. The subject is in the imperative mood and lowercase after the colon. It has no trailing period and at most 72 characters.
- **Scope:** The core folder for a change inside one chapter, or `common` for the shared chapter. For any other change, the part of the manual it touches, such as `index`, `layout`, `macros`, `gate`, or `ci`. Leave the scope out when a change spans several cores.
- **Body:** Add a body when the change needs a reason. It says what changed and why. The [writing rules](manual.md) apply to the subject and body, so each paragraph or list item is one line.
- **Pull requests:** The title has the format of a commit subject.

The type names the kind of change:

| Type | Use |
|---|---|
| `docs` | The content of a chapter, a quick reference, a figure, the front matter, or the back matter. Most commits. |
| `fix` | Something that is wrong: a false fact, a wrong citation, a broken build, or a failed gate. |
| `style` | Layout and presentation that change no fact, such as page breaks, column widths, or figure placement. |
| `refactor` | Content that moves without a change of meaning. |
| `feat` | A new capability of the manual, such as a macro, an index feature, or a new kind of release. |
| `chore` | Tooling and housekeeping: `.latexmkrc`, `.gitignore`, the gate script, the workflows, `AGENTS.md`, and its guides. |

## CI and releases

- `.github/workflows/manual.yml` defines the build image, triggers, and release jobs. CI runs `sh .github/scripts/gate.sh` and stores the PDF as the `manual` artifact. Complete the manual checks as well.
- Each successful push build still at the head of `main` updates the `draft` prerelease and its PDF. A manual run on `main` rebuilds it. Leave the rolling tag to CI unless the job reports that it could not move it. The prerelease notes identify the source commit.
- Only a requested official release gets a revision-history row. Replace the initial placeholder on the first release. Add later releases above the previous row. Start the Edition cell with the tag and date, as in `v1.0, 5 December 2026`. Write the pinned source revisions as text, not with the commit macros, so that a later edition leaves the row unchanged. Summarize changes since the previous release from `git log`. CI checks the tag against the newest row and ignores comments.
- Check the title page locally using the [build guide](verification.md) with the release definition added to the preamble, for example `-usepretex='\def\owrelease{v1.0}\def\owsource{938d979}'`. Substitute the actual tag and manual commit. Drafts omit `\owrelease`. Without `\owsource`, the title page reports that the manual commit was not recorded.
- Push a `v*` tag only on request. The workflow publishes `openwifi-fpga-manual.pdf`. Rerunning the job replaces the asset. Check repository visibility before sharing either download link with the wiki. Use the [draft](https://github.com/thomas-montano/openwifi-manual/releases/download/draft/openwifi-fpga-manual.pdf) until the first official release, then the [latest release](https://github.com/thomas-montano/openwifi-manual/releases/latest/download/openwifi-fpga-manual.pdf).
