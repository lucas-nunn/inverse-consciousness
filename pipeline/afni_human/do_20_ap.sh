#!/usr/bin/env bash
# Step 2: afni_proc.py on the 4 rest runs (awake, light, deep, recovery) of one subject, in one command (shared alignment).
# Example 11 settings, with these DEVIATIONS (each marked below):
#   1. no 'blur' block            -> ROI (parcellation) analysis, as in the macaque pipeline
#   2. no FreeSurfer              -> ANATICOR uses the eroded 3dSeg WM mask (WMe); no ventricle PC regressors (help: AFNI's
#                                    whole-brain CSF mask is "probably not appropriate for use in tissue-based regression")
#   3. tcat_remove_first_trs 0    -> the 5 dummy volumes are already removed (dataset README)
#   4. slice timing from JSON     -> NIfTI headers carry none; all runs share the same descending pattern (33 slices, 60 ms apart;
#                                    differences between runs are rounding only, max 3 ms)
#   6. -remove_preproc_files      -> pb* intermediates deleted at the end (subjects of attempt 1 kept theirs, gzipped)
#   5. final voxel 3 mm           -> native EPI 3 x 3 x 3.75 mm
# usage: bash do_20_ap.sh sub-02CB
set -euo pipefail
source "$(dirname "$0")/config.sh"
subj=$1
ssw=$DIR_SSW/$subj
sdir=$DIR_AP/$subj
mkdir -p "$sdir"
dsets=""
for lv in $LEVELS; do dsets="$dsets $BIDS/$subj/func/${subj}_task-rest${lv}_run-01_bold.nii.gz"; done
# DEVIATION 4: slice times (s) of the awake run, used for all runs
python3 -c "import json,sys; print(' '.join(f'{t:.4f}' for t in json.load(open(sys.argv[1]))['SliceTiming']))" \
    "$BIDS/$subj/func/${subj}_task-restawake_run-01_bold.json" > "$sdir/slice_times.1D"
cd "$sdir"
afni_proc.py                                                                   \
    -subj_id                  "$subj"                                          \
    -blocks                   despike tshift align tlrc volreg mask scale regress \
    -radial_correlate_blocks  tcat volreg regress                              \
    -copy_anat                "$ssw/anatSS.$subj.nii"                          \
    -anat_has_skull           no                                               \
    -anat_follower            anat_w_skull anat "$ssw/anatU.$subj.nii"         \
    -dsets                    $dsets                                           \
    -tcat_remove_first_trs    0                                                \
    -tshift_opts_ts           -tpattern @"$sdir/slice_times.1D"                \
    -align_unifize_epi        local                                            \
    -align_opts_aea           -cost lpc+ZZ -giant_move -check_flip             \
    -tlrc_base                "$TEMPLATE"                                      \
    -tlrc_NL_warp                                                              \
    -tlrc_NL_warped_dsets     "$ssw/anatQQ.$subj.nii" "$ssw/anatQQ.$subj.aff12.1D" "$ssw/anatQQ.${subj}_WARP.nii" \
    -volreg_align_to          MIN_OUTLIER                                      \
    -volreg_align_e2a                                                          \
    -volreg_tlrc_warp                                                          \
    -volreg_warp_dxyz         3                                                \
    -volreg_compute_tsnr      yes                                              \
    -mask_segment_anat        yes                                              \
    -mask_segment_erode       yes                                              \
    -mask_epi_anat            yes                                              \
    -regress_motion_per_run                                                    \
    -regress_apply_mot_types  demean deriv                                     \
    -regress_anaticor_fast                                                     \
    -regress_censor_motion    0.2                                              \
    -regress_censor_outliers  0.05                                             \
    -regress_make_corr_vols   WMe                                              \
    -regress_est_blur_epits                                                    \
    -regress_est_blur_errts                                                    \
    -regress_run_clustsim     no                                               \
    -html_review_style        pythonic                                         \
    -remove_preproc_files
tcsh -xef "proc.$subj" 2>&1 | tee "output.proc.$subj"
test -f "$sdir/$subj.results/errts.$subj.fanaticor+tlrc.HEAD" || test -f "$sdir/$subj.results/errts.$subj.fanaticor+tlrc.BRIK.gz"
echo "++ FINISHED AP: $subj"
