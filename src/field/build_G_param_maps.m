function param_maps = build_G_param_maps(V, fx, dfx, N)
% BUILD_G_PARAM_MAPS Build the linear maps used in the structG SDP.

s = size(V, 2);
[~, dox, N_check] = size(dfx);

if N_check ~= N
    error('build_G_param_maps: inconsistent particle count.');
end

component_mats = cell(N * dox, 1);
projected_fx = V' * fx;
projected_dfx = zeros(s, dox, N);

for i = 1:N
    projected_dfx(:, :, i) = V' * squeeze(dfx(:, :, i));
end

for i = 1:N
    ui = projected_fx(:, i);
    for j = 1:dox
        gij = projected_dfx(:, j, i);
        Bij = ui * gij' + gij * ui';
        component_mats{(i - 1) * dox + j} = (Bij + Bij') / 2;
    end
end

param_maps = struct();
param_maps.s = s;
param_maps.N = N;
param_maps.dox = dox;
param_maps.ncomp = N * dox;
param_maps.component_mats = component_mats;
param_maps.projected_fx = projected_fx;
param_maps.projected_dfx = projected_dfx;
end
