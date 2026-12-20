# README - WD-GWS Analysis Script (DemoProgram.m)

## OVERVIEW

DemoProgram.m replicates the Water Depth (WD / WL) vs. GRACE Groundwater Storage (GWS) regression and diagnostic analysis for RIMAS Well 27888 (Guarani Aquifer, Rank 3 in Table 1).

## HOW TO RUN

1. Place DemoProgram.m and all helper .m files in the same folder (or on the MATLAB path).
2. Place your data files inside a subfolder named after the well ID (see note below).
3. Run DemoProgram.m in MATLAB.

## NOTE ON DIRECTORY NAME

In DemoProgram.m, the variable `cht` is set to '27888', so the program looks for data inside a subfolder named `27888` (for example, `<working_directory>\27888`). If your folder is named `2788` instead, update `cht = '27888';` in DemoProgram.m or rename the folder to `27888`.

## CALLING FUNCTIONS (.m files)

### readRIMAS.m (internal function name: readRIMAS_output)

Reads the Excel file `RimasWeb_Exportacao_Dados_Nivel_Dagua.xls` from `<wd>\<cht>`. Assumes 3 header rows, dates in column 2 (mmm/dd/yy), and water levels in column 4. Returns a two-column matrix `[datenum, water_level (m)]`. Uses Windows-style backslash paths.

### readGRACE_GWS.m (internal function name: readGrace_xls)

Reads the Excel file `<cht>gws.xlsx` from `<wd>\<cht>`. Extracts the specified data column (column 13, GWS_tavg, divided by 10) and dates from column 2 (mmm/dd/yy). Returns a two-column matrix `[datenum, Delta_GWS (cm)]`. Optional plot is controlled by `iplot`.

### PickData.m

Pairs the water-level (WL) and GRACE-GWS (TWT) time series over the window `[ti, tf]`. For each GWS timestamp, finds the nearest WL observation within `gapWL` days (2 in DemoProgram.m). Flags large gaps in TWT exceeding `gapTWT` days (450 in DemoProgram.m) as NaN. Returns the paired matrix `[datenum, WL (m), Delta_GWS (cm)]`, plus the filtered WL and TWT series.

### NSEKGEPBIAS.m

Wrapper function that computes model efficiency metrics from observed data (Fr) and modeled data (Ffit). Calls `ModelEfficiency.m` and `PBIAS.m`. The residual input `mRes` is kept for backward compatibility and is not currently used.

### ModelEfficiency.m

Removes any NaN pairs and computes Nash-Sutcliffe Efficiency (NSE) and Kling-Gupta Efficiency (KGE) from observed and simulated vectors.

### PBIAS.m (internal function name: pbias)

Removes any NaN pairs and computes Percent Bias (PBIAS) as `100 * sum(sim - obs) / sum(obs)`.

## NOTES

- In DemoProgram.m, the header comments still list the old internal names.
- Both readRIMAS.m and readGRACE_GWS.m use Windows-style backslash ('\') path separators and MATLAB's `xlsread` function.
