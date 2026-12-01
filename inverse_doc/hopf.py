import numpy as np
import torch
from sbi.utils import BoxUniform
from vbi.models.cupy.ghb import GHB_sde
from vbi.sbi_inference import Inference

from measures import measures

PRIOR = BoxUniform(low=torch.tensor([0.0, -1.0]), high=torch.tensor([3.0, 0.05]))


def simulate(theta, weights, omega, tr, n_vols, seed):
    model = GHB_sde(dict(weights=weights, G=theta[:, 0], eta=np.tile(theta[:, 1], (len(weights), 1)), omega=omega, sigma=0.02,
                         dt=0.01, t_cut=60.0, t_end=60.0 + (n_vols + 1) * tr, decimate=round(tr / 0.01), num_sim=len(theta),
                         engine="gpu", dtype="float32", seed=seed))
    return model.run(verbose=False)["bold"][:, :n_vols].transpose(2, 0, 1)


def fit(weights, omega, tr, n_vols, observed, n_sims=3000, batch=250):
    theta = PRIOR.sample((n_sims,)).numpy()
    x = np.array([list(measures(b, tr).values())
                  for s in range(0, n_sims, batch) for b in simulate(theta[s:s + batch], weights, omega, tr, n_vols, s)])
    ok = np.isfinite(x).all(1)
    posterior = Inference().train(torch.tensor(theta[ok], dtype=torch.float32), torch.tensor(x[ok], dtype=torch.float32), PRIOR,
                                  density_estimator="maf")
    sample = lambda v: Inference.sample_posterior(torch.tensor(v, dtype=torch.float32), 1000, posterior).numpy()
    return {k: np.median(sample(v), 0) for k, v in observed.items()}
