function fitness = eopt_linear_ball_5_obj(particle)
% EOPT_LINEAR_BALL_5_OBJ E-optimal PSO objective for the 5D ball problem.

opts = struct('regularization', 1e-10);
fitness = evaluate_eopt_particle('linear_ball_5', particle, opts);
end
