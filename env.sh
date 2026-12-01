# Source this from the project root:  source env.sh
# Puts AFNI on PATH for this shell only (no changes to ~/.zshrc).
export PATH="$HOME/abin:$PATH"
export AFNI_PLUGINPATH="$HOME/abin"
export OMP_NUM_THREADS="${OMP_NUM_THREADS:-8}"      # AFNI 3dQwarp etc. are OpenMP-parallel
export AFNI_NIFTI_TYPE_WARN=NO
export AFNI_DONT_LOGFILE=YES                         # don't write ~/.afni.log
