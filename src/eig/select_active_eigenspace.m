function eig_data = select_active_eigenspace(M_N, opts)
% SELECT_ACTIVE_EIGENSPACE Select the active minimum eigenspace by clustering.

[V_full, D] = eig((M_N + M_N') / 2);
eigvals = diag(D);
[eigvals_sorted, order] = sort(real(eigvals), 'ascend');
V_sorted = V_full(:, order);

lambda_min = eigvals_sorted(1);
cluster_tol = max( ...
    opts.eig_cluster_abs_tol, ...
    opts.eig_cluster_rel_tol * max(1, norm(M_N, 2)));

gaps = eigvals_sorted - lambda_min;
active_mask = gaps <= cluster_tol;
if ~any(active_mask)
    active_mask(1) = true;
end

if numel(eigvals_sorted) >= 2
    eig_gap_12 = eigvals_sorted(2) - eigvals_sorted(1);
else
    eig_gap_12 = NaN;
end

eig_data = struct();
eig_data.lambda_min = lambda_min;
eig_data.eigvals_sorted = eigvals_sorted;
eig_data.active_vectors = V_sorted(:, active_mask);
eig_data.active_indices = find(active_mask);
eig_data.active_multiplicity = nnz(active_mask);
eig_data.eig_gap_12 = eig_gap_12;
eig_data.cluster_tol = cluster_tol;
end
