function result = run_wgf_spopt(problem, opts)
% RUN_WGF_SPOPT Run the standalone scaled single-parameter minimax WGF solver.

if nargin < 2 || isempty(opts)
    opts = struct();
end

local_validate_problem(problem);

opts = default_options(problem, opts);
opts = local_apply_sp_defaults(opts);
opts.max_iter = local_validate_max_iter(opts.max_iter);
opts.stop_patience = local_validate_stop_patience(opts.stop_patience);
opts.alpha = local_prepare_alpha_schedule(opts.alpha, opts.max_iter);

history = initialize_sp_history(opts.max_iter);

x_current = problem.x0;
obj_initial = spfunvalue(problem, x_current, struct('min_rcond', opts.sp_min_rcond));

state = struct();
state.x_current = x_current;
state.obj_current = obj_initial;
state.x_best = x_current;
state.obj_best = obj_initial;
state.best_iter = 0;
state.stop_reason = 'max_iter';
state.num_iters = 0;

stop_state = struct('stationary_count', 0);

for k = 1:opts.max_iter
    iter_tic = tic;
    step = wgf_spopt_step(problem, x_current, opts.alpha(k), opts);
    elapsed = toc(iter_tic);

    history.obj(k) = step.obj;
    history.worst_variance(k) = step.worst_variance;
    history.hat_m(k) = step.hat_m;
    history.direction_norm(k) = step.direction_norm;
    history.step_norm(k) = step.step_norm;
    history.active_count(k) = step.active_count;
    history.solve_success(k) = step.solve_success;
    history.solver_message(k) = string(step.solver_message);
    history.elapsed_per_iter(k) = elapsed;

    if ~step.numerical_failure
        x_current = step.x_next;
        state.x_current = x_current;
        state.obj_current = step.obj;

        if step.obj > state.obj_best
            state.x_best = step.x_next;
            state.obj_best = step.obj;
            state.best_iter = k;
        end
    end

    state.num_iters = k;

    if opts.verbose
        fprintf(['Iter %d/%d: obj = %.16e, worst_var = %.16e, ', ...
                 'hat_m = %.4e, active = %d, simplex = %s\n'], ...
                 k, opts.max_iter, state.obj_current, step.worst_variance, ...
                 step.hat_m, step.active_count, step.solver_message);
    end

    [stop, stop_reason, stop_state] = stopping_rule(step, k, opts, stop_state);
    if stop
        state.stop_reason = stop_reason;
        break;
    end
end

result = finalize_result(problem, state, history);
end

function opts = local_apply_sp_defaults(opts_in)
opts = opts_in;

if ~isfield(opts, 'sp_active_abs_tol') || isempty(opts.sp_active_abs_tol)
    opts.sp_active_abs_tol = 1e-10;
end
if ~isfield(opts, 'sp_active_rel_tol') || isempty(opts.sp_active_rel_tol)
    opts.sp_active_rel_tol = 1e-8;
end
if ~isfield(opts, 'sp_min_rcond') || isempty(opts.sp_min_rcond)
    opts.sp_min_rcond = 1e-12;
end
if ~isfield(opts, 'sp_simplex_max_iter') || isempty(opts.sp_simplex_max_iter)
    opts.sp_simplex_max_iter = 200;
end
if ~isfield(opts, 'sp_simplex_max_backtracking') || isempty(opts.sp_simplex_max_backtracking)
    opts.sp_simplex_max_backtracking = 20;
end
if ~isfield(opts, 'sp_simplex_alpha_tol') || isempty(opts.sp_simplex_alpha_tol)
    opts.sp_simplex_alpha_tol = 1e-10;
end
if ~isfield(opts, 'sp_simplex_obj_tol') || isempty(opts.sp_simplex_obj_tol)
    opts.sp_simplex_obj_tol = 1e-12;
end
if ~isfield(opts, 'sp_simplex_accept_tol') || isempty(opts.sp_simplex_accept_tol)
    opts.sp_simplex_accept_tol = 1e-12;
end
if ~isfield(opts, 'sp_step_max_backtracking') || isempty(opts.sp_step_max_backtracking)
    opts.sp_step_max_backtracking = 20;
end
if ~isfield(opts, 'sp_step_accept_tol') || isempty(opts.sp_step_accept_tol)
    opts.sp_step_accept_tol = 1e-12;
end
end

function local_validate_problem(problem)
required_fields = { ...
    'name', 'domain', 'dox', 'dof', 'f', 'df', 'x0', 'N', ...
    'default_alpha', 'default_max_iter', 'default_stationarity_tol'};

for k = 1:numel(required_fields)
    name = required_fields{k};
    if ~isfield(problem, name)
        error('run_wgf_spopt: missing required problem field "%s".', name);
    end
end

if size(problem.x0, 1) ~= problem.N || size(problem.x0, 2) ~= problem.dox
    error('run_wgf_spopt: problem.x0 must be of size N-by-dox.');
end

if ~strcmpi(problem.domain, 'cube')
    error('run_wgf_spopt: unsupported domain "%s".', problem.domain);
end

if ~isfield(problem, 'lb') || ~isfield(problem, 'ub')
    error('run_wgf_spopt: cube problems require problem.lb and problem.ub.');
end
end

function max_iter = local_validate_max_iter(max_iter)
if ~isscalar(max_iter) || ~isfinite(max_iter) || max_iter < 1 || round(max_iter) ~= max_iter
    error('run_wgf_spopt: opts.max_iter must be a positive integer.');
end
end

function stop_patience = local_validate_stop_patience(stop_patience)
if ~isscalar(stop_patience) || ~isfinite(stop_patience) || ...
        stop_patience < 1 || round(stop_patience) ~= stop_patience
    error('run_wgf_spopt: opts.stop_patience must be a positive integer.');
end
end

function alpha = local_prepare_alpha_schedule(alpha_in, max_iter)
if isempty(alpha_in)
    error('run_wgf_spopt: opts.alpha must be provided or available in defaults.');
end

if isscalar(alpha_in)
    alpha = repmat(alpha_in, max_iter, 1);
    return;
end

alpha_in = alpha_in(:);
if numel(alpha_in) < max_iter
    error('run_wgf_spopt: alpha schedule length is smaller than opts.max_iter.');
end

alpha = alpha_in(1:max_iter);
end
