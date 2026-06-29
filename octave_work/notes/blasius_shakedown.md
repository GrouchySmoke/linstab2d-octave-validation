# Blasius Octave shakedown

Status: passed.

What works:
- Octave 11.3 launches repo cleanly.
- `example_1_Blasius.m` wrapper runs from `octave_work/run_blasius_octave.m`.
- Mesh creation works.
- Mesh deformation works.
- Sutherland viscosity setup works.
- Linear operator construction works.
- Dirichlet BC application works.
- Resolvent LU/eigs path works.
- Figures save through Octave compatibility helper.

Known cosmetic issues:
- Plot label formatting is patched by stripping MATLAB/LaTeX-ish strings.
- Some generated filenames/titles are ugly but usable.
- Figures are acceptable for inspection, not publication.

Do not trust:
- Exact gains from smoke grid.
- Aesthetic formatting.
- Full paper reproduction until restored grid is run.

Next:
- Repeat same workflow for `example_2_Jet.m`.
