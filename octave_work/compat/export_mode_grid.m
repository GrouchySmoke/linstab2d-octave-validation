function export_mode_grid(prefix)
  if nargin < 1
    prefix = "mode_grid";
  end

  if ~exist("figs", "dir")
    mkdir("figs");
  end

  figs = findall(0, "type", "figure");
  src_fig = [];

  for f = reshape(figs, 1, [])
    nm = "";
    try nm = lower(get(f, "name")); catch, end
    if !isempty(strfind(nm, "forcing")) || !isempty(strfind(nm, "response"))
      src_fig = f;
      break;
    end
  end

  if isempty(src_fig)
    warning("export_mode_grid:no_source", "No forcing/response mode figure found.");
    return;
  end

  axs_all = findall(src_fig, "type", "axes");
  data_ax = [];

  for a = reshape(axs_all, 1, [])
    tag = "";
    try tag = get(a, "tag"); catch, end
    if !strcmp(tag, "colorbar")
      data_ax(end+1) = a;
    end
  end

  data_ax = sort_axes_top_left(data_ax);
  n = min(numel(data_ax), 6);

  hf = figure("visible", "off", ...
              "name", prefix, ...
              "position", [20, 20, 3400, 1500]);

  colormap(diverging_bwr(256));

  % Manual layout: high plot-area fraction.
  x_data = [0.055, 0.540];
  x_cb   = [0.435, 0.920];

  y_row  = [0.710, 0.405, 0.100];

  w_data = 0.355;
  h_data = 0.205;
  w_cb   = 0.012;

  for i = 1:n
    row = ceil(i / 2);
    col = mod(i - 1, 2) + 1;
    mode = row;

    ax = axes("position", [x_data(col), y_row(row), w_data, h_data]);
    clone_field_axis(data_ax(i), ax);

    set(ax, "fontsize", 10);
    set(ax, "box", "on");
    set(ax, "tickdir", "out");
    set(ax, "linewidth", 0.8);

    set(ax, "xtick", 0.2:0.2:1.2);
    set(ax, "ytick", [0, 0.005, 0.01]);
    set(ax, "yticklabel", {"0", "0.005", "0.01"});

    if row == 3
      xlabel(ax, "x", "fontsize", 11);
    else
      set(ax, "xticklabel", []);
    end

    if col == 1
      ylabel(ax, sprintf("mode %d", mode), "fontsize", 11);
    else
      ylabel(ax, "");
      set(ax, "yticklabel", []);
    end

    if row == 1 && col == 1
      title(ax, "forcing u", "interpreter", "none", "fontsize", 15);
    elseif row == 1 && col == 2
      title(ax, "response u", "interpreter", "none", "fontsize", 15);
    else
      title(ax, "");
    end

    cb = colorbar("eastoutside");
    set(cb, "position", [x_cb(col), y_row(row), w_cb, h_data]);
    set(cb, "fontsize", 9);
    compact_colorbar_ticks(cb, ax);
  end

  fname = fullfile("figs", sprintf("%s.png", prefix));
  print(hf, fname, "-dpng", "-r250");
  fprintf("Saved clean 3x2 mode grid %s\n", fname);
  close(hf);
end

function clone_field_axis(src, dst)
  axes(dst);
  hold(dst, "on");

  children = get(src, "children");

  for c = reshape(children, 1, [])
    typ = get(c, "type");

    if strcmp(typ, "surface")
      X = get(c, "xdata");
      Y = get(c, "ydata");
      Z = get(c, "zdata");
      C = get(c, "cdata");
      surface(X, Y, Z, C, "edgecolor", "none");
      view(2);
    elseif strcmp(typ, "image")
      X = get(c, "xdata");
      Y = get(c, "ydata");
      C = get(c, "cdata");
      imagesc(X, Y, C);
      set(dst, "ydir", "normal");
    end
  end

  axis(dst, "tight");
  shading interp;

  vmax = axis_cmax(dst);
  if vmax > 0
    caxis(dst, [-vmax, vmax]);
  end

  xlim(dst, get(src, "xlim"));
  ylim(dst, get(src, "ylim"));

  hold(dst, "off");
end

function vmax = axis_cmax(a)
  vmax = 0;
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
end

function compact_colorbar_ticks(cb, ax)
  lim = caxis(ax);
  vmax = max(abs(lim));

  if vmax <= 0
    return;
  end

  ticks = [-vmax, 0, vmax];

  labels = {
    sprintf("%.1e", -vmax), ...
    "0", ...
    sprintf("%.1e", vmax)
  };

  try
    set(cb, "ytick", ticks);
    set(cb, "yticklabel", labels);
  catch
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

  [~, idx] = sortrows([-pos(:,1), pos(:,2)]);
  axs = axs(idx);
end
