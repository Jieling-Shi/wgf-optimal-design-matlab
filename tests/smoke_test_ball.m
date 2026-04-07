function smoke_test_ball()
% SMOKE_TEST_BALL Run a lightweight ball-domain smoke test.

package_root = fileparts(fileparts(mfilename('fullpath')));
addpath(package_root);
startup;

assert(~isempty(which('run_wgf_eopt')), 'startup did not expose run_wgf_eopt.');
problem = load_problem_definition('eopt', 'linear_ball_2');

problem.N = 20;
problem.x0 = problem.x0(1:20, :);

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

toy_problem = struct();
toy_problem.name = 'toy_ball_trivial_s1';
toy_problem.domain = 'ball';
toy_problem.dox = 1;
toy_problem.dof = 1;
toy_problem.f = {@(x) 1};
toy_problem.df = {@(x) 0};
toy_problem.x0 = zeros(5, 1);
toy_problem.radius = 1;
toy_problem.N = 5;
toy_problem.default_alpha = 1;
toy_problem.default_max_iter = 1;
toy_problem.default_stationarity_tol = 1e-12;

toy_result = run_wgf_eopt(toy_problem, struct('max_iter', 1, 'alpha', 1, 'verbose', false));

assert(~strcmp(toy_result.stop_reason, 'numerical_failure'));
assert(toy_result.history.active_multiplicity(1) == 1);
assert(toy_result.history.used_trivial_solver(1));
assert(toy_result.history.solve_success(1));

fprintf('smoke_test_ball passed.\n');
end
