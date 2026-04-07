function smoke_test_sp_cube()
% SMOKE_TEST_SP_CUBE Run a lightweight SP cube-domain smoke test.

package_root = fileparts(fileparts(mfilename('fullpath')));
addpath(package_root);
startup;

assert(~isempty(which('run_wgf_spopt')), 'startup did not expose run_wgf_spopt.');
problem = load_problem_definition('spopt', 'orth_linear_cube_5');

problem.N = 40;
problem.x0 = problem.x0(1:40, :);

opts = struct();
opts.max_iter = 3;
opts.alpha = problem.default_alpha(1:opts.max_iter);
opts.verbose = false;

result = run_wgf_spopt(problem, opts);

assert(isfield(result, 'x_final'));
assert(isfield(result, 'x_best'));
assert(isfield(result, 'obj_final'));
assert(isfield(result, 'obj_best'));
assert(isfield(result, 'best_iter'));
assert(isfield(result, 'stop_reason'));
assert(isfield(result, 'num_iters'));
assert(isfield(result, 'history'));
assert(isfield(result.history, 'worst_variance'));
assert(isfield(result.history, 'active_count'));
assert(isfield(result.history, 'solve_success'));
assert(isfield(result.history, 'solver_message'));
assert(size(result.x_final, 1) == problem.N);
assert(numel(result.history.obj) == result.num_iters);
assert(numel(result.history.hat_m) == result.num_iters);
assert(numel(result.history.worst_variance) == result.num_iters);
assert(any(strcmp(result.stop_reason, {'stationarity', 'max_iter'})));
assert(~strcmp(result.stop_reason, 'numerical_failure'));

fprintf('smoke_test_sp_cube passed.\n');
end
