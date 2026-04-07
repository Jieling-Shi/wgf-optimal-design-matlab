function problem = problem_definition()
% PROBLEM_DEFINITION Build the linear_cube_5 E-optimal test problem.

problem = struct();
problem.name = 'linear_cube_5';
problem.domain = 'cube';
problem.dox = 5;
problem.dof = 21;
problem.lb = -1;
problem.ub = 1;
problem.N = 100;
problem.f = local_quadratic_basis_5d();
problem.df = local_quadratic_basis_5d_derivatives();
problem.x0 = sample_initial_particles();
problem.default_max_iter = 10000;
problem.default_stationarity_tol = 1e-7;
problem.default_alpha = zeros(problem.default_max_iter, 1);
for k = 1:problem.default_max_iter
    problem.default_alpha(k) = 100 / (k^0.6);
end
end

function f = local_quadratic_basis_5d()
f = {
    @(x) 1;
    @(x) x(1); @(x) x(2); @(x) x(3); @(x) x(4); @(x) x(5);
    @(x) x(1)^2; @(x) x(2)^2; @(x) x(3)^2; @(x) x(4)^2; @(x) x(5)^2;
    @(x) x(1) * x(2); @(x) x(1) * x(3); @(x) x(1) * x(4); @(x) x(1) * x(5);
    @(x) x(2) * x(3); @(x) x(2) * x(4); @(x) x(2) * x(5);
    @(x) x(3) * x(4); @(x) x(3) * x(5); @(x) x(4) * x(5)
};
end

function df = local_quadratic_basis_5d_derivatives()
df = {
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) 1, @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 1, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 1, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 1, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) 1;
    @(x) 2 * x(1), @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 2 * x(2), @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 2 * x(3), @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 2 * x(4), @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) 2 * x(5);
    @(x) x(2), @(x) x(1), @(x) 0, @(x) 0, @(x) 0;
    @(x) x(3), @(x) 0, @(x) x(1), @(x) 0, @(x) 0;
    @(x) x(4), @(x) 0, @(x) 0, @(x) x(1), @(x) 0;
    @(x) x(5), @(x) 0, @(x) 0, @(x) 0, @(x) x(1);
    @(x) 0, @(x) x(3), @(x) x(2), @(x) 0, @(x) 0;
    @(x) 0, @(x) x(4), @(x) 0, @(x) x(2), @(x) 0;
    @(x) 0, @(x) x(5), @(x) 0, @(x) 0, @(x) x(2);
    @(x) 0, @(x) 0, @(x) x(4), @(x) x(3), @(x) 0;
    @(x) 0, @(x) 0, @(x) x(5), @(x) 0, @(x) x(3);
    @(x) 0, @(x) 0, @(x) 0, @(x) x(5), @(x) x(4)
};
end
