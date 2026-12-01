#!/bin/tcsh -xef
# Step 1: @animal_warper  T1 -> NMT v2.1 sym 0.5mm.  Verbatim demo settings (do_13_aw.tcsh), paths adapted.
# usage: tcsh do_13_aw.tcsh sub-032145
set subj = $1
source /home/chuddy/dev/research/inverse-DOC/pipeline/afni/config.tcsh
set anat_orig    = ${dir_bids}/${subj}/${anat_ses}/anat/${subj}_${anat_ses}_${anat_file}.nii.gz
set anat_orig_ab = ${subj}_anat
set sdir_aw      = ${dir_aw}/${subj}
\mkdir -p ${sdir_aw}
echo "++ INFO: threads `afni_check_omp`"
time @animal_warper                                 \
    -echo                                           \
    -input            ${anat_orig}                  \
    -input_abbrev     ${anat_orig_ab}               \
    -base             ${ref_base}                   \
    -base_abbrev      ${ref_base_ab}                \
    -atlas_followers  ${ref_atl}                    \
    -atlas_abbrevs    ${ref_atl_ab}                 \
    -seg_followers    ${ref_seg}                    \
    -seg_abbrevs      ${ref_seg_ab}                 \
    -skullstrip       ${ref_mask}                   \
    -outdir           ${sdir_aw}                    \
    -ok_to_exist
echo "++ FINISHED AW"
exit 0
