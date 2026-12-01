# Human ds003171 (propofol; Naci et al. 2018) AFNI pipeline settings. Sourced by every step.
# Recipe: afni_proc.py help "Example 11" (resting state, MNI 2009c, sswarper2, ANATICOR fast), adapted where marked DEVIATION.
PROJECT=/home/chuddy/dev/research/inverse-DOC
BIDS=$PROJECT/data/ds003171
DERIV=$PROJECT/data/derivatives/ds003171
DIR_SSW=$DERIV/ssw                 # sswarper2 outputs per subject
DIR_AP=$DERIV/ap                   # afni_proc results per subject
DIR_ROI=$DERIV/roi                 # Brainnetome ROI time series per subject
LOGS=$DERIV/logs
TEMPLATE=MNI152_2009_template_SSW.nii.gz      # ships with AFNI (~/abin)
ATLAS=$HOME/abin/BN_Atlas_246_1mm.nii.gz      # Brainnetome 246 (Fan et al. 2016 Cereb Cortex): 210 cortical + 36 subcortical incl. 16 thalamic
LEVELS="awake light deep recovery"            # rest runs, in acquisition order (scans.tsv)
# usable first (>= 5 clean min awake AND deep after FD>0.5 censoring; pipeline/ds003171_qc.py), then the rest
SUBJECTS="sub-02CB sub-04SG sub-08VR sub-10JR sub-13CA sub-16RA sub-17EK sub-17NA sub-2525JK sub-27HF sub-30AQ
          sub-04HD sub-08BC sub-19AK sub-19SA sub-22CY sub-22TK"
# Disk safety (added 2026-11-29 after attempt 1 filled the root disk: ~10 GB uncompressed per subject x 17 > 130 GB free)
export AFNI_COMPRESSOR=GZIP       # AFNI writes .BRIK.gz (lossless; read transparently)
MIN_FREE_GB=25                    # run_subject.sh refuses to start a subject below this
