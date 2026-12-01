#!/bin/tcsh -xef
# Step 3: ROI time series + FC per session with 3dNetCorr. Demo do_30_pp_roi.tcsh, except DEVIATION: -ts_out (save ROI time series for vbi).
# usage: tcsh do_30_pp_roi.tcsh sub-032145 ses-011
set subj = $1
set ses  = $2
source /home/chuddy/dev/research/inverse-DOC/pipeline/afni/config.tcsh
set sdir_ap = ${dir_ap}/${subj}/${ses}
set sdir_pp = ${dir_pp}/${subj}/${ses}
\mkdir -p ${sdir_pp}
set edset = ( ${sdir_ap}/${subj}.results/errts*HEAD )
set epref = `3dinfo -prefix_noext "${edset}"`
set errts = ${sdir_pp}/${epref}.nii.gz
3dcopy -overwrite ${edset} ${errts}
foreach ff ( ${ref_atl} )
    set opref   = ${subj}_epi_`basename ${ff}`
    set epi_atl = ${sdir_pp}/${opref}
    3dresample -echo_edu -overwrite -input "${ff}" -rmode NN -master ${errts} -prefix ${epi_atl}
    3drefit -copytables "${ff}" ${epi_atl}
    3drefit -cmap INT_CMAP      ${epi_atl}
    set onet = ${sdir_pp}/`3dinfo -prefix_noext ${epi_atl}`
    3dNetCorr -echo_edu -overwrite                  \
        -allow_roi_zeros -push_thru_many_zeros      \
        -fish_z -ts_out                             \
        -inset   ${errts}                           \
        -in_rois ${epi_atl}                         \
        -prefix  ${onet}
end
echo "++ FINISHED PP: ${ses}"
exit 0
