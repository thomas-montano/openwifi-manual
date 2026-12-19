#!/bin/sh
# Run from the repository root after a clean build. This script checks
# the log and scans the prose. See guides/verification.md for the remaining
# prose review and the coverage, citation, and visual checks.
fail=0

# grep -P refuses to run in a multibyte locale other than UTF-8, which Git
# Bash on Windows can have. A check that cannot run fails the gate instead
# of passing with no output.
export LC_ALL=C.UTF-8
ran() {
  if [ "$1" -gt "$2" ]; then
    echo "$3: the check could not run (exit $1)"
    fail=1
  fi
}

e=$(grep -c '^! ' main.log)
u=$(grep -c 'undefined' main.log)
o=$(grep -c 'Overfull' main.log)
d=$(grep -c 'destination with the same identifier' main.log)
echo "errors $e, undefined $u, overfull $o, duplicate destinations $d"
if [ "$e$u$o$d" != 0000 ]; then
  grep -n -A3 -e '^! ' -e 'undefined' -e 'Overfull' -e 'destination with the same identifier' main.log
  fail=1
fi

# em dashes outside comments
dashes=$(grep -rnP '^(?!\s*%).*(—|(?<![-<])---(?!-))' main.tex chapters figures --include=*.tex)
ran $? 1 "em dashes"
if [ -n "$dashes" ]; then
  echo "em dashes:"
  echo "$dashes"
  fail=1
fi

# semicolons in prose (listings, comments, and inline math are skipped)
semis=$(awk 'FNR==1{inl=0} /\\begin\{lstlisting\}/{inl=1} /\\end\{lstlisting\}/{inl=0; next} inl{next} { l=$0; sub(/(^|[^\\])%.*/, "", l); gsub(/\$[^$]*\$/, "", l); if (l ~ /;/) print FILENAME":"FNR": "l }' chapters/*/*.tex)
ran $? 0 "semicolons"
if [ -n "$semis" ]; then
  echo "semicolons in prose:"
  echo "$semis"
  fail=1
fi

# run-in labels that end with a period
labels=$(grep -rnP '\\item\s+\\textbf\{[^}]*\.\}|\\paragraph\{[^}]*\.\}' chapters --include=*.tex)
ran $? 1 "run-in labels"
if [ -n "$labels" ]; then
  echo "run-in labels that end with a period:"
  echo "$labels"
  fail=1
fi

# banned terms, Latin abbreviations, contractions, and British spellings
terms=$(grep -rnP "I/Q|MSPS|WiFi|\b(Rx|Tx)\b|\b[Ee]\.g\.|\b[Ii]\.e\.|(?i:\b\w+n't\b|\b(it|that|there|here|what|you|we|they|let)'(s|re|ll|ve|d)\b|\bI'm\b|behaviour|colour|favour|neighbour|(initiali|normali|customi|organi|optimi|recogni|synchroni|seriali|minimi|maximi|utili|summari|prioriti)s)" main.tex chapters figures --include=*.tex)
ran $? 1 "banned terms"
if [ -n "$terms" ]; then
  echo "banned terms:"
  echo "$terms"
  fail=1
fi

[ "$fail" = 0 ] && echo "gate: pass"
exit "$fail"
