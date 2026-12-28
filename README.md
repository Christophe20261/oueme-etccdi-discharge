# oueme-etccdi-discharge

MATLAB code for the study "Influence of ETCCDI extreme climate indices on the discharge of the Ouémé River at Bonou (Benin, 1991–2020)".

> **Draft. Keep this repository private until the "To complete" list below is empty.**

## Scripts, in order of use

| Script (`code/`) | Purpose |
|---|---|
| `Code_finale_calcul_indices_precipitations.m` | Annual precipitation indices, by station |
| `Code_finale_calcul_indices_temperatures.m` | Annual temperature indices, by station |
| `Percentiles_debits.m` | Annual discharge quantiles Q5, Q50 and Q95 |
| `Relations_Debits_indices.m` | Spearman correlations and heatmap (uses `plot_heatmap.m`) |
| `Standardisation.m` | Standardised series used by the wavelet scripts |
| `Autocorrelation.m` | Lag-1 autocorrelation coefficients |
| `Scalogrammes.m` | Continuous wavelet transform and global spectra |
| `XWT_WTC.m` | Cross-wavelet transform and wavelet coherence |

## Requirements

- MATLAB with the Statistics and Machine Learning Toolbox and the Signal Processing Toolbox
- The cross-wavelet and wavelet coherence toolbox of Grinsted et al. (2004), which provides `xwt` and `wtc`. It is not included here.

Run `addpath(genpath('code'))` before using the scripts.

## Data

The input data are not included. Daily rainfall and temperature come from Météo-Bénin and daily discharge at Bonou from the Direction Générale de l'Eau (DGEau). Access must be requested from these institutions.

## Processing notes

- Missing daily rainfall values are set to 0 before the indices are computed.
- Percentile thresholds use an 11-day window centred on each calendar day.

## To complete before publication

- [ ] Origin of the 2015–2020 daily maximum and minimum temperatures at Parakou and Savè: state whether they are observed or reconstructed, describe the method, and add the script that was used.
- [ ] Code for the basin interpolation (IDW) and the maps
- [ ] Code for the Shapiro–Wilk test
- [ ] Authors, licence and citation of the article

## Third-party code

The files in `code/third_party/` are not ours. Wavelet software was provided by C. Torrence and G. Compo, and is available at http://paos.colorado.edu/research/wavelets/. Their copyright notices are kept in the files.

- Torrence, C., Compo, G.P. (1998). A practical guide to wavelet analysis. *Bulletin of the American Meteorological Society*, 79, 61–78.
- Grinsted, A., Moore, J.C., Jevrejeva, S. (2004). Application of the cross wavelet transform and wavelet coherence to geophysical time series. *Nonlinear Processes in Geophysics*, 11, 561–566.
