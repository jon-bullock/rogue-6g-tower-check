function text = bearingSentence(S)
% One line naming the tower network stored in this enrollment.
% A trial still scores with that network when the trial tower differs.
if ~isfield(S, "bearing") || ~isstruct(S.bearing)
    text = "Tower network missing.";
    return
end
if isfield(S.bearing, "kind") && string(S.bearing.kind) == "geometric"
    text = geometricSentence(S.bearing);
    return
end
if ~isfield(S.bearing, "w1")
    text = "Tower network missing.";
    return
end
channel = "matlab";
scene = "empty";
if isfield(S.bearing, "channel") && strlength(string(S.bearing.channel)) > 0
    channel = string(S.bearing.channel);
end
if isfield(S.bearing, "scene") && strlength(string(S.bearing.scene)) > 0
    scene = string(S.bearing.scene);
end
tower = [0, 0];
height = 0;
if isfield(S.bearing, "towerPos") && numel(S.bearing.towerPos) >= 2
    tower = S.bearing.towerPos(1:2);
end
if isfield(S.bearing, "towerH") && isfinite(S.bearing.towerH)
    height = S.bearing.towerH;
end
if channel == "sionna"
    where = "Sionna scene " + scene;
else
    where = "the MATLAB tap";
end
text = sprintf("Bearing network trained on %s, tower [%g, %g], height %.4g m.", ...
    where, tower(1), tower(2), height);
if isfield(S.bearing, "hasLos") && S.bearing.hasLos
    text = text + " It also learned whether the straight line is open.";
end
end

function text = geometricSentence(bearing)
channel = "sionna";
scene = "etoile";
if isfield(bearing, "channel") && strlength(string(bearing.channel)) > 0
    channel = string(bearing.channel);
end
if isfield(bearing, "scene") && strlength(string(bearing.scene)) > 0
    scene = string(bearing.scene);
end
tower = [0, 0];
height = 0;
if isfield(bearing, "towerPos") && numel(bearing.towerPos) >= 2
    tower = bearing.towerPos(1:2);
end
if isfield(bearing, "towerH") && isfinite(bearing.towerH)
    height = bearing.towerH;
end
if channel == "sionna"
    where = "Sionna scene " + scene;
else
    where = "the MATLAB tap";
end
text = sprintf("Geometric tower network trained on %s, tower [%g, %g], height %.4g m. The path column is the chance the signal came from the expected tower, and it passes at or above one half.", ...
    where, tower(1), tower(2), height);
end
