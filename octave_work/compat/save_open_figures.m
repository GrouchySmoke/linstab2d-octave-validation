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
