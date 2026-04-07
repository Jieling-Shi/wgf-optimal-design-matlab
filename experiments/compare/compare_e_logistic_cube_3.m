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
plot_opts.ylabelText = '$\lambda_{\min}(M_{\rho_t})$';
plot_opts.titleText = 'Logistic Model ($r=3$)';
plot_opts.wgf_moving_average_window = 10;
plot_opts.pso_moving_average_window = 1;
run_compare_job('E', 'logistic_cube_3', 1000, plot_opts);
