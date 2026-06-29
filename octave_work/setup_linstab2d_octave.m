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
