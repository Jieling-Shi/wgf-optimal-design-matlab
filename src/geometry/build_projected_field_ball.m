function projected_model = build_projected_field_ball(rhoM, param_maps, r, tol_act)
% BUILD_PROJECTED_FIELD_BALL Build the projected-field model for a ball.

if nargin < 4 || isempty(tol_act)
    tol_act = 1e-10 * max(1, abs(r(1)));
end

[N, dox] = size(rhoM);
r_scalar = r(1);
ncomp = param_maps.ncomp;

norms = vecnorm(rhoM, 2, 2);
boundary_idx = find(norms >= (r_scalar - tol_act));
nb = numel(boundary_idx);

E = sparse(ncomp, nb);
for k = 1:nb
    i = boundary_idx(k);
    rows = (i - 1) * dox + (1:dox);
    E(rows, k) = rhoM(i, :).'/max(sum(rhoM(i, :).^2), eps);
end

active_mask = false(N, 1);
active_mask(boundary_idx) = true;

projected_model = struct();
projected_model.geometry = 'ball';
projected_model.E = E;
projected_model.nslack = nb;
projected_model.r = r_scalar;
projected_model.active_mask = active_mask;
projected_model.boundary_idx = boundary_idx;
projected_model.tol_act = tol_act;
end
