function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for linear_cube_2.

rng(1005);
N = 100;
dox = 2;
lb = -1;
ub = 1;
rhoM = lb + (ub - lb) * rand(N, dox);
end
