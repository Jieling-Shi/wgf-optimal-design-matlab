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
plot_opts.ylabelText = '$\log\det(M_{\rho_t})$';
plot_opts.titleText = 'D-optimal Design (ball)';
plot_opts.wgf_moving_average_window = 1;
plot_opts.pso_moving_average_window = 1;
run_compare_job('D', 'linear_ball_5', 1000, plot_opts);
