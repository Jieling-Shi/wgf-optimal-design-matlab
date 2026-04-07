function step = wgf_spopt_step(problem, x, alpha_k, opts)
% WGF_SPOPT_STEP Execute one scaled single-parameter minimax WGF update step.

step = struct();
step.x_next = x;
step.obj = NaN;
step.worst_variance = NaN;
step.hat_m = NaN;
step.direction_norm = NaN;
step.step_norm = NaN;
step.active_count = NaN;
step.solve_success = false;
step.solver_message = '';
step.step_alpha = NaN;
step.numerical_failure = false;

if ~strcmpi(problem.domain, 'cube')
    error('wgf_spopt_step: unsupported domain "%s".', problem.domain);
end

[~, sp_data] = spfunvalue(problem, x, struct( ...
    'compute_derivatives', true, ...
    'min_rcond', opts.sp_min_rcond));

if ~sp_data.success
    step.solver_message = sp_data.message;
    step.numerical_failure = true;
    return;
end

diag_inv = sp_data.diag_inv;
dmax = max(diag_inv);
obj_current = -dmax;
active_tol = max(opts.sp_active_abs_tol, opts.sp_active_rel_tol * max(1, abs(dmax)));
active_mask = (dmax - diag_inv) <= active_tol;
if ~any(active_mask)
    active_mask(find(diag_inv == dmax, 1, 'first')) = true;
end
active_indices = find(active_mask);
active_count = numel(active_indices);

active_fields = zeros(problem.N, problem.dox, active_count);
for a = 1:active_count
    u = sp_data.M_inv(:, active_indices(a));
    for i = 1:problem.N
        fi = sp_data.fx(:, i);
        Dfi = sp_data.dfx(:, :, i);
        sij = u.' * fi;
        active_fields(i, :, a) = (2 * sij) * (Dfi.' * u).';
    end
end

simplex_opts = struct( ...
    'max_iter', opts.sp_simplex_max_iter, ...
    'max_backtracking', opts.sp_simplex_max_backtracking, ...
    'alpha_tol', opts.sp_simplex_alpha_tol, ...
    'obj_tol', opts.sp_simplex_obj_tol, ...
    'accept_tol', opts.sp_simplex_accept_tol);
solve_result = solve_sp_direction_simplex( ...
    x, active_fields, problem.lb, problem.ub, opts.active_tol, simplex_opts);

step.worst_variance = sp_data.worst_variance;
step.active_count = active_count;
step.solve_success = solve_result.success;
step.solver_message = solve_result.message;

direction = solve_result.direction;
if any(~isfinite(direction(:))) || ~isfinite(solve_result.hat_m)
    step.numerical_failure = true;
    return;
end

direction_norm = norm(direction(:), 2);
hat_m = direction_norm / sqrt(problem.N);

[x_next, step_norm, obj_next, alpha_used, backtracking_message] = ...
    local_update_with_backtracking(problem, x, direction, alpha_k, obj_current, opts);

if any(~isfinite(x_next(:))) || ~isfinite(obj_next) || ~isfinite(hat_m)
    step.solver_message = local_merge_messages(step.solver_message, backtracking_message);
    step.numerical_failure = true;
    return;
end

step.x_next = x_next;
step.obj = obj_next;
step.hat_m = hat_m;
step.direction_norm = direction_norm;
step.step_norm = step_norm;
step.step_alpha = alpha_used;
step.solver_message = local_merge_messages(step.solver_message, backtracking_message);
end

function [x_next, step_norm, obj_next, alpha_used, message] = ...
        local_update_with_backtracking(problem, x, direction, alpha_k, obj_current, opts)
x_next = x;
step_norm = NaN;
obj_next = -Inf;
alpha_used = alpha_k;
message = '';

for bt = 0:opts.sp_step_max_backtracking
    alpha_try = alpha_k / (2^bt);
    [x_trial, step_norm_trial] = update_particles(problem, x, direction, alpha_try, opts);
    obj_trial = spfunvalue(problem, x_trial, struct('min_rcond', opts.sp_min_rcond));
    if isfinite(obj_trial) && obj_trial >= obj_current - opts.sp_step_accept_tol * max(1, abs(obj_current))
        x_next = x_trial;
        step_norm = step_norm_trial;
        obj_next = obj_trial;
        alpha_used = alpha_try;
        if bt > 0
            message = sprintf('step_backtracking_%d', bt);
        end
        return;
    end
end

obj_current = spfunvalue(problem, x, struct('min_rcond', opts.sp_min_rcond));
if isfinite(obj_current)
    x_next = x;
    step_norm = 0;
    obj_next = obj_current;
    alpha_used = 0;
    message = sprintf('step_backtracking_zero_step_%d', opts.sp_step_max_backtracking);
else
    message = sprintf('step_backtracking_failed_%d', opts.sp_step_max_backtracking);
end
end

function message = local_merge_messages(base_message, extra_message)
message = base_message;
if isempty(extra_message)
    return;
end
if isempty(message)
    message = extra_message;
else
    message = sprintf('%s|%s', message, extra_message);
end
end
