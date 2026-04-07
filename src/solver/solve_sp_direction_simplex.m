function solve_result = solve_sp_direction_simplex(x, active_fields, lb, ub, tol_act, opts)
% SOLVE_SP_DIRECTION_SIMPLEX Minimize the projected SP direction norm over the simplex.

if nargin < 6 || isempty(opts)
    opts = struct();
end

opts = local_apply_defaults(opts);
[N, dox, active_count] = size(active_fields);

solve_result = struct();
solve_result.alpha = [];
solve_result.direction = zeros(N, dox);
solve_result.hat_m = NaN;
solve_result.objective = NaN;
solve_result.success = false;
solve_result.iterations = 0;
solve_result.message = '';

if active_count < 1
    solve_result.message = 'empty_active_set';
    return;
end

if active_count == 1
    alpha = 1;
    direction = project_tangent_cube(x, active_fields(:, :, 1), lb, ub, tol_act);
    obj = sum(direction(:).^2) / N;
    solve_result.alpha = alpha;
    solve_result.direction = direction;
    solve_result.hat_m = sqrt(obj);
    solve_result.objective = obj;
    solve_result.success = true;
    solve_result.iterations = 0;
    solve_result.message = 'trivial_active_set';
    return;
end

A = reshape(active_fields, N * dox, active_count);
if norm(A, 'fro') <= opts.zero_field_tol
    alpha = ones(active_count, 1) / active_count;
    solve_result.alpha = alpha;
    solve_result.direction = zeros(N, dox);
    solve_result.hat_m = 0;
    solve_result.objective = 0;
    solve_result.success = true;
    solve_result.iterations = 0;
    solve_result.message = 'zero_active_field';
    return;
end

L = (2 / N) * norm(A, 2)^2;
if ~isfinite(L) || L <= 0
    L = 1;
end

alpha = ones(active_count, 1) / active_count;
[obj, direction] = local_eval(alpha, A, x, lb, ub, tol_act, N);
if ~isfinite(obj) || any(~isfinite(direction(:)))
    solve_result.message = 'initial_evaluation_failed';
    return;
end

for iter = 1:opts.max_iter
    grad = (2 / N) * (A.' * direction(:));
    if any(~isfinite(grad))
        solve_result.message = 'gradient_nonfinite';
        return;
    end

    step_size = 1 / L;
    accepted = false;

    for bt = 1:opts.max_backtracking
        alpha_trial = local_project_simplex(alpha - step_size * grad);
        delta = alpha_trial - alpha;

        if norm(delta, 2) <= opts.alpha_tol
            solve_result.alpha = alpha_trial;
            solve_result.direction = direction;
            solve_result.hat_m = sqrt(obj);
            solve_result.objective = obj;
            solve_result.success = true;
            solve_result.iterations = iter;
            solve_result.message = 'alpha_tol';
            return;
        end

        [obj_trial, direction_trial] = local_eval(alpha_trial, A, x, lb, ub, tol_act, N);
        if isfinite(obj_trial) && obj_trial <= obj + opts.accept_tol * max(1, abs(obj))
            accepted = true;
            break;
        end

        step_size = step_size / 2;
    end

    if ~accepted
        solve_result.alpha = alpha;
        solve_result.direction = direction;
        solve_result.hat_m = sqrt(obj);
        solve_result.objective = obj;
        solve_result.success = false;
        solve_result.iterations = iter;
        solve_result.message = 'backtracking_failed';
        return;
    end

    alpha = alpha_trial;
    direction = direction_trial;
    obj_prev = obj;
    obj = obj_trial;

    if abs(obj_prev - obj) <= opts.obj_tol * max(1, abs(obj_prev))
        solve_result.alpha = alpha;
        solve_result.direction = direction;
        solve_result.hat_m = sqrt(obj);
        solve_result.objective = obj;
        solve_result.success = true;
        solve_result.iterations = iter;
        solve_result.message = 'objective_tol';
        return;
    end
end

solve_result.alpha = alpha;
solve_result.direction = direction;
solve_result.hat_m = sqrt(obj);
solve_result.objective = obj;
solve_result.success = false;
solve_result.iterations = opts.max_iter;
solve_result.message = 'max_iter_reached';
end

function [obj, direction] = local_eval(alpha, A, x, lb, ub, tol_act, N)
z = reshape(A * alpha, size(x));
direction = project_tangent_cube(x, z, lb, ub, tol_act);
obj = sum(direction(:).^2) / N;
end

function alpha = local_project_simplex(y)
y = y(:);
if numel(y) == 1
    alpha = 1;
    return;
end

u = sort(y, 'descend');
cssv = cumsum(u) - 1;
idx = (1:numel(y)).';
rho = find(u > cssv ./ idx, 1, 'last');
theta = cssv(rho) / rho;
alpha = max(y - theta, 0);

sum_alpha = sum(alpha);
if sum_alpha <= 0
    alpha = ones(size(y)) / numel(y);
else
    alpha = alpha / sum_alpha;
end
end

function opts = local_apply_defaults(opts_in)
defaults = struct();
defaults.max_iter = 200;
defaults.max_backtracking = 20;
defaults.alpha_tol = 1e-10;
defaults.obj_tol = 1e-12;
defaults.accept_tol = 1e-12;
defaults.zero_field_tol = 1e-14;

opts = defaults;
fields = fieldnames(opts_in);
for k = 1:numel(fields)
    name = fields{k};
    value = opts_in.(name);
    if ~isempty(value)
        opts.(name) = value;
    end
end
end
