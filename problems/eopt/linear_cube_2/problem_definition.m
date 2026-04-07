function problem = problem_definition()
% PROBLEM_DEFINITION Build the linear_cube_2 E-optimal test problem.

problem = struct();
problem.name = 'linear_cube_2';
problem.domain = 'cube';
problem.dox = 2;
problem.dof = 6;
problem.lb = -1;
problem.ub = 1;
problem.N = 100;
problem.f = {
    @(x) 1;
    @(x) x(1);
    @(x) x(2);
    @(x) x(1)^2;
    @(x) x(2)^2;
    @(x) x(1) * x(2)
};
problem.df = {
    @(x) 0, @(x) 0;
    @(x) 1, @(x) 0;
    @(x) 0, @(x) 1;
    @(x) 2 * x(1), @(x) 0;
    @(x) 0, @(x) 2 * x(2);
    @(x) x(2), @(x) x(1)
};
problem.x0 = sample_initial_particles();
problem.default_max_iter = 10000;
problem.default_stationarity_tol = 1e-7;
problem.default_alpha = zeros(problem.default_max_iter, 1);
for k = 1:problem.default_max_iter
    if k <= 1000
        problem.default_alpha(k) = 18 / sqrt(k);
    else
        problem.default_alpha(k) = 12 / sqrt(k);
    end
end
end
