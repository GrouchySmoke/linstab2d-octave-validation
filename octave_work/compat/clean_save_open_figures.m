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
    fig_name = "";
    try
      fig_name = get(f, "name");
    catch
    end

    lower_name = lower(fig_name);
    is_mode_fig = !isempty(strfind(lower_name, "forcing")) || ...
                  !isempty(strfind(lower_name, "response modes"));

    figure(f);

    if is_mode_fig
      set(f, "position", [20, 20, 3600, 1800]);
      colormap(diverging_bwr(256));
      clean_layout_mode_figure(f);
    else
      set(f, "position", [60, 60, 2200, 1400]);
      clean_layout_generic_figure(f);
    end

    set(f, "paperpositionmode", "auto");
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

function clean_layout_mode_figure(f)
  axs_all = findall(f, "type", "axes");

  data_ax = [];
  cb_ax = [];

  for a = reshape(axs_all, 1, [])
    tag = "";
    try tag = get(a, "tag"); catch, end

    if strcmp(tag, "colorbar")
      cb_ax(end+1) = a;
    else
      data_ax(end+1) = a;
    end
  end

  data_ax = sort_axes_top_left(data_ax);
  cb_ax   = sort_axes_top_left(cb_ax);

  % Three rows, two columns. Wide, low panels.
  x_data = [0.075, 0.565];
  x_cb   = [0.455, 0.945];
  y_row  = [0.705, 0.390, 0.075];

  w_data = 0.355;
  h_data = 0.205;
  w_cb   = 0.016;

  n = min(numel(data_ax), 6);

  for i = 1:n
    row = ceil(i / 2);
    col = mod(i - 1, 2) + 1;

    a = data_ax(i);

    try
      set(a, "position", [x_data(col), y_row(row), w_data, h_data]);
      set(a, "fontsize", 13);
      set(a, "box", "on");
      set(a, "tickdir", "out");
      set(a, "linewidth", 1.0);
      xlabel(a, "x", "fontsize", 14);
      ylabel(a, "y", "fontsize", 14);

      % Symmetric divergent limits around zero.
      vmax = axis_cmax(a);
      if vmax > 0
        caxis(a, [-vmax, vmax]);
      end
    catch
    end

    if i <= numel(cb_ax)
      c = cb_ax(i);
      try
        set(c, "position", [x_cb(col), y_row(row), w_cb, h_data]);
        set(c, "fontsize", 12);
        set(c, "box", "on");
      catch
      end
    end
  end

  clean_all_text(f, 18);
end

function clean_layout_generic_figure(f)
  axs = findall(f, "type", "axes");

  for a = reshape(axs, 1, [])
    try
      set(a, "fontsize", 13);
      set(a, "box", "on");
      set(a, "tickdir", "out");
      set(a, "linewidth", 1.0);
      set(a, "looseinset", max(get(a, "tightinset"), 0.04));
    catch
    end
  end

  clean_all_text(f, 16);
end

function vmax = axis_cmax(a)
  vmax = 0;
  try
    children = get(a, "children");

    for c = reshape(children, 1, [])
      typ = get(c, "type");
      if strcmp(typ, "surface") || strcmp(typ, "image")
        C = get(c, "cdata");
        C = C(isfinite(C));
        if !isempty(C)
          vmax = max(vmax, max(abs(C(:))));
        end
      end
    end
  catch
    vmax = 0;
  end
end

function axs = sort_axes_top_left(axs)
  if isempty(axs)
    return;
  end

  pos = zeros(numel(axs), 2);

  for i = 1:numel(axs)
    p = get(axs(i), "position");
    pos(i, :) = [p(2), p(1)];
  end

  % Sort top-to-bottom, then left-to-right.
  [~, idx] = sortrows([-pos(:,1), pos(:,2)]);
  axs = axs(idx);
end

function clean_all_text(f, fs)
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
      set(t, "fontsize", fs);
      set(t, "fontweight", "normal");
    catch
    end
  end
end

function s = clean_latexish_string(s)
  if !ischar(s)
    return;
  end

  s = strrep(s, "$", "");
  s = strrep(s, "\rho", "rho");
  s = strrep(s, "\mu", "mu");
  s = strrep(s, "\theta", "theta");
  s = strrep(s, "\omega", "omega");
  s = strrep(s, "\sigma", "sigma");

  s = regexprep(s, '\^\{\(([0-9]+)\)\}', ' mode $1');
  s = regexprep(s, '_\{([^}]*)\}', '_$1');

  s = strrep(s, "f_u", "forcing u");
  s = regexprep(s, '^u mode ([0-9]+)$', 'response u mode $1');

  s = regexprep(s, '\s+', ' ');
end
