# Jet LinStab2D Octave smoke run

Status: passed.

Purpose:
- Generate a trusted LinStab2D reference for the Ma 0.9 axisymmetric jet case.
- Use this as a validation target for Resolvant jet KH resolvent modes.

Wrapper:
- octave_work/run_jet_octave.m
- octave_work/launch_jet.m

Smoke settings:
- Baseflow: BaseFlows/M09jet.mat
- Case: axisymmetric jet
- St ≈ 0.39
- omega ≈ 2.4504
- nEig = 3
- nx = 150
- ny = 50

Observed runtime:
- Operator assembly: ~103 s
- Dirichlet BC application: ~1 s
- LU factorization: ~107 s
- SVD/eigs phase: dominant runtime
- Completed wall time: ~35:02.50
- CPU: ~122%
- Max RSS: ~10.95 GB

Implementation notes:
- Jet example returns [S,U,V] from resolvent.
- S is stored as gains.
- U is stored as responses.
- V is stored as forces.
- Modes are sorted by descending gain immediately after the resolvent call.
- Data is saved immediately after resolvent returns, before plotting/export.
- Cleaned plots use divergent blue-white-red colormap with symmetric limits.

Validation note:
- Plots are qualitatively accurate and usable as LinStab2D jet reference data.
