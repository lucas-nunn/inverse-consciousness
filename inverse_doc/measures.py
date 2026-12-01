import numpy as np
from scipy.signal import butter, detrend, filtfilt, hilbert, periodogram
from vbi.feature_extraction.features import get_fcd, km_order

BAND = (0.04, 0.07)


def bandpass(x, tr):
    b, a = butter(2, [f * 2 * tr for f in BAND], btype="band")
    return filtfilt(b, a, detrend(x, axis=-1), axis=-1)


def peak_frequency(x, tr):
    f, p = periodogram(bandpass(x, tr), fs=1 / tr, axis=-1)
    band = (f >= BAND[0]) & (f <= BAND[1])
    return f[band][p[:, band].argmax(1)]


def measures(x, tr):
    x = bandpass(x, tr)
    fc = np.corrcoef(x)[np.triu_indices(len(x), 1)]
    fcd = get_fcd(x, TR=1, win_len=round(60 / tr))["full"]
    fcd = fcd[np.triu_indices(len(fcd), 1)]
    r = km_order(np.angle(hilbert(x)), avg=False)
    return dict(fc_mean=fc.mean(), fc_sd=fc.std(), fcd_mean=fcd.mean(), fcd_sd=fcd.std(), sync=r.mean(), metastability=r.std())
