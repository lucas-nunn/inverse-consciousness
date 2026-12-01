#!/bin/tcsh -xef
# Step 3b: UNCENSORED residuals + ROI time series, for time-series features (catch22, spectra, FCD).
# Same regression model as afni_proc (X.nocensor.xmat.1D: per-run polort + motion demean/deriv per run), only censoring removed.
# Rationale: censoring breaks temporal continuity (awake: 218 fragments, max 27 TR). See wiki/preprocessing-plan.md.
# usage: tcsh do_31_pp_roi_nocensor.tcsh sub-032145 ses-019
set subj = $1
set ses  = $2
source /home/chuddy/dev/research/inverse-DOC/pipeline/afni/config.tcsh
set rdir   = ${dir_ap}/${subj}/${ses}/${subj}.results
set sdir_o = ${dir_proj}/data/derivatives/afni/data_31_pp_roi_nocensor/${subj}/${ses}
set sdir_pp = ${dir_pp}/${subj}/${ses}
\mkdir -p ${sdir_o}
set errts = ${sdir_o}/errts.${subj}.nocensor.nii.gz
3dTproject -overwrite -polort 0 -input ${rdir}/pb02.${subj}.r*.scale+tlrc.HEAD \
           -ort ${rdir}/X.nocensor.xmat.1D \
           -prefix ${errts}
foreach atl ( RM82 )
    set epi_atl = ( ${sdir_pp}/${subj}_epi_${atl}_*.nii.gz )
    3dNetCorr -echo_edu -overwrite -allow_roi_zeros -push_thru_many_zeros -fish_z -ts_out \
        -inset ${errts} -in_rois ${epi_atl} -prefix ${sdir_o}/${subj}_epi_${atl}_nocensor
end
echo "++ FINISHED PP nocensor: ${ses}"
exit 0
