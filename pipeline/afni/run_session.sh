#!/usr/bin/env bash
# Run AP + PP for one session (AW must already be done). Optional: wait for a PID first and run only PP.
# usage: run_session.sh <ses>                 -> AP then PP
#        run_session.sh <ses> --pp-after <pid> -> wait for <pid> (an AP already running), check it finished, then PP
# Launch detached: setsid nohup bash pipeline/afni/run_session.sh ses-018 > data/derivatives/afni/logs/run_ses-018.log 2>&1 &
# 2026-11-26: replaced run_all.sh queue; user chose awake ses-019 + anaesthesia ses-018 only (011/020 cancelled).
set -uo pipefail
cd /home/chuddy/dev/research/inverse-DOC && source env.sh
S=pipeline/afni; L=data/derivatives/afni/logs; mkdir -p $L
SUBJ=sub-032145; ses=$1
stamp(){ date '+%F %T'; }
if [[ "${2:-}" == "--pp-after" ]]; then
  pid=$3; echo "[$(stamp)] WAIT for AP $ses (pid $pid)"
  while kill -0 $pid 2>/dev/null; do sleep 60; done
  grep -q "FINISHED AP" $L/22_ap_${ses}.log || { echo "[$(stamp)] FAIL AP $ses (no FINISHED marker)"; exit 1; }
  echo "[$(stamp)] DONE AP $ses"
else
  echo "[$(stamp)] START AP $ses"; tcsh $S/do_22_ap_roi.tcsh $SUBJ $ses > $L/22_ap_${ses}.log 2>&1 || { echo "[$(stamp)] FAIL AP $ses"; exit 1; }
  echo "[$(stamp)] DONE AP $ses"
fi
echo "[$(stamp)] START PP $ses"; tcsh $S/do_30_pp_roi.tcsh $SUBJ $ses > $L/30_pp_${ses}.log 2>&1 || { echo "[$(stamp)] FAIL PP $ses"; exit 1; }
echo "[$(stamp)] DONE PP $ses"
