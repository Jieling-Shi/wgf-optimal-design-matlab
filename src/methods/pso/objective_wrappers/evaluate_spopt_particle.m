function fitness = evaluate_spopt_particle(problem_name, particle, opts)
% EVALUATE_SPOPT_PARTICLE Evaluate an SP-optimal PSO particle for a named problem.

problem = load_cached_problem('spopt', problem_name);
X = particle_to_points(particle, problem.dox);

switch lower(problem.domain)
    case 'cube'
        X = project_points_cube(X, problem.lb, problem.ub);
    otherwise
        error('evaluate_spopt_particle: unsupported domain "%s".', problem.domain);
end

fitness = spfunvalue(problem, X, struct( ...
    'min_rcond', opts.min_rcond, ...
    'failure_value', opts.failure_penalty));
end
