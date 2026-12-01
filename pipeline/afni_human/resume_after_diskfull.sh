#!/usr/bin/env bash
# One-off (2026-11-29): after the disk-full failure of attempt 1.
#  1. wait for the lossless gzip of finished subjects' AFNI files (/dev/shm/compress.sh) to finish
#  2. move the broken partial outputs of failed subjects aside (NOT deleted; ap/_failed_attempt1/) and keep the old log
#  3. rerun run_all.sh (skips the 10 finished subjects), then the analysis (pipeline/ds003171/run_after_preproc.sh)
set -uo pipefail
cd /home/chuddy/dev/research/inverse-DOC
D=data/derivatives/ds003171; L=$D/logs
stamp(){ date '+%F %T'; }
until grep -q 'COMPRESS DONE' /dev/shm/compress.log 2>/dev/null; do sleep 60; done
echo "[$(stamp)] compression done: $(df -h / | tail -1)"
mkdir -p $D/ap/_failed_attempt1
for s in sub-04HD sub-08BC sub-30AQ; do [ -d $D/ap/$s ] && mv $D/ap/$s $D/ap/_failed_attempt1/ && echo "moved ap/$s aside"; done
for s in sub-04HD sub-08BC sub-30AQ; do sed -i '/FINISHED AP/d' $L/20_ap_$s.log 2>/dev/null; done      # make sure AP reruns
mv $L/run_all.log $L/run_all_attempt1.log
echo "[$(stamp)] START preprocessing attempt 2"
bash pipeline/afni_human/run_all.sh > $L/run_all.log 2>&1
echo "[$(stamp)] preprocessing attempt 2 ended: $(grep -c 'DONE 30_roi' $L/run_all.log) subjects finished, $(grep -c FAIL $L/run_all.log) FAIL; $(df -h / | tail -1)"
bash pipeline/ds003171/run_after_preproc.sh > $L/analysis.log 2>&1
echo "[$(stamp)] === RESUME CHAIN FINISHED"
