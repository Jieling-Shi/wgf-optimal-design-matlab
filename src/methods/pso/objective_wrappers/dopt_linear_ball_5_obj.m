function fitness = dopt_linear_ball_5_obj(particle)
% DOPT_LINEAR_BALL_5_OBJ D-optimal PSO objective for the 5D ball problem.

opts = struct('regularization', 1e-10, 'failure_penalty', -1e12);
fitness = evaluate_dopt_particle('linear_ball_5', particle, opts);
end
