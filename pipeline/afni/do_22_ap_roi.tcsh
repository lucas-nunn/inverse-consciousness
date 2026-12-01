#!/bin/tcsh -xef
# Step 2: afni_proc.py, ROI-style (no blur, no bandpass). Demo settings (do_22_ap_roi.tcsh) except where marked DEVIATION.
# usage: tcsh do_22_ap_roi.tcsh sub-032145 ses-011
set subj = $1
set ses  = $2
source /home/chuddy/dev/research/inverse-DOC/pipeline/afni/config.tcsh
set anat_orig_ab = ${subj}_anat
set sdir_aw  = ${dir_aw}/${subj}
set sdir_ap  = ${dir_ap}/${subj}/${ses}
set dsets_epi = ( ${dir_bids}/${subj}/${ses}/func/${subj}_${ses}_task-resting_*ce-mion*_bold.nii.gz )
set anat_cp       = ${sdir_aw}/${anat_orig_ab}_nsu.nii.gz
set dsets_NL_warp = ( ${sdir_aw}/${anat_orig_ab}_warp2std_nsu.nii.gz           \
                      ${sdir_aw}/${anat_orig_ab}_composite_linear_to_template.1D \
                      ${sdir_aw}/${anat_orig_ab}_shft_WARP.nii.gz                )
# demo control variables (unchanged)
set nt_rm        = 2
set final_dxyz   = 1.25
set cen_motion   = 0.1
set cen_outliers = 0.02
set cost_a2e     = "lpa+ZZ"      # demo's choice for MION subjects (all our runs are MION)
set aea_uni_epi  = yes           # demo default
\mkdir -p ${sdir_ap}
set ap_cmd = ${sdir_ap}/ap.cmd.${subj}
# DEVIATION: no 'tshift' block -- NIfTI headers carry no slice timing (slice_code 0, all offsets 0; FreeSurfer-converted), JSON has no SliceTiming.
cat <<EOF2 >! ${ap_cmd}
afni_proc.py                                                                \
    -subj_id                  ${subj}                                       \
    -blocks                   align tlrc volreg mask scale regress          \
    -dsets                    ${dsets_epi}                                  \
    -copy_anat                ${anat_cp}                                    \
    -anat_has_skull           no                                            \
    -anat_uniform_method      none                                          \
    -radial_correlate_blocks  tcat volreg                                   \
    -radial_correlate_opts    -sphere_rad 14                                \
    -tcat_remove_first_trs    ${nt_rm}                                      \
    -volreg_align_to          MIN_OUTLIER                                   \
    -volreg_align_e2a                                                       \
    -volreg_tlrc_warp                                                       \
    -volreg_warp_dxyz         ${final_dxyz}                                 \
    -volreg_compute_tsnr      yes                                           \
    -align_opts_aea           -cost "${cost_a2e}" -giant_move               \
                              -cmass cmass -feature_size 0.5                \
    -align_unifize_epi        ${aea_uni_epi}                                \
    -tlrc_base                ${ref_base}                                   \
    -tlrc_NL_warp                                                           \
    -tlrc_NL_warped_dsets     ${dsets_NL_warp}                              \
    -regress_motion_per_run                                                 \
    -regress_apply_mot_types  demean deriv                                  \
    -regress_censor_motion    ${cen_motion}                                 \
    -regress_censor_outliers  ${cen_outliers}                               \
    -regress_est_blur_errts                                                 \
    -regress_est_blur_epits                                                 \
    -regress_run_clustsim     no                                            \
    -html_review_style        pythonic
EOF2
cd ${sdir_ap}
tcsh -xef ${ap_cmd} |& tee output.ap.cmd.${subj}
time tcsh -xef proc.${subj} |& tee output.proc.${subj}
echo "++ FINISHED AP: ${ses}"
exit 0
