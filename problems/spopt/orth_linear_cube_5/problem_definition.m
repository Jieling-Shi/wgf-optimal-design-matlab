function problem = problem_definition()
% PROBLEM_DEFINITION Build the orth_linear_cube_5 scaled single-parameter problem.

problem = struct();
problem.name = 'orth_linear_cube_5';
problem.domain = 'cube';
problem.dox = 5;
problem.dof = 21;
problem.lb = -1;
problem.ub = 1;
problem.N = 100;
problem.f = local_orthogonal_quadratic_basis_5d();
problem.df = local_orthogonal_quadratic_basis_5d_derivatives();
problem.x0 = sample_initial_particles();
problem.default_max_iter = 10000;
problem.default_stationarity_tol = 1e-7;
problem.default_alpha = zeros(problem.default_max_iter, 1);
for k = 1:problem.default_max_iter
    problem.default_alpha(k) = max(32.5 / (k^0.82), 0.45);
end
end

function f = local_orthogonal_quadratic_basis_5d()
sqrt3 = sqrt(3);
sqrt5 = sqrt(5);
scale_quad = sqrt5 / 2;

f = {
    @(x) 1;
    @(x) sqrt3 * x(1); @(x) sqrt3 * x(2); @(x) sqrt3 * x(3); @(x) sqrt3 * x(4); @(x) sqrt3 * x(5);
    @(x) scale_quad * (3 * x(1)^2 - 1); @(x) scale_quad * (3 * x(2)^2 - 1);
    @(x) scale_quad * (3 * x(3)^2 - 1); @(x) scale_quad * (3 * x(4)^2 - 1);
    @(x) scale_quad * (3 * x(5)^2 - 1);
    @(x) 3 * x(1) * x(2); @(x) 3 * x(1) * x(3); @(x) 3 * x(1) * x(4); @(x) 3 * x(1) * x(5);
    @(x) 3 * x(2) * x(3); @(x) 3 * x(2) * x(4); @(x) 3 * x(2) * x(5);
    @(x) 3 * x(3) * x(4); @(x) 3 * x(3) * x(5); @(x) 3 * x(4) * x(5)
};
end

function df = local_orthogonal_quadratic_basis_5d_derivatives()
sqrt3 = sqrt(3);
quad_grad_scale = 3 * sqrt(5);

df = {
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) sqrt3, @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) sqrt3, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) sqrt3, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) sqrt3, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) sqrt3;
    @(x) quad_grad_scale * x(1), @(x) 0, @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) quad_grad_scale * x(2), @(x) 0, @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) quad_grad_scale * x(3), @(x) 0, @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) quad_grad_scale * x(4), @(x) 0;
    @(x) 0, @(x) 0, @(x) 0, @(x) 0, @(x) quad_grad_scale * x(5);
    @(x) 3 * x(2), @(x) 3 * x(1), @(x) 0, @(x) 0, @(x) 0;
    @(x) 3 * x(3), @(x) 0, @(x) 3 * x(1), @(x) 0, @(x) 0;
    @(x) 3 * x(4), @(x) 0, @(x) 0, @(x) 3 * x(1), @(x) 0;
    @(x) 3 * x(5), @(x) 0, @(x) 0, @(x) 0, @(x) 3 * x(1);
    @(x) 0, @(x) 3 * x(3), @(x) 3 * x(2), @(x) 0, @(x) 0;
    @(x) 0, @(x) 3 * x(4), @(x) 0, @(x) 3 * x(2), @(x) 0;
    @(x) 0, @(x) 3 * x(5), @(x) 0, @(x) 0, @(x) 3 * x(2);
    @(x) 0, @(x) 0, @(x) 3 * x(4), @(x) 3 * x(3), @(x) 0;
    @(x) 0, @(x) 0, @(x) 3 * x(5), @(x) 0, @(x) 3 * x(3);
    @(x) 0, @(x) 0, @(x) 0, @(x) 3 * x(5), @(x) 3 * x(4)
};
end
