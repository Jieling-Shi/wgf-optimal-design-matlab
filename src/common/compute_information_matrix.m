function [M_N, fx, dfx] = compute_information_matrix(problem, rhoM, compute_derivatives)
% COMPUTE_INFORMATION_MATRIX Build the empirical information matrix M_N.

if nargin < 3
    compute_derivatives = false;
end

N = size(rhoM, 1);
fx = zeros(problem.dof, N);

if compute_derivatives
    dfx = zeros(problem.dof, problem.dox, N);
else
    dfx = [];
end

for k = 1:N
    xk = rhoM(k, :);
    for i = 1:problem.dof
        fx(i, k) = problem.f{i}(xk);
        if compute_derivatives
            for j = 1:problem.dox
                dfx(i, j, k) = problem.df{i, j}(xk);
            end
        end
    end
end

M_N = (fx * fx') / N;
M_N = (M_N + M_N') / 2;
end
