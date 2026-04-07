clear; clc; close all;

script_path = mfilename('fullpath');
if isempty(script_path)
    try
        script_path = matlab.desktop.editor.getActiveFilename;
    catch
    end
end
if isempty(script_path)
    error('Cannot determine script path.');
end

package_root = fileparts(fileparts(fileparts(script_path)));
addpath(package_root);
startup;

plot_opts = struct();
plot_opts.ylabelText = '$\min_{1 \leq j \leq m}\{-[M_{\rho_t}^{-1}]_{jj}\}$';
plot_opts.titleText = 'Orthogonal Quadratic Model ($k=5$, cube)';
plot_opts.yLimits = [-1.38, -0.95];
plot_opts.wgf_moving_average_window = 1;
plot_opts.pso_moving_average_window = 1;
run_compare_job('SP', 'orth_linear_cube_5', 1000, plot_opts);
