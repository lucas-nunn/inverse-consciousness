#!/usr/bin/env bash
# Step 1: skull-strip the T1 and warp it nonlinearly to MNI152_2009_template_SSW (sswarper2 = newer @SSwarper, same outputs).
# usage: bash do_10_ssw.sh sub-02CB
set -euo pipefail
source "$(dirname "$0")/config.sh"
subj=$1
odir=$DIR_SSW/$subj
mkdir -p "$odir"
sswarper2 -input "$BIDS/$subj/anat/${subj}_acq-MPRAGE_run-01_T1w.nii.gz" -base "$TEMPLATE" -subid "$subj" -odir "$odir"
echo "++ FINISHED SSW: $subj"
