function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for orth_linear_cube_5.

rng(1016);
N = 100;
dox = 5;
lb = -1;
ub = 1;
rhoM = lb + (ub - lb) * rand(N, dox);
end
