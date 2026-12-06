function text = pathSentence(paths)
% One line naming which Sionna path types are on.
if nargin < 1 || isempty(paths)
    paths = towercheck.pathOptions();
else
    paths = towercheck.defaultPaths(paths);
end
text = sprintf("Sionna paths: direct %s, specular %s, diffuse %s, refraction %s, diffraction %s, edge diffraction %s, max depth %d.", ...
    onOff(paths.los), onOff(paths.specularReflection), onOff(paths.diffuseReflection), ...
    onOff(paths.refraction), onOff(paths.diffraction), onOff(paths.edgeDiffraction), paths.maxDepth);
end

function word = onOff(flag)
if flag
    word = "on";
else
    word = "off";
end
end
