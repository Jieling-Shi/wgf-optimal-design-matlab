function eig_data = compute_M_eigenspace(problem, rhoM, opts)
% COMPUTE_M_EIGENSPACE Build M_N and the clustered active minimum eigenspace.

[M_N, fx, dfx] = compute_information_matrix(problem, rhoM, true);
eig_data = select_active_eigenspace(M_N, opts);
eig_data.M_N = M_N;
eig_data.fx = fx;
eig_data.dfx = dfx;
end
