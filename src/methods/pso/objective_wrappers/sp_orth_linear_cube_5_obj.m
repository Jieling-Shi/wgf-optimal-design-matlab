function fitness = sp_orth_linear_cube_5_obj(particle)
% SP_ORTH_LINEAR_CUBE_5_OBJ SP-optimal PSO objective for the orthogonal 5D cube problem.

opts = struct( ...
    'min_rcond', 1e-12, ...
    'failure_penalty', -1e12);
fitness = evaluate_spopt_particle('orth_linear_cube_5', particle, opts);
end
