#!/bin/bash
# show-report-part.sh PART: print the log of one part of a CI or CD run; fail if
# that part failed.  The report is in the directory report/.
set -e
# A log line that looks like a workflow command (::error::) must stay text.
token=$(openssl rand -hex 16)
echo "::stop-commands::$token"
cat "report/$1.txt"
echo "::$token::"
exit "$(cat "report/$1.status")"
