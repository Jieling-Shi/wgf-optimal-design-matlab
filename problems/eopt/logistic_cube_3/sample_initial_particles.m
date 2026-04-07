function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for logistic_cube_3.

rng(1002);
N = 100;
dox = 7;
lb = -3;
ub = 3;
rhoM = lb + (ub - lb) * rand(N, dox);
end
