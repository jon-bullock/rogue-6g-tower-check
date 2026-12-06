function places = enrollmentPlaces(scene)
% Saved observers and legitimate tower for one Sionna scene.
% Rebuild autoencoder uses this table, so each scene keeps its own sites.
scene = towercheck.parseScene(scene);
[observers, ~, saved, found] = towercheck.loadSceneDefaults(scene);
if ~found
    error("towercheck:places", "Save scene defaults for %s before rebuilding its autoencoder.", scene);
end
keep = string(saved.Role) == "Legitimate";
if ~any(keep)
    error("towercheck:places", "The saved locations for %s have no legitimate tower.", scene);
end
legit = saved(find(keep, 1), :);
places = towercheck.normalizePlaces([observers; legit]);
end
