function value = efunvalue(problem, rhoM)
% EFUNVALUE Evaluate lambda_min(M_N) for the current particle cloud.

M_N = compute_information_matrix(problem, rhoM, false);
value = min(eig(M_N));
end
