function fitness = evaluate_eopt_particle(problem_name, particle, opts)
% EVALUATE_EOPT_PARTICLE Evaluate an E-optimal PSO particle for a named problem.

problem = load_cached_problem('eopt', problem_name);
X = particle_to_points(particle, problem.dox);

switch lower(problem.domain)
    case 'ball'
        X = project_points_ball(X, problem.radius);
    case 'cube'
        X = project_points_cube(X, problem.lb, problem.ub);
    otherwise
        error('evaluate_eopt_particle: unsupported domain "%s".', problem.domain);
end

M = compute_information_matrix(problem, X, false);
M = 0.5 * (M + M.');

if isfield(opts, 'regularization') && opts.regularization > 0
    M = M + opts.regularization * eye(problem.dof);
end

lambda_min = min(real(eig(M)));

if isfield(opts, 'tiny_negative_tol') && opts.tiny_negative_tol > 0
    if lambda_min < 0 && lambda_min > -opts.tiny_negative_tol
        lambda_min = 0;
    end
end

if isfield(opts, 'hard_negative_tol') && opts.hard_negative_tol > 0
    if lambda_min < -opts.hard_negative_tol
        fitness = opts.hard_negative_penalty;
        return;
    end
end

fitness = lambda_min;
end
