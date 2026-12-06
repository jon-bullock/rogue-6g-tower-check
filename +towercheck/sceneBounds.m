function bounds = sceneBounds(scene)
% One scene box as [xmin ymin zmin xmax ymax zmax], in meters.
% An empty scene has no mesh, so the result is empty.
[names, ~, boxes] = towercheck.sceneCatalog();
scene = towercheck.parseScene(scene);
row = boxes(names == scene, :);
if isempty(row) || any(~isfinite(row))
    bounds = [];
else
    bounds = row;
end
end
