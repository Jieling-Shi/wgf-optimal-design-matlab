function step = wgf_eopt_step(problem, x, alpha_k, opts)
% WGF_EOPT_STEP Execute one E-optimal structG update step.

step = struct();
step.x_next = x;
step.obj = NaN;
step.lambda_min = NaN;
step.hat_m = NaN;
step.direction_norm = NaN;
step.step_norm = NaN;
step.active_multiplicity = NaN;
step.eig_gap_12 = NaN;
step.solve_success = false;
step.solve_termcode = NaN;
step.used_trivial_solver = false;
step.solver_message = '';
step.numerical_failure = false;

eig_data = compute_M_eigenspace(problem, x, opts);
step.lambda_min = eig_data.lambda_min;
step.active_multiplicity = eig_data.active_multiplicity;
step.eig_gap_12 = eig_data.eig_gap_12;

param_maps = build_G_param_maps( ...
    eig_data.active_vectors, eig_data.fx, eig_data.dfx, problem.N);

switch lower(problem.domain)
    case 'ball'
        projected_model = build_projected_field_ball( ...
            x, param_maps, problem.radius, opts.active_tol);
    case 'cube'
        projected_model = build_projected_field_cube( ...
            x, param_maps, problem.lb, problem.ub, opts.active_tol);
    otherwise
        error('wgf_eopt_step: unsupported domain "%s".', problem.domain);
end

s = eig_data.active_multiplicity;
if s == 1
    solve_result = struct();
    solve_result.success = true;
    solve_result.S = 1;
    solve_result.q = [];
    solve_result.u = [];
    solve_result.obj = [NaN; NaN];
    solve_result.info = struct('termcode', 0, 'message', 'trivial_s_equals_1');
    step.used_trivial_solver = true;
else
    solve_result = solve_structG_direction_sdpt3(param_maps, projected_model, opts.sdpt3);
    step.used_trivial_solver = false;
end

step.solve_success = solve_result.success;
step.solve_termcode = local_termcode(solve_result.info);
step.solver_message = local_solver_message(solve_result.info);

if any(~isfinite(solve_result.S(:)))
    step.numerical_failure = true;
    return;
end

G_star = eig_data.active_vectors * solve_result.S * eig_data.active_vectors';
unprojected_field = eval_field_from_G(eig_data.fx, eig_data.dfx, G_star);

switch lower(problem.domain)
    case 'ball'
        direction = project_tangent_ball(x, unprojected_field, problem.radius, opts.active_tol);
    case 'cube'
        direction = project_tangent_cube(x, unprojected_field, problem.lb, problem.ub, opts.active_tol);
end

[x_next, step_norm] = update_particles(problem, x, direction, alpha_k, opts);
direction_norm = norm(direction(:), 2);
hat_m = direction_norm / sqrt(problem.N);
obj_next = efunvalue(problem, x_next);

if any(~isfinite(direction(:))) || any(~isfinite(x_next(:))) || ...
        ~isfinite(obj_next) || ~isfinite(hat_m)
    step.numerical_failure = true;
    return;
end

step.x_next = x_next;
step.obj = obj_next;
step.hat_m = hat_m;
step.direction_norm = direction_norm;
step.step_norm = step_norm;
end

function termcode = local_termcode(info)
termcode = NaN;
if isstruct(info) && isfield(info, 'termcode') && ~isempty(info.termcode)
    termcode = info.termcode;
end
end

function message = local_solver_message(info)
message = '';
if ~isstruct(info) || ~isfield(info, 'message') || isempty(info.message)
    return;
end

if ischar(info.message)
    message = info.message;
elseif isstring(info.message) && isscalar(info.message)
    message = char(info.message);
end
end
