function clean_save_open_figures(prefix)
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

    % Big canvases. Octave subplot/colorbar needs brute-force real estate.
    axs = findall(f, "type", "axes");
    n_axes = numel(axs);

    if n_axes >= 8
      set(f, "position", [50, 50, 1800, 1200]);
    elseif n_axes >= 4
      set(f, "position", [80, 80, 1500, 1000]);
    else
      set(f, "position", [120, 120, 1100, 750]);
    end

    set(f, "paperpositionmode", "auto");

    % Axes cleanup.
    for a = reshape(axs, 1, [])
      try
        set(a, "fontsize", 14);
        set(a, "box", "on");
        set(a, "tickdir", "out");
        set(a, "linewidth", 1.0);
        set(a, "looseinset", max(get(a, "tightinset"), 0.04));
      catch
      end
    end

    % Text cleanup: strip MATLAB latex-ish title garbage.
    txt = findall(f, "type", "text");
    for t = reshape(txt, 1, [])
      try
        s = get(t, "string");
        if iscell(s)
          for j = 1:numel(s)
            s{j} = clean_latexish_string(s{j});
          end
        else
          s = clean_latexish_string(s);
        end
        set(t, "string", s);
        set(t, "interpreter", "none");
        set(t, "fontsize", max(get(t, "fontsize"), 14));
      catch
      end
    end

    drawnow();

    fname = fullfile(outdir, sprintf("%s_%02d.png", prefix, k));
    try
      print(f, fname, "-dpng", "-r250");
      fprintf("Saved cleaned %s\n", fname);
    catch err
      warning("clean_save_open_figures:save_failed", ...
              "Could not save figure %d: %s", k, err.message);
    end
  end
end

function s = clean_latexish_string(s)
  if ~ischar(s)
    return;
  end

  s = strrep(s, "$", "");
  s = strrep(s, "\rho", "rho");
  s = strrep(s, "\theta", "theta");
  s = strrep(s, "\omega", "omega");
  s = strrep(s, "\sigma", "sigma");

  % f_u^{(1)} -> f_u mode 1
  s = regexprep(s, "\^\{\(([0-9]+)\)\}", " mode $1");

  % u^{(1)} -> u mode 1
  s = regexprep(s, "\^\{([0-9]+)\}", "^$1");

  % f_{u} -> f_u
  s = regexprep(s, "_\{([^}]*)\}", "_$1");

  % remove accidental doubled whitespace
  s = regexprep(s, "\s+", " ");
end
