#!/usr/bin/env bash
# 2026-11-29 night: preprocess the 4 ds003171 subjects never started after the disk-full incident (space freed by the user), then rerun
# the ds003171 analysis on all usable subjects and the stimulation data statistics. 13-subject analysis kept in analysis_13subj/.
set -uo pipefail
cd /home/chuddy/dev/research/inverse-DOC
L=data/derivatives/ds003171/logs
stamp(){ date '+%F %T'; }
echo "[$(stamp)] START preprocessing sub-19AK sub-19SA sub-22CY sub-22TK; $(df -h / | tail -1)"
bash pipeline/afni_human/run_all.sh sub-19AK sub-19SA sub-22CY sub-22TK > $L/run_all_attempt3.log 2>&1
echo "[$(stamp)] preprocessing ended: $(grep -c 'DONE 30_roi' $L/run_all_attempt3.log) finished, $(grep -c FAIL $L/run_all_attempt3.log) FAIL; $(df -h / | tail -1)"
run(){ echo "[$(stamp)] START $1"; uv run python -I pipeline/ds003171/$1 > $L/analysis_${1%.py}.log 2>&1 \
         && { echo "[$(stamp)] DONE $1"; return 0; } || { echo "[$(stamp)] FAIL $1"; return 1; }; }
run features.py && run gec_fit.py
run report.py
echo "[$(stamp)] START stim data stats"; DATASET=ds003171 uv run python -I stim/data.py > $L/stim_data.log 2>&1 && echo "[$(stamp)] DONE stim data stats"
echo "[$(stamp)] === FINISH CHAIN DONE"
