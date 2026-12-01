#!/usr/bin/env bash
# Driver: AW once, then AP + PP per session for sub-032145 MION rest (awake ses-019; anaesthesia ses-011/018/020).
# Launch detached:  setsid nohup bash pipeline/afni/run_all.sh > data/derivatives/afni/logs/run_all.log 2>&1 &
set -uo pipefail
cd /home/chuddy/dev/research/inverse-DOC && source env.sh
S=pipeline/afni; L=data/derivatives/afni/logs; mkdir -p $L
SUBJ=sub-032145; SESS="ses-019 ses-011 ses-018 ses-020"
stamp(){ date '+%F %T'; }
echo "[$(stamp)] START AW"; tcsh $S/do_13_aw.tcsh $SUBJ > $L/13_aw_$SUBJ.log 2>&1 || { echo "[$(stamp)] FAIL AW"; exit 1; }
echo "[$(stamp)] DONE AW"
for ses in $SESS; do
  echo "[$(stamp)] START AP $ses"; tcsh $S/do_22_ap_roi.tcsh $SUBJ $ses > $L/22_ap_${ses}.log 2>&1 || { echo "[$(stamp)] FAIL AP $ses"; continue; }
  echo "[$(stamp)] DONE AP $ses; START PP"; tcsh $S/do_30_pp_roi.tcsh $SUBJ $ses > $L/30_pp_${ses}.log 2>&1 || { echo "[$(stamp)] FAIL PP $ses"; continue; }
  echo "[$(stamp)] DONE PP $ses"
done
echo "[$(stamp)] ALL DONE"
