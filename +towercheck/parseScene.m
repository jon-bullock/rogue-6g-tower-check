function scene = parseScene(scene)
% A Sionna scene name from sceneCatalog, or "empty".
if nargin < 1 || strlength(string(scene)) == 0
    scene = "empty";
end
scene = lower(strtrim(string(scene)));
names = towercheck.sceneCatalog();
if ~any(names == scene)
    error("Scene must be one of: %s.", strjoin(names, ", "));
end
end
