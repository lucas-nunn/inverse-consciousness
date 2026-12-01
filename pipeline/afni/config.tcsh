# Shared paths for the AFNI macaque pipeline (sourced by do_*.tcsh). Adapted from AFNI MACAQUE_DEMO_REST.
set dir_proj   = /home/chuddy/dev/research/inverse-DOC
set dir_bids   = ${dir_proj}/data/nki/site-nki
set dir_ref    = ${dir_proj}/data/templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm
set dir_deriv  = ${dir_proj}/data/derivatives/afni
set dir_aw     = ${dir_deriv}/data_13_aw
set dir_ap     = ${dir_deriv}/data_22_ap_roi
set dir_pp     = ${dir_deriv}/data_30_pp_roi

set ref_base     = ${dir_ref}/NMT_v2.1_sym_05mm_SS.nii.gz
set ref_base_ab  = NMT2
# DEVIATION from demo: atlas followers = our RM82 (TVB macaque, warped F99->NMT via RheMAP) + SARM (subcortex, for optional use)
set ref_atl      = ( ${dir_proj}/data/atlas/RM82_in_NMT_v2.1_sym_05mm.nii.gz \
                     ${dir_ref}/SARM_in_NMT_v2.1_sym_05mm.nii.gz )
set ref_atl_ab   = ( RM82 SARM )
set ref_seg      = ${dir_ref}/NMT_v2.1_sym_05mm_segmentation.nii.gz
set ref_seg_ab   = SEG
set ref_mask     = ${dir_ref}/NMT_v2.1_sym_05mm_brainmask.nii.gz
set ref_mask_ab  = MASK

# DEVIATION: one anatomical per animal, chosen = earliest non-MION T1 (ses-001 run_1)
set anat_ses     = ses-001
set anat_file    = run_1_T1w
setenv AFNI_COMPRESSOR GZIP
