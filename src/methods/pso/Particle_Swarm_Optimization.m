% Particle_Swarm_Optimization.m
% Adapted from Pramit Biswas (2014), MATLAB Central File Exchange #43541
% (Particle Swarm Optimization), with the auxiliary function MinMaxCheck.m
% (File Exchange #43251) inlined as local_clamp_array.
% https://www.mathworks.com/matlabcentral/fileexchange/43541-particle-swarm-optimization-pso
% Modifications by J. Shi: refactored to a struct-based interface,
% renamed Food_availability to objective_handle, inlined MinMaxCheck.m,
% and added trajectory recording.


function [optimised_parameters, history] = Particle_Swarm_Optimization(config)
% PARTICLE_SWARM_OPTIMIZATION Run PSO and record current and best objective curves.

local_validate_config(config);

swarm_size = config.Bird_in_swarm;
num_variables = config.Number_of_quality_in_Bird;
max_iteration = config.max_iteration;
availability_type = lower(config.availability_type(1:3));

bird_min_range = config.MinMaxRange(:, 1).';
bird_max_range = config.MinMaxRange(:, 2).';
Vmax = bird_max_range * config.velocity_clamping_factor;
Vmin = -Vmax;

bird = zeros(swarm_size, num_variables);
Velocity = zeros(swarm_size, num_variables);

for i = 1:num_variables
    bird(:, i) = bird_min_range(i) + ...
        (bird_max_range(i) - bird_min_range(i)) * rand(swarm_size, 1);
    Velocity(:, i) = Vmin(i) + (Vmax(i) - Vmin(i)) * rand(swarm_size, 1);
end

pBest_positions = zeros(swarm_size, num_variables);
pBest_availability = nan(swarm_size, 1);

gBest = [];
gBest_availability = [];

current_curve = nan(max_iteration, 1);
best_curve = nan(max_iteration, 1);

for itr = 1:max_iteration
    current_values = nan(swarm_size, 1);

    for p = 1:swarm_size
        parameter = bird(p, :);
        availability = config.objective_handle(parameter);
        current_values(p) = availability;

        if isnan(pBest_availability(p)) || local_is_better(availability, pBest_availability(p), availability_type)
            pBest_availability(p) = availability;
            pBest_positions(p, :) = parameter;
        end

        if isempty(gBest_availability) || local_is_better(availability, gBest_availability, availability_type)
            gBest_availability = availability;
            gBest = parameter;
        end

        inertia_weight = local_inertia_weight( ...
            itr, max_iteration, config.Min_Inertia_weight, config.Max_Inertia_weight);
        Velocity(p, :) = inertia_weight * Velocity(p, :) ...
            + config.social_constant * rand(1, num_variables) .* (gBest - bird(p, :)) ...
            + config.cognitive_constant * rand(1, num_variables) .* (pBest_positions(p, :) - bird(p, :));
        Velocity(p, :) = local_clamp_array(Velocity(p, :), Vmin, Vmax);

        bird(p, :) = bird(p, :) + Velocity(p, :);
        bird(p, :) = local_clamp_array(bird(p, :), bird_min_range, bird_max_range);
    end

    if strcmp(availability_type, 'max')
        current_curve(itr) = max(current_values);
    else
        current_curve(itr) = min(current_values);
    end
    best_curve(itr) = gBest_availability;
end

optimised_parameters = gBest;

history = struct();
history.current_curve = current_curve;
history.best_curve = best_curve;
history.best_value = gBest_availability;
end

function local_validate_config(config)
required_fields = { ...
    'Bird_in_swarm', 'Number_of_quality_in_Bird', 'MinMaxRange', ...
    'objective_handle', 'availability_type', 'velocity_clamping_factor', ...
    'cognitive_constant', 'social_constant', ...
    'Min_Inertia_weight', 'Max_Inertia_weight', 'max_iteration'};

for k = 1:numel(required_fields)
    name = required_fields{k};
    if ~isfield(config, name)
        error('Particle_Swarm_Optimization: missing config field "%s".', name);
    end
end
end

function inertia_weight = local_inertia_weight(iter, max_iteration, min_weight, max_weight)
if max_iteration <= 1
    inertia_weight = max_weight;
else
    inertia_weight = ((max_iteration - iter) * (max_weight - min_weight)) / ...
        (max_iteration - 1) + min_weight;
end
end

function clamped = local_clamp_array(values, lower_bound, upper_bound)
clamped = min(max(values, lower_bound), upper_bound);
end

function tf = local_is_better(candidate, incumbent, availability_type)
switch availability_type
    case 'max'
        tf = candidate > incumbent;
    case 'min'
        tf = candidate < incumbent;
    otherwise
        error('Particle_Swarm_Optimization: availability_type must start with min or max.');
end
end
