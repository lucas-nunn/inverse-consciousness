"""Warp TVB macaque RM82 labels (F99) -> NMT v2.1 sym 0.5 mm, using RheMAP precomputed ANTs warp.
Run: uv run --with antspyx --with nibabel python pipeline/warp_rm82_to_nmt.py
Inputs (data/): tvb_macaque/RM_inF99.nii.gz, templates/RheMAP/*, templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm/
Outputs: data/atlas/RM82_in_NMT_v2.1_sym_05mm.nii.gz (+ QC printed)
NB: uses RM_inF99's OWN header (validated: right labels at +x, matches TVB surface); RheMAP F99 header is x-mirrored vs RM.
"""
import ants, nibabel as nib, numpy as np
D = "data/"
nmt   = ants.image_read(D + "templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm/NMT_v2.1_sym_05mm_SS.nii.gz")
warp  = D + "templates/RheMAP/F99_to_NMTv2.0-0.5mm-sym_CompositeWarp.nii.gz"

# Check 1: reproduce RheMAP's own F99-in-NMT image (validates direction/usage of the warp)
f99   = ants.image_read(D + "templates/RheMAP/F99_struct_brain.nii.gz")
mine  = ants.apply_transforms(fixed=nmt, moving=f99, transformlist=[warp], interpolator="linear").numpy()
ref   = ants.image_read(D + "templates/RheMAP/F99_in_NMTv2.0-0.5mm-sym_composite.nii.gz").numpy()
m = (ref > 0) | (mine > 0)
print(f"CHECK1 corr(my warped F99, RheMAP F99_in_NMT) = {np.corrcoef(mine[m], ref[m])[0,1]:.4f}")

# Warp labels (nearest-label interpolation)
rm  = ants.image_read(D + "tvb_macaque/RM_inF99.nii.gz")
out = ants.apply_transforms(fixed=nmt, moving=rm, transformlist=[warp], interpolator="genericLabel")
o = D + "atlas/RM82_in_NMT_v2.1_sym_05mm.nii.gz"
# save with NMT header via nibabel, integer dtype
ref_img = nib.load(D + "templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm/NMT_v2.1_sym_05mm_SS.nii.gz")
lab = np.rint(out.numpy()).astype(np.int16)
hdr = ref_img.header.copy(); hdr.set_data_dtype(np.int16)
nib.save(nib.Nifti1Image(lab, ref_img.affine, hdr), o)
print("saved", o)

# Check 2: hemisphere agreement with CHARM level 1 (RH ROIs offset +500 in NMT v2.1)
ch = np.asarray(nib.load(D + "templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm/CHARM_in_NMT_v2.1_sym_05mm.nii.gz").dataobj)
ch = ch.reshape(ch.shape[:3] + (-1,))[..., 0]     # CHARM level 1 (file is X,Y,Z,1,6)
both = (lab > 0) & (ch > 0)
rm_right = (lab >= 2) & (lab <= 42); ch_right = ch >= 500
agree = (rm_right[both] == ch_right[both]).mean()
print(f"CHECK2 hemisphere agreement RM82 vs CHARM: {agree:.4f}  (overlap voxels {both.sum()})")
# Coverage
u = np.unique(lab[lab > 0]); print(f"labels present: {u.size}/82")
brain = np.asarray(ref_img.dataobj) > 0; cort = np.asarray(nib.load(D + "templates/NMT_v2.1_sym/NMT_v2.1_sym_05mm/NMT_v2.1_sym_05mm_GM_cortical_mask.nii.gz").dataobj) > 0
print(f"frac RM82 voxels inside NMT brain: {(lab>0)[brain].sum()/(lab>0).sum():.3f}; frac NMT cortical GM covered by RM82: {(lab>0)[cort].mean():.3f}")
