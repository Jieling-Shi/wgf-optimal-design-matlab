function result = run_wgf_eopt_experiment(problem, opts)
% RUN_WGF_EOPT_EXPERIMENT Run the existing E-optimal CWSA solver and repackage output.

if nargin < 2
    opts = struct();
end

solver_tic = tic;
solver_result = run_wgf_eopt(problem, opts);
elapsed_total = toc(solver_tic);
current_curve = local_trim_to_last_finite(solver_result.history.obj);
elapsed_per_iter = [];
elapsed_setup = [];

if isfield(solver_result, 'history') && isfield(solver_result.history, 'elapsed_per_iter')
    elapsed_per_iter = solver_result.history.elapsed_per_iter;
    valid_elapsed = elapsed_per_iter(isfinite(elapsed_per_iter));
    elapsed_setup = max(elapsed_total - sum(valid_elapsed), 0);
end

result = struct();
result.method = 'CWSA';
result.criterion = 'E';
result.problem_name = problem.name;
result.domain = problem.domain;
result.iter = (1:numel(current_curve)).';
result.current_curve = current_curve(:);
result.meta = struct( ...
    'stop_reason', solver_result.stop_reason, ...
    'num_iters', solver_result.num_iters, ...
    'obj_final', solver_result.obj_final, ...
    'obj_best', solver_result.obj_best, ...
    'best_iter', solver_result.best_iter, ...
    'elapsed_total', elapsed_total, ...
    'solver_result', solver_result);

if ~isempty(elapsed_per_iter)
    result.meta.elapsed_per_iter = elapsed_per_iter;
    result.meta.elapsed_setup = elapsed_setup;
end
end

function curve = local_trim_to_last_finite(curve)
curve = curve(:);
last_finite = find(isfinite(curve), 1, 'last');
if isempty(last_finite)
    curve = curve([]);
else
    curve = curve(1:last_finite);
end
end
