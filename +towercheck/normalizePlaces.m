function T = normalizePlaces(T)
% Rebuild the location table so Label, Role, East, North, Height, and Show keep their names.
% Label matches the 3D view. A table without a height column is ground level.
% A table without Show checks every row.
if ~istable(T) || width(T) < 3
    error("towercheck:places", "Locations must be a table of Role, East, North, and Height.");
end
vars = string(T.Properties.VariableNames);
if any(vars == "Role")
    role = string(T.Role);
    east = double(T.East);
    north = double(T.North);
    if any(vars == "Height")
        up = double(T.Height);
    else
        up = zeros(numel(east), 1);
    end
else
    role = string(T.(T.Properties.VariableNames{1}));
    east = double(T.(T.Properties.VariableNames{2}));
    north = double(T.(T.Properties.VariableNames{3}));
    if width(T) >= 4 && T.Properties.VariableNames{4} ~= "Show"
        up = double(T.(T.Properties.VariableNames{4}));
    else
        up = zeros(numel(east), 1);
    end
end
names = towercheck.placeRoleNames();
if any(~ismember(role, names))
    error("towercheck:places", "Role must be one of: %s.", strjoin(names, ", "));
end
role = categorical(role, names, Protected=true);
east = east(:);
north = north(:);
up = up(:);
if any(vars == "Show")
    show = logical(T.Show);
else
    show = true(size(east));
end
show = show(:);
T = table(role, east, north, up, show, VariableNames=["Role", "East", "North", "Height", "Show"]);
T.Label = towercheck.placeLabels(T);
T = movevars(T, "Label", "Before", 1);
end
