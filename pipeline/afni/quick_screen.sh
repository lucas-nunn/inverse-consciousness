#!/usr/bin/env bash
# QUICK SCREEN of an anaesthesia session: RM82 region time series + FC in ~10-20 min instead of ~7 h.
#
# Same steps and settings as the full afni_proc pipeline (do_22_ap_roi.tcsh), with one shortcut:
#   full pipeline: motion correction + template warp combined and applied separately to EVERY volume (slow)
#   this screen:   motion correction first, then ONE template warp per run (fast)
# Valid because anaesthetised runs barely move (mean FD ~0.015 mm). Costs one extra interpolation.
# Validate by running it on ses-018 and comparing with the full pipeline (pipeline/quick_screen_compare.py).
#
# usage: bash pipeline/afni/quick_screen.sh ses-011
set -euo pipefail
cd /home/chuddy/dev/research/inverse-DOC && source env.sh

SUBJ=sub-032145; SES=$1
AW=$PWD/data/derivatives/afni/data_13_aw/$SUBJ                              # anat -> template warps (step 1)
ATLAS=$PWD/data/derivatives/afni/data_30_pp_roi/$SUBJ/ses-018/${SUBJ}_epi_RM82_in_NMT_v2.1_sym_05mm.nii.gz  # RM82 on the 1.25 mm template grid
OUT=$PWD/data/derivatives/afni/data_40_quick_screen/$SUBJ/$SES
mkdir -p $OUT && cd $OUT
RUNS=( $(ls /home/chuddy/dev/research/inverse-DOC/data/nki/site-nki/$SUBJ/$SES/func/*ce-mion*_bold.nii.gz | sort -V) )
echo "== $SES: ${#RUNS[@]} runs"

# 1. drop first 2 volumes (as nt_rm 2), motion-correct every run to one base volume
3dbucket -overwrite -prefix vr_base.nii.gz "${RUNS[0]}[2]"
for i in "${!RUNS[@]}"; do r=$((i + 1))
    3dvolreg -overwrite -zpad 1 -base vr_base.nii.gz -1Dfile mot_r$r.1D -prefix vr_r$r.nii.gz "${RUNS[$i]}[2..\$]"
done

# 2. align the anatomy to the EPI base (identical call to the full pipeline)
3dUnifize -overwrite -T2 -input vr_base.nii.gz -prefix vr_base_unif.nii.gz
align_epi_anat.py -anat2epi -anat $AW/${SUBJ}_anat_nsu.nii.gz -suffix _al_junk \
    -epi vr_base_unif.nii.gz -epi_base 0 -epi_strip 3dAutomask -anat_has_skull no \
    -cost lpa+ZZ -giant_move -cmass cmass -feature_size 0.5 -volreg off -tshift off -overwrite

# 3. one combined transform EPI -> template (affine + nonlinear), applied once per run
cat_matvec -ONELINE $AW/${SUBJ}_anat_composite_linear_to_template.1D ${SUBJ}_anat_nsu_al_junk_mat.aff12.1D -I > epi2template.aff12.1D
for i in "${!RUNS[@]}"; do r=$((i + 1))
    3dNwarpApply -overwrite -master $AW/${SUBJ}_anat_warp2std_nsu.nii.gz -dxyz 1.25 \
        -source vr_r$r.nii.gz -nwarp "$AW/${SUBJ}_anat_shft_WARP.nii.gz epi2template.aff12.1D" -prefix tpl_r$r.nii.gz
done

# 4. scale to percent signal, regress drift (polort 4) + motion (demeaned + derivatives) per run, as the full pipeline
for i in "${!RUNS[@]}"; do r=$((i + 1))
    3dTstat -overwrite -prefix mean_r$r.nii.gz tpl_r$r.nii.gz
    3dcalc -overwrite -a tpl_r$r.nii.gz -b mean_r$r.nii.gz -expr 'min(200, a/b*100)*step(a)*step(b)' -prefix scale_r$r.nii.gz
    1d_tool.py -overwrite -infile mot_r$r.1D -demean -write mot_demean_r$r.1D
    1d_tool.py -overwrite -infile mot_r$r.1D -derivative -demean -write mot_deriv_r$r.1D
    3dTproject -overwrite -polort 4 -input scale_r$r.nii.gz -ort mot_demean_r$r.1D -ort mot_deriv_r$r.1D -prefix errts_r$r.nii.gz
done

# 5. region time series + FC (same 3dNetCorr call as the full pipeline)
3dTcat -overwrite -prefix errts_all.nii.gz $(for i in "${!RUNS[@]}"; do echo errts_r$((i + 1)).nii.gz; done)
3dresample -overwrite -rmode NN -master errts_all.nii.gz -input $ATLAS -prefix rm82.nii.gz
3dNetCorr -overwrite -allow_roi_zeros -push_thru_many_zeros -fish_z -ts_out -inset errts_all.nii.gz -in_rois rm82.nii.gz -prefix ${SUBJ}_RM82_quick
echo "++ FINISHED quick screen: $SES"
