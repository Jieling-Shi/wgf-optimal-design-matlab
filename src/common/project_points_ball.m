function rhoM_proj = project_points_ball(rhoM, r)
% PROJECT_POINTS_BALL Project points onto a Euclidean ball.

r_scalar = r(1);
norms = vecnorm(rhoM, 2, 2);
scale = ones(size(norms));
active = norms > r_scalar;
scale(active) = r_scalar ./ norms(active);
rhoM_proj = rhoM .* repmat(scale, 1, size(rhoM, 2));
end
