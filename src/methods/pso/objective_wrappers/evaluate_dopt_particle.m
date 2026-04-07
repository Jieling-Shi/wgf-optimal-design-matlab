function fitness = evaluate_dopt_particle(problem_name, particle, opts)
% EVALUATE_DOPT_PARTICLE Evaluate a D-optimal PSO particle for a named problem.

problem = load_cached_problem('dopt', problem_name);
X = particle_to_points(particle, problem.dox);

switch lower(problem.domain)
    case 'ball'
        X = project_points_ball(X, problem.radius);
    case 'cube'
        X = project_points_cube(X, problem.lb, problem.ub);
    otherwise
        error('evaluate_dopt_particle: unsupported domain "%s".', problem.domain);
end

M = compute_information_matrix(problem, X, false);
M = 0.5 * (M + M.');

[Rchol, p] = chol(M);
if p > 0 && isfield(opts, 'regularization') && opts.regularization > 0
    M = M + opts.regularization * eye(problem.dof);
    [Rchol, p] = chol(M);
end

if p > 0
    fitness = opts.failure_penalty;
    return;
end

fitness = 2 * sum(log(diag(Rchol)));
end
