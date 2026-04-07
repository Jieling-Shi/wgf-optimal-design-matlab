function projected = project_tangent_ball(rhoM, unprojected, r, tol_act)
% PROJECT_TANGENT_BALL Project a field onto the ball tangent cone.

if nargin < 4 || isempty(tol_act)
    tol_act = 1e-10 * max(1, abs(r(1)));
end

r_scalar = r(1);
projected = unprojected;
norms = vecnorm(rhoM, 2, 2);
active_idx = find(norms >= (r_scalar - tol_act));

for k = 1:numel(active_idx)
    i = active_idx(k);
    xi = rhoM(i, :);
    ai = unprojected(i, :);
    outward = xi * ai.';
    if outward > 0
        projected(i, :) = ai - (outward / max(sum(xi.^2), eps)) * xi;
    end
end
end
