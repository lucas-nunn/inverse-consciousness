#!/usr/bin/env bash
# All subjects, 3 at a time (usable subjects first). Launch detached from the project root:
#   setsid nohup bash pipeline/afni_human/run_all.sh > data/derivatives/ds003171/logs/run_all.log 2>&1 < /dev/null &
# Pass subject IDs to run only those (e.g. a pilot): bash pipeline/afni_human/run_all.sh sub-02CB
here=$(cd "$(dirname "$0")" && pwd)
source "$here/config.sh"
subs=${*:-$SUBJECTS}
printf '%s\n' $subs | xargs -P 3 -I{} bash "$here/run_subject.sh" {}
echo "=== ALL DONE $(date '+%F %T')"
