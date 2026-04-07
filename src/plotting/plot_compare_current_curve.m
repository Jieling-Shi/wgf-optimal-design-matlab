function fig_handle = plot_compare_current_curve(wgf_curve, pso_curve, plot_opts)
% PLOT_COMPARE_CURRENT_CURVE Plot aligned retained-method and PSO current objective curves.

if nargin < 3
    plot_opts = struct();
end

plot_opts = local_apply_defaults(plot_opts);

wgf_curve = wgf_curve(:);
pso_curve = pso_curve(:);

if numel(wgf_curve) ~= numel(pso_curve)
    error('plot_compare_current_curve: curves must have the same aligned length.');
end

wgf_plot_curve = moving_average_curve(wgf_curve, plot_opts.wgf_moving_average_window);
pso_plot_curve = moving_average_curve(pso_curve, plot_opts.pso_moving_average_window);
t = (1:numel(wgf_plot_curve)).';

fig_handle = figure;
set(fig_handle, 'Units', 'centimeters', 'Position', [2 2 plot_opts.figW plot_opts.figH]);

p1 = plot(t, pso_plot_curve, '--^', 'LineWidth', plot_opts.lineWidth); hold on;
p2 = plot(t, wgf_plot_curve, '-o', 'LineWidth', plot_opts.lineWidth);

p1.MarkerIndices = 1:plot_opts.markerStep:numel(t);
p2.MarkerIndices = 1:plot_opts.markerStep:numel(t);

grid on;
box on;
xlabel(plot_opts.xlabelText, 'Interpreter', 'latex');
ylabel(plot_opts.ylabelText, 'Interpreter', 'latex');
title(plot_opts.titleText, 'Interpreter', 'latex');
legend({'PSO', plot_opts.methodLabel}, 'Interpreter', 'latex', 'Location', plot_opts.legendLocation);
set(gca, 'FontName', 'Times New Roman', 'FontSize', plot_opts.fontSize);
if ~isempty(plot_opts.yLimits)
    ylim(plot_opts.yLimits);
end

if ~isempty(plot_opts.outputPdfPath)
    save_figure_pdf(fig_handle, plot_opts.outputPdfPath, plot_opts.figW, plot_opts.figH);
end
end

function plot_opts = local_apply_defaults(plot_opts)
defaults = struct();
defaults.figW = 8.5;
defaults.figH = 6.0;
defaults.lineWidth = 1.8;
defaults.markerStep = 100;
defaults.fontSize = 10;
defaults.xlabelText = 'Iteration $t$';
defaults.ylabelText = 'Objective value';
defaults.titleText = 'PSO vs CWSA';
defaults.methodLabel = 'CWSA';
defaults.legendLocation = 'southeast';
defaults.outputPdfPath = '';
defaults.wgf_moving_average_window = 1;
defaults.pso_moving_average_window = 1;
defaults.yLimits = [];

fields = fieldnames(defaults);
for k = 1:numel(fields)
    name = fields{k};
    if ~isfield(plot_opts, name) || isempty(plot_opts.(name))
        plot_opts.(name) = defaults.(name);
    end
end
end
