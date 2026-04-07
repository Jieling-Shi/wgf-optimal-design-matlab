function problem = problem_definition()
% PROBLEM_DEFINITION Build the D-optimal linear_cube_5 problem.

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
problem.default_max_iter = 1000;
problem.default_tol = 1e-6;
problem.default_alpha = 200 * ones(problem.default_max_iter, 1);
problem.default_alpha = problem.default_alpha(:);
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
