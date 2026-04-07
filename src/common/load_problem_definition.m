function problem = load_problem_definition(problem_group, problem_name)
% LOAD_PROBLEM_DEFINITION Load a problem module from problems/<group>/<name>.

package_root = get_package_root();
problem_dir = fullfile(package_root, 'problems', problem_group, problem_name);

if exist(problem_dir, 'dir') ~= 7
    error('load_problem_definition: missing problem directory %s.', problem_dir);
end

addpath(problem_dir, '-begin');
cleanup = onCleanup(@() rmpath(problem_dir)); %#ok<NASGU>
problem = problem_definition();
end
