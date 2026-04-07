function startup()
% STARTUP Add the standalone WGF/PSO experiment package to the MATLAB path.

package_root = fileparts(mfilename('fullpath'));

addpath(package_root);

src_dir = fullfile(package_root, 'src');
if exist(src_dir, 'dir') == 7
    addpath(genpath(src_dir));
end

examples_dir = fullfile(package_root, 'examples');
if exist(examples_dir, 'dir') == 7
    addpath(examples_dir);
end

experiments_dir = fullfile(package_root, 'experiments');
if exist(experiments_dir, 'dir') == 7
    addpath(genpath(experiments_dir));
end

problems_dir = fullfile(package_root, 'problems');
if exist(problems_dir, 'dir') == 7
    addpath(problems_dir);
end

tests_dir = fullfile(package_root, 'tests');
if exist(tests_dir, 'dir') == 7
    addpath(tests_dir);
end

if exist('sqlp', 'file') ~= 2
    sdpt3_root = fullfile(package_root, 'third_party', 'SDPT3-4.0');
    if exist(sdpt3_root, 'dir') == 7
        addpath(genpath(sdpt3_root));
    end
end
end
