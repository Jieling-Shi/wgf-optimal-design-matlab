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
run_wgf_experiment_job('SP', 'spopt', 'orth_linear_cube_5');
