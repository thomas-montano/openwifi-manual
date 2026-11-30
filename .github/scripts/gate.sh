#!/bin/sh
# Automated part of the gate in AGENTS.md: check 1 (log) and the four
# commands of check 2 (prose). Run it from the repository root after a
# clean build. Coverage, citation, and visual checks stay manual.
# Keep the commands in step with "The gate" in AGENTS.md.
fail=0

e=$(grep -c '^! ' main.log)
u=$(grep -c 'undefined' main.log)
o=$(grep -c 'Overfull' main.log)
echo "errors $e, undefined $u, overfull $o"
if [ "$e$u$o" != 000 ]; then
  grep -n -A3 -e '^! ' -e 'undefined' -e 'Overfull' main.log
  fail=1
fi

# em dashes outside comments
dashes=$(grep -rnP '^(?!\s*%).*(—|(?<![-<])---(?!-))' main.tex chapters figures --include=*.tex)
if [ -n "$dashes" ]; then
  echo "em dashes:"
  echo "$dashes"
  fail=1
fi

# semicolons in prose (listings, comments, and inline math are skipped)
semis=$(awk 'FNR==1{inl=0} /\\begin\{lstlisting\}/{inl=1} /\\end\{lstlisting\}/{inl=0; next} inl{next} { l=$0; sub(/(^|[^\\])%.*/, "", l); gsub(/\$[^$]*\$/, "", l); if (l ~ /;/) print FILENAME":"FNR": "l }' chapters/*/*.tex)
if [ -n "$semis" ]; then
  echo "semicolons in prose:"
  echo "$semis"
  fail=1
fi

# run-in labels that end with a period
labels=$(grep -rnP '\\item\s+\\textbf\{[^}]*\.\}|\\paragraph\{[^}]*\.\}' chapters --include=*.tex)
if [ -n "$labels" ]; then
  echo "run-in labels that end with a period:"
  echo "$labels"
  fail=1
fi

# banned terms, Latin abbreviations, contractions, and British spellings
terms=$(grep -rnP "I/Q|MSPS|WiFi|\b(Rx|Tx)\b|\b[Ee]\.g\.|\b[Ii]\.e\.|(?i:\b\w+n't\b|\b(it|that|there|here|what|you|we|they|let)'(s|re|ll|ve|d)\b|\bI'm\b|behaviour|colour|favour|neighbour|(initiali|normali|customi|organi|optimi|recogni|synchroni|seriali|minimi|maximi|utili|summari|prioriti)s)" main.tex chapters figures --include=*.tex)
if [ -n "$terms" ]; then
  echo "banned terms:"
  echo "$terms"
  fail=1
fi

[ "$fail" = 0 ] && echo "gate: pass"
exit "$fail"
