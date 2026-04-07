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

script_dir = fileparts(script_path);
package_root = fileparts(script_dir);
addpath(package_root);
startup;
problem = load_problem_definition('spopt', 'orth_linear_cube_5');

opts = struct();
result = run_wgf_spopt(problem, opts);

result_path = fullfile(package_root, 'outputs', 'wgf', 'sp_orth_linear_cube_5.mat');
result_dir = fileparts(result_path);
if exist(result_dir, 'dir') ~= 7
    mkdir(result_dir);
end
save(result_path, 'result');

valid = isfinite(result.history.obj);
figure;
plot(find(valid), result.history.obj(valid), 'LineWidth', 1.8);
xlabel('Iteration');
ylabel('-max(diag(M_{\rho_t}^{-1}))');
title('CWSA SP objective history: orth\_linear\_cube\_5');
grid on;
box on;

fprintf('Stop reason: %s\n', result.stop_reason_text);
fprintf('Best objective: %.16f at iteration %d\n', result.obj_best, result.best_iter);
