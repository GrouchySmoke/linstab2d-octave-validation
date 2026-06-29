repo = fileparts(fileparts(mfilename("fullpath")));
cd(repo);

source(fullfile(repo, "octave_work", "setup_linstab2d_octave.m"));

fprintf("\n==============================\n");
fprintf("RUNNING BLASIUS PROPER OCTAVE RUN\n");
fprintf("==============================\n\n");

source(fullfile(repo, "octave_work", "run_blasius_proper.m"));
