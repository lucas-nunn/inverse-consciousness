#!/usr/bin/env bash
# All steps for one subject, skipping steps already finished. Logs: data/derivatives/ds003171/logs/<step>_<subj>.log
# usage: bash run_subject.sh sub-02CB
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
source "$here/config.sh"; source "$PROJECT/env.sh"
export OMP_NUM_THREADS=4          # 3 subjects in parallel on 12 cores
subj=$1; mkdir -p "$LOGS"
free_gb=$(df -BG --output=avail "$DERIV" | tail -1 | tr -dc 0-9)
if (( free_gb < MIN_FREE_GB )); then echo "[$(date '+%F %T')] FAIL $subj: only ${free_gb} GB free (< $MIN_FREE_GB), not started"; exit 1; fi
stamp(){ date '+%F %T'; }
step(){ local name=$1 marker=$2; shift 2
  if grep -q "$marker" "$LOGS/${name}_${subj}.log" 2>/dev/null; then echo "[$(stamp)] SKIP $name $subj (already done)"; return 0; fi
  echo "[$(stamp)] START $name $subj"
  bash "$here/$@" "$subj" > "$LOGS/${name}_${subj}.log" 2>&1 && grep -q "$marker" "$LOGS/${name}_${subj}.log" \
    && { echo "[$(stamp)] DONE $name $subj"; return 0; }
  echo "[$(stamp)] FAIL $name $subj (see $LOGS/${name}_${subj}.log)"; return 1; }
step 10_ssw "FINISHED SSW" do_10_ssw.sh && step 20_ap "FINISHED AP" do_20_ap.sh && step 30_roi "FINISHED ROI" do_30_roi.sh
