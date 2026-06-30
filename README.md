# LinStab2D Octave Validation Targets

This repository contains an Octave-compatible validation workflow built around LinStab2D reference cases.

Purpose:
- Run selected LinStab2D validation cases under GNU Octave.
- Generate reference data for validating an independent PETSc/SLEPc-based resolvent-analysis solver.
- Preserve reproducible Blasius boundary-layer and axisymmetric jet benchmark workflows.

Current validation cases:
- Blasius boundary layer / TS-wave resolvent response
- Mach 0.9 axisymmetric jet / KH-wavepacket resolvent response

Notes:
- This is not intended to replace the original LinStab2D project.
- LinStab2D is used here as a trusted numerical reference.
- Octave compatibility wrappers, plotting cleanup, and safe output saving are added for validation use.
- Generated outputs such as logs, figures, and `.mat` result files are intentionally not tracked by default.

Primary workflow files:
- `octave_work/setup_linstab2d_octave.m`
- `octave_work/run_blasius_proper.m`
- `octave_work/launch_blasius_proper.m`
- `octave_work/run_jet_octave.m`
- `octave_work/launch_jet.m`
- `octave_work/compat/`
- `octave_work/notes/`

Validation role:
- LinStab2D validates the numerical/physical target.
- The downstream solver is validated against these reference mode shapes, gains, and qualitative flow structures.
