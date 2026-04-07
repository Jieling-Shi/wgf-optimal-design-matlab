function result = run_wgf_eopt(problem, opts)
% RUN_WGF_EOPT Run the standalone E-optimal WGF structG solver.

if nargin < 2 || isempty(opts)
    opts = struct();
end

local_validate_problem(problem);

opts = default_options(problem, opts);
opts.max_iter = local_validate_max_iter(opts.max_iter);
opts.stop_patience = local_validate_stop_patience(opts.stop_patience);
opts.alpha = local_prepare_alpha_schedule(opts.alpha, opts.max_iter);

history = initialize_history(opts.max_iter);

x_current = problem.x0;
obj_initial = efunvalue(problem, x_current);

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
    step = wgf_eopt_step(problem, x_current, opts.alpha(k), opts);
    elapsed = toc(iter_tic);

    history.obj(k) = step.obj;
    history.lambda_min(k) = step.lambda_min;
    history.hat_m(k) = step.hat_m;
    history.direction_norm(k) = step.direction_norm;
    history.step_norm(k) = step.step_norm;
    history.active_multiplicity(k) = step.active_multiplicity;
    history.eig_gap_12(k) = step.eig_gap_12;
    history.solve_success(k) = step.solve_success;
    history.solve_termcode(k) = step.solve_termcode;
    history.used_trivial_solver(k) = step.used_trivial_solver;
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
        fprintf(['Iter %d/%d: obj = %.16e, lambda_min = %.16e, ', ...
                 'hat_m = %.4e, mult = %d, termcode = %g\n'], ...
                 k, opts.max_iter, state.obj_current, step.lambda_min, ...
                 step.hat_m, step.active_multiplicity, step.solve_termcode);
    end

    [stop, stop_reason, stop_state] = stopping_rule(step, k, opts, stop_state);
    if stop
        state.stop_reason = stop_reason;
        break;
    end
end

result = finalize_result(problem, state, history);
end

function local_validate_problem(problem)
required_fields = { ...
    'name', 'domain', 'dox', 'dof', 'f', 'df', 'x0', 'N', ...
    'default_alpha', 'default_max_iter', 'default_stationarity_tol'};

for k = 1:numel(required_fields)
    name = required_fields{k};
    if ~isfield(problem, name)
        error('run_wgf_eopt: missing required problem field "%s".', name);
    end
end

if size(problem.x0, 1) ~= problem.N || size(problem.x0, 2) ~= problem.dox
    error('run_wgf_eopt: problem.x0 must be of size N-by-dox.');
end

switch lower(problem.domain)
    case 'ball'
        if ~isfield(problem, 'radius')
            error('run_wgf_eopt: ball problems require problem.radius.');
        end
    case 'cube'
        if ~isfield(problem, 'lb') || ~isfield(problem, 'ub')
            error('run_wgf_eopt: cube problems require problem.lb and problem.ub.');
        end
    otherwise
        error('run_wgf_eopt: unsupported domain "%s".', problem.domain);
end
end

function max_iter = local_validate_max_iter(max_iter)
if ~isscalar(max_iter) || ~isfinite(max_iter) || max_iter < 1 || round(max_iter) ~= max_iter
    error('run_wgf_eopt: opts.max_iter must be a positive integer.');
end
end

function stop_patience = local_validate_stop_patience(stop_patience)
if ~isscalar(stop_patience) || ~isfinite(stop_patience) || ...
        stop_patience < 1 || round(stop_patience) ~= stop_patience
    error('run_wgf_eopt: opts.stop_patience must be a positive integer.');
end
end

function alpha = local_prepare_alpha_schedule(alpha_in, max_iter)
if isempty(alpha_in)
    error('run_wgf_eopt: opts.alpha must be provided or available in defaults.');
end

if isscalar(alpha_in)
    alpha = repmat(alpha_in, max_iter, 1);
    return;
end

alpha_in = alpha_in(:);
if numel(alpha_in) < max_iter
    error('run_wgf_eopt: alpha schedule length is smaller than opts.max_iter.');
end

alpha = alpha_in(1:max_iter);
end
