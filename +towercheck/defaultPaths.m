function paths = defaultPaths(paths)
% Fill any missing Sionna path switch. The built-in search is unchanged.
% Direct path, specular reflection, and diffraction are on. Depth is 2.
% Diffuse reflection, refraction, and edge diffraction are off.
if nargin < 1 || isempty(paths)
    paths = struct();
end
paths.los = flagOf(paths, "los", true);
paths.specularReflection = flagOf(paths, "specularReflection", true);
paths.diffuseReflection = flagOf(paths, "diffuseReflection", false);
paths.refraction = flagOf(paths, "refraction", false);
paths.diffraction = flagOf(paths, "diffraction", true);
paths.edgeDiffraction = flagOf(paths, "edgeDiffraction", false);
if isfield(paths, "maxDepth") && ~isempty(paths.maxDepth)
    depth = round(double(paths.maxDepth));
else
    depth = 2;
end
paths.maxDepth = min(5, max(0, depth));
end

function value = flagOf(paths, name, fallback)
if isfield(paths, name) && ~isempty(paths.(name))
    value = logical(paths.(name));
else
    value = logical(fallback);
end
end
