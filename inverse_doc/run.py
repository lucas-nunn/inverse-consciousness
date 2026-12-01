import sys

import numpy as np
import pandas as pd

from datasets import DATA, DATASETS
from hopf import fit, simulate
from measures import bandpass, measures, peak_frequency

for name in sys.argv[1:] or DATASETS:
    out = DATA / "derivatives/consolidated" / name
    out.mkdir(parents=True, exist_ok=True)
    d = DATASETS[name]()
    tr, series = d["tr"], d["series"]
    table = pd.DataFrame([dict(unit=u, state=s, **measures(x, tr)) for (u, s), x in series.items()])
    names = list(table.columns[2:])
    fc = np.mean([np.corrcoef(bandpass(x, tr)) for x in series.values()], 0)
    weights = np.clip(fc - np.eye(len(fc)), 0, None)
    weights *= 0.2 / weights.max()
    omega = 2 * np.pi * np.mean([peak_frequency(x, tr) for x in series.values()], 0)
    n_vols = min(x.shape[1] for x in series.values())
    params = fit(weights, omega, tr, n_vols, dict(zip(series, table[names].to_numpy(float))))
    table[["G", "a"]] = np.array([params[k] for k in series])
    sims = simulate(table[["G", "a"]].to_numpy(), weights, omega, tr, n_vols, 1)
    table[[f"sim_{m}" for m in names]] = [list(measures(x, tr).values()) for x in sims]
    iu = np.triu_indices(len(fc), 1)
    table["fc_r"] = [np.corrcoef(np.corrcoef(bandpass(x, tr))[iu], np.corrcoef(bandpass(y, tr))[iu])[0, 1] for x, y in zip(series.values(), sims)]
    table.to_csv(out / "measures.csv", index=False)
    print(name, table.groupby("state")[names + ["G", "a", "fc_r"] + [f"sim_{m}" for m in names]].median().round(3).T, sep="\n")
    print(pd.Series({m: np.corrcoef(table[m], table[f"sim_{m}"])[0, 1] for m in names}).round(2).to_string())
