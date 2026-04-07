function fitness = eopt_linear_ball_2_obj(particle)
% EOPT_LINEAR_BALL_2_OBJ E-optimal PSO objective for the 2D ball problem.

opts = struct('regularization', 1e-10);
fitness = evaluate_eopt_particle('linear_ball_2', particle, opts);
end
