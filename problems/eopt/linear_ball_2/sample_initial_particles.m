function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for linear_ball_2.

rng(0);
N = 100;
dox = 2;
points = randn(N, dox);
points = points ./ sqrt(sum(points.^2, 2));
radii = rand(N, 1).^(1 / dox);
rhoM = points .* radii;
end
