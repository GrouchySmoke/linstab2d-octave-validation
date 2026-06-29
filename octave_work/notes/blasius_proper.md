# Blasius proper LinStab2D Octave run

Status: passed.

Run:
- Wrapper: octave_work/run_blasius_proper.m
- Launcher: octave_work/launch_blasius_proper.m
- Grid: nx=300, ny=100
- Re = 6e5
- Ma = 0.3
- omega = 60
- nEig = 3

Outputs:
- octave_work/results/blasius_proper.mat
- figs/blasius_proper_grid.png
- figs/blasius_bl_reference_style.png

Notes:
- Modes sorted by descending gain after resolvent solve.
- Mode grid uses divergent blue-white-red colormap with symmetric caxis.
- Plot formatting is Octave-side only; no operator/physics modifications.
- Qualitative agreement with LinStab2D paper Fig. 6: upstream/near-wall forcing and downstream TS-wave response.
