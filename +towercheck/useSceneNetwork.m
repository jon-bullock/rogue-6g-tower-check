function S = useSceneNetwork(S, channel, scene)
% Use a saved geometric tower network. The default file matches the trial scene.
% networkChoice can name a different scene's file. The enrollment file stays as it is.
% MATLAB propagate keeps the enrollment network.
if nargin < 2 || string(channel) ~= "sionna"
    return
end
scene = towercheck.parseScene(scene);
picked = string(towercheck.networkChoice());
if picked == "scene" || strlength(picked) == 0
    picked = scene;
end
file = fullfile(towercheck.dataFolder("bearing"), "geom_network_" + picked + ".mat");
[~, name, ext] = fileparts(file);
if ~isfile(file)
    if picked ~= scene
        fprintf("Tower network file %s is missing.\n", name + ext);
    end
    return
end
saved = load(file, "bearing");
if ~isfield(saved, "bearing") || ~isstruct(saved.bearing)
    return
end
bearing = saved.bearing;
if ~isfield(bearing, "kind") || string(bearing.kind) ~= "geometric" || ~isfield(bearing, "net")
    return
end
S.bearing = bearing;
fprintf("Using the tower network in %s.\n", name + ext);
end
