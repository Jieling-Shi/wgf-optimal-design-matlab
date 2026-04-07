function problem = problem_definition()
% PROBLEM_DEFINITION Build the logistic_cube_3 E-optimal test problem.

t0 = -0.4926;
t1 = -0.6280;
t2 = -0.3283;
t3 = 0.4378;
t4 = 0.5283;
t5 = -0.6120;
t6 = -0.6837;
t7 = -0.2061;

problem = struct();
problem.name = 'logistic_cube_3';
problem.domain = 'cube';
problem.dox = 7;
problem.dof = 8;
problem.lb = -3;
problem.ub = 3;
problem.N = 100;
problem.f = local_logistic_funcs(t0, t1, t2, t3, t4, t5, t6, t7);
problem.df = local_logistic_derivs(t0, t1, t2, t3, t4, t5, t6, t7);
problem.x0 = sample_initial_particles();
problem.default_max_iter = 1000;
problem.default_stationarity_tol = 1e-8;
problem.default_alpha = 60 ./ (1 + 0.004 * (0:problem.default_max_iter - 1));
problem.default_alpha = problem.default_alpha(:);
end

function f = local_logistic_funcs(t0, t1, t2, t3, t4, t5, t6, t7)
f = {
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(1);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(2);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(3);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(4);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(5);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(6);
    @(x) sqrt(exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7)) ./ (1 + exp(t0 + t1 * x(1) + t2 * x(2) + t3 * x(3) + t4 * x(4) + t5 * x(5) + t6 * x(6) + t7 * x(7))).^2) .* x(7)
};
end

function df = local_logistic_derivs(t0, t1, t2, t3, t4, t5, t6, t7)
t = [t1, t2, t3, t4, t5, t6, t7];
y = @(x) exp(t0 + dot(t, x));
df = cell(8, 7);

for j = 1:7
    df{1, j} = @(x) 0.5 .* (1 - y(x)) ./ (1 + y(x)).^2 .* sqrt(y(x)) .* t(j);
end

for i = 2:8
    for j = 1:7
        df{i, j} = @(x) 0.5 .* (1 - y(x)) ./ (1 + y(x)).^2 .* sqrt(y(x)) .* t(j) .* x(i - 1) ...
            + sqrt(y(x)) ./ (1 + y(x)) .* ((i - 1) == j);
    end
end
end
