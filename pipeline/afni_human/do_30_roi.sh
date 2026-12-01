#!/usr/bin/env bash
# Step 3: Brainnetome-246 ROI mean time series of the denoised residuals (3dNetCorr -ts_out), one file per subject.
# The errts concatenates the 4 runs (awake, light, deep, recovery; 256 volumes each); censored volumes are all-zero.
# usage: bash do_30_roi.sh sub-02CB
set -euo pipefail
source "$(dirname "$0")/config.sh"
subj=$1
res=$DIR_AP/$subj/$subj.results
odir=$DIR_ROI/$subj
mkdir -p "$odir"
errts=$(ls "$res"/errts.$subj.fanaticor+tlrc.HEAD)
3dresample -overwrite -master "$errts" -rmode NN -input "$ATLAS" -prefix "$odir/BN246_epigrid.nii.gz"
3dNetCorr -overwrite -inset "$errts" -in_rois "$odir/BN246_epigrid.nii.gz" -mask "$res/mask_epi_anat.$subj+tlrc" \
          -ts_out -prefix "$odir/${subj}_BN246"
echo "++ FINISHED ROI: $subj"
