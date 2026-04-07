function fitness = dopt_linear_cube_5_obj(particle)
% DOPT_LINEAR_CUBE_5_OBJ D-optimal PSO objective for the 5D cube problem.

opts = struct('regularization', 0, 'failure_penalty', -1e12);
fitness = evaluate_dopt_particle('linear_cube_5', particle, opts);
end
