function ensure_sdpt3_on_path()
% ENSURE_SDPT3_ON_PATH Ensure that SDPT3 is available for the structG solver.

persistent is_ready

if isempty(is_ready)
    is_ready = false;
end

if is_ready && exist('sqlp', 'file') == 2
    return;
end

if exist('sqlp', 'file') == 2
    is_ready = true;
    return;
end

this_dir = fileparts(mfilename('fullpath'));
package_root = fileparts(fileparts(this_dir));
sdpt3_root = fullfile(package_root, 'third_party', 'SDPT3-4.0');

if exist(sdpt3_root, 'dir') == 7
    addpath(genpath(sdpt3_root));
    if exist('sqlp', 'file') == 2
        is_ready = true;
        return;
    end

    error([ ...
        'ensure_sdpt3_on_path: SDPT3 was found under %s, but sqlp is still unavailable.\n' ...
        'Check the installation or call addpath(genpath(''/path/to/SDPT3-4.0'')) manually.'], ...
        sdpt3_root);
end

error([ ...
    'ensure_sdpt3_on_path: SDPT3 is required for E-optimal CWSA structG solves.\n' ...
    'Install it by either:\n' ...
    '  1) placing SDPT3-4.0 under %s\n' ...
    '  2) calling addpath(genpath(''/path/to/SDPT3-4.0'')) before running the solver.'], ...
    sdpt3_root);
end
