function smoke_test_cube()
% SMOKE_TEST_CUBE Run a lightweight cube-domain smoke test.

package_root = fileparts(fileparts(mfilename('fullpath')));
addpath(package_root);
startup;

assert(~isempty(which('run_wgf_eopt')), 'startup did not expose run_wgf_eopt.');
problem = load_problem_definition('eopt', 'linear_cube_2');

problem.N = 30;
problem.x0 = problem.x0(1:30, :);

opts = struct();
opts.max_iter = 3;
opts.alpha = problem.default_alpha(1:opts.max_iter);
opts.verbose = false;

result = run_wgf_eopt(problem, opts);

assert(isfield(result, 'x_final'));
assert(isfield(result, 'x_best'));
assert(isfield(result, 'obj_final'));
assert(isfield(result, 'obj_best'));
assert(isfield(result, 'best_iter'));
assert(isfield(result, 'stop_reason'));
assert(isfield(result, 'num_iters'));
assert(isfield(result, 'history'));
assert(isfield(result.history, 'used_trivial_solver'));
assert(isfield(result.history, 'solver_message'));
assert(size(result.x_final, 1) == problem.N);
assert(numel(result.history.obj) == result.num_iters);
assert(numel(result.history.hat_m) == result.num_iters);
assert(any(strcmp(result.stop_reason, {'stationarity', 'max_iter'})));
assert(~strcmp(result.stop_reason, 'numerical_failure'));

fprintf('smoke_test_cube passed.\n');
end
