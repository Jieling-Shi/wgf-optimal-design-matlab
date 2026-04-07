function rhoM = sample_initial_particles()
% SAMPLE_INITIAL_PARTICLES Sample the initial particles for D-optimal linear_ball_5.

rng(3);
N = 100;
dox = 5;
r = 1;
rhoM = zeros(N, dox);

for i = 1:N
    v = randn(1, dox);
    nv = norm(v, 2);
    if nv == 0
        v = [1, zeros(1, dox - 1)];
        nv = 1;
    end
    v = v / nv;
    radius = r * rand()^(1 / dox);
    rhoM(i, :) = radius * v;
end
end
