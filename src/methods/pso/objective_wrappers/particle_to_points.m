function X = particle_to_points(particle, dox)
% PARTICLE_TO_POINTS Reshape a flattened particle vector into an N-by-dox cloud.

particle = particle(:);
X = reshape(particle, dox, []).';
end
