#!/usr/bin/env bash
set -euo pipefail

mkdir -p octave_work/compat logs figs octave_work/results

# MATLAB compatibility shim: MATLAB has fields(), Octave generally wants fieldnames().
cat > octave_work/compat/fields.m <<'EOM'
function names = fields(s)
  names = fieldnames(s);
end
EOM

# Save every currently open figure. Harmless if none are open.
cat > octave_work/compat/save_open_figures.m <<'EOM'
function save_open_figures(prefix)
  if nargin < 1
    prefix = "figure";
  end

  outdir = "figs";
  if ~exist(outdir, "dir")
    mkdir(outdir);
  end

  figs = findall(0, "type", "figure");
  for k = 1:numel(figs)
    f = figs(k);
    fname = fullfile(outdir, sprintf("%s_%02d.png", prefix, k));
    try
      print(f, fname, "-dpng", "-r200");
      fprintf("Saved %s\n", fname);
    catch err
      warning("save_open_figures:save_failed", ...
              "Could not save figure %d: %s", k, err.message);
    end
  end
end
EOM

# Clean setup script.
cat > octave_work/setup_linstab2d_octave.m <<'EOM'
more off
dbstop if error

repo = fileparts(fileparts(mfilename("fullpath")));
cd(repo);

addpath(genpath(repo));
addpath(fullfile(repo, "octave_work", "compat"), "-begin");

% Keep runtime logs readable. Re-enable specific warnings only when debugging syntax.
warning("off", "Octave:language-extension");
warning("off", "Octave:array-as-logical");
warning("off", "Octave:implicit-conversion");
warning("off", "Octave:mixed-string-concat");
warning("off", "Octave:missing-semicolon");

try
  graphics_toolkit("qt");
catch
  try
    graphics_toolkit("gnuplot");
  catch
  end
end

fprintf("Running GNU Octave %s\n", OCTAVE_VERSION);
fprintf("Repo root: %s\n", repo);

% These are optional for current examples. Load only if installed.
for p = {"io", "datatypes", "statistics"}
  try
    pkg("load", p{1});
    fprintf("Loaded package: %s\n", p{1});
  catch
    fprintf("Package not loaded: %s\n", p{1});
  end
end
EOM

# Stable launcher.
cat > octave_work/launch_blasius.m <<'EOM'
repo = fileparts(fileparts(mfilename("fullpath")));
cd(repo);

source(fullfile(repo, "octave_work", "setup_linstab2d_octave.m"));

fprintf("\n==============================\n");
fprintf("RUNNING BLASIUS OCTAVE WRAPPER\n");
fprintf("==============================\n\n");

source(fullfile(repo, "octave_work", "run_blasius_octave.m"));
EOM

# Start from the original example, then patch only the wrapper.
cp example_1_Blasius.m octave_work/run_blasius_octave.m

# Add banner.
sed -i '1i fprintf("\\n--- inside run_blasius_octave.m ---\\n");' octave_work/run_blasius_octave.m

# Smoke grid and one mode. Restore later.
perl -0pi -e 's/nEig\s*=\s*3\s*;/nEig            = 1;/' octave_work/run_blasius_octave.m
perl -0pi -e 's/nx\s*=\s*300\s*;/nx              = 80;/' octave_work/run_blasius_octave.m
perl -0pi -e 's/ny\s*=\s*100\s*;/ny              = 40;/' octave_work/run_blasius_octave.m

# Save baseflow figure right after plotFlow(...) if present.
perl -0pi -e 's/(plotFlow\([^\n]*\);\n)/$1    save_open_figures("blasius_baseflow");\n/s' octave_work/run_blasius_octave.m

# Save computed resolvent data immediately after the resolvent call.
perl -0pi -e 's/(\[gains,responses,forces\]\s*=\s*resolvent\([^\n]*\);\n)/$1save("-mat7-binary", "octave_work\/results\/blasius_smoke.mat", "gains", "responses", "forces", "omega", "baseFlow", "mesh");\nfprintf("Saved octave_work\/results\/blasius_smoke.mat\\n");\n/s' octave_work/run_blasius_octave.m

# Make mode plotting robust: replace hard-coded loop count if present.
perl -0pi -e 's/for\s+i\s*=\s*1\s*:\s*nEig/nPlot = min([nEig, size(forces,2), size(responses,2)]);\nfor i = 1:nPlot/g' octave_work/run_blasius_octave.m
perl -0pi -e 's/for\s+ii\s*=\s*1\s*:\s*nEig/nPlot = min([nEig, size(forces,2), size(responses,2)]);\nfor ii = 1:nPlot/g' octave_work/run_blasius_octave.m
perl -0pi -e 's/for\s+i\s*=\s*1\s*:\s*3/nPlot = min([3, size(forces,2), size(responses,2)]);\nfor i = 1:nPlot/g' octave_work/run_blasius_octave.m
perl -0pi -e 's/for\s+ii\s*=\s*1\s*:\s*3/nPlot = min([3, size(forces,2), size(responses,2)]);\nfor ii = 1:nPlot/g' octave_work/run_blasius_octave.m

# Save final plots if the script reaches the end.
cat >> octave_work/run_blasius_octave.m <<'EOM'

save_open_figures("blasius_final");
fprintf("--- Blasius Octave wrapper completed ---\n");
EOM

