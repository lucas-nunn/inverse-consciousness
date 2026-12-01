from pathlib import Path

import numpy as np
import pandas as pd

DATA = Path(__file__).resolve().parents[1] / "data"


def interpolate_zeros(x):
    keep = np.abs(x).sum(0) > 0
    t = np.arange(x.shape[1])
    return np.array([np.interp(t, t[keep], r[keep]) for r in x])


def netts(path):
    x = np.loadtxt(path)
    labels = [int(l.split("#")[1].split()[0]) for l in open(str(path).replace(".netts", ".roidat")) if not l.lstrip().startswith("#")]
    return pd.DataFrame(x.T, columns=labels)


def ds006623(n_vols=375):
    root = DATA / "ds006623/derivatives"
    func = lambda s, task, run: next((root / "xcp_d_without_GSR_bandpass_output" / s / "func").glob(
        f"{s}_task-{task}_run-{run}_*seg-4S256Parcels_stat-mean_timeseries.tsv"), None)
    timing = pd.read_csv(root / "LOR_ROR_Timing.csv", na_values="N/A").set_index("Subject")
    series = {}
    for s, (lor, ror) in timing.iterrows():
        runs = {r: pd.read_csv(f, sep="\t") for r in (1, 2, 3, 4) if (f := func(s, "imagery", r))}
        segments = {"awake": runs[1], "sedated": runs[2][:int(lor)], "recovery": runs.get(4),
                    "unresponsive": max(runs[2][int(lor):], runs[3][:None if np.isnan(ror) else int(ror)], key=len)}
        series.update({(s, state): x for state, x in segments.items() if x is not None and len(x) >= n_vols})
    names = sorted(set.intersection(*(set(x.columns[x.notna().all()]) for x in series.values())), key=list(series.values())[0].columns.get_loc)
    return dict(tr=0.8, names=names, series={k: x[names].to_numpy()[:n_vols].T for k, x in series.items()})


def ds003171(min_kept=0.6):
    roi = DATA / "derivatives/ds003171/roi"
    tables = {p.name: netts(p / f"{p.name}_BN246_000.netts") for p in sorted(roi.glob("sub-*"))}
    names = sorted(set.intersection(*(set(t.columns) for t in tables.values())))
    series = {}
    for s, t in tables.items():
        for k, state in enumerate(["awake", "light", "deep", "recovery"]):
            x = t[names].to_numpy()[k * 256:(k + 1) * 256].T
            if (np.abs(x).sum(0) > 0).mean() >= min_kept:
                series[(s, state)] = interpolate_zeros(x)
    return dict(tr=2.0, names=names, series=series)


def macaque():
    afni = DATA / "derivatives/afni"
    sessions = [("awake", afni / "data_31_pp_roi_nocensor/sub-032145/ses-019"), ("anaesthesia", afni / "data_31_pp_roi_nocensor/sub-032145/ses-018"),
                ("anaesthesia", afni / "data_30_pp_roi/sub-032145/ses-020")]
    series = {}
    for state, d in sessions:
        t = netts(next(d.glob("*RM82*_000.netts")))
        t = t[sorted(t.columns)]
        for r in range(len(t) // 298):
            series[(f"{d.name}_run-{r + 1}", state)] = interpolate_zeros(t.to_numpy()[r * 298:(r + 1) * 298].T)
    return dict(tr=2.0, names=list(t.columns), series=series)


DATASETS = {"ds006623": ds006623, "ds003171": ds003171, "macaque": macaque}
