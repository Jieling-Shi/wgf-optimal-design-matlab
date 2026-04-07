function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for linear_ball_5.

rng(1019);
N = 100;
dox = 5;
points = randn(N, dox);
points = points ./ sqrt(sum(points.^2, 2));
radii = rand(N, 1).^(1 / dox);
rhoM = points .* radii;
end
