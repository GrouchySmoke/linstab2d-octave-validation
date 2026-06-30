repo = fileparts(fileparts(mfilename("fullpath")));
cd(repo);

source(fullfile(repo, "octave_work", "setup_linstab2d_octave.m"));

fprintf("\n==============================\n");
fprintf("RUNNING JET OCTAVE WRAPPER\n");
fprintf("==============================\n\n");

source(fullfile(repo, "octave_work", "run_jet_octave.m"));
