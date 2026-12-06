function [observers, rogues, places, found] = loadSceneDefaults(scene)
% One location table last saved for a Sionna scene. Every trial uses it.
% found is false when that scene has no saved locations yet.
% An older file stored a different table per trial. Those files use the Trial 2 table.
scene = towercheck.parseScene(scene);
observers = emptyPlaces();
rogues = emptyPlaces();
places = emptyPlaces();
found = false;
file = defaultsFile();
if scene == "empty" || ~isfile(file)
    return
end
saved = jsondecode(fileread(file));
if ~isstruct(saved) || ~isfield(saved, scene)
    return
end
entry = saved.(scene);
observers = tableOf(entry.observers);
rogues = tableOf(entry.rogues);
places = sharedPlaces(entry);
found = true;
end

function places = sharedPlaces(entry)
if isfield(entry, "places")
    places = tableOf(entry.places);
    return
end
if isfield(entry, "t2")
    places = tableOf(entry.t2);
    return
end
ids = string(fieldnames(entry));
ids = ids(ids ~= "observers" & ids ~= "rogues");
if isempty(ids)
    places = emptyPlaces();
    return
end
places = tableOf(entry.(ids(1)));
end

function T = tableOf(rows)
if isempty(rows)
    T = emptyPlaces();
    return
end
role = reshape(string({rows.role}), [], 1);
east = reshape(double([rows.east]), [], 1);
north = reshape(double([rows.north]), [], 1);
up = reshape(double([rows.height]), [], 1);
show = reshape(logical([rows.show]), [], 1);
T = towercheck.normalizePlaces(table(role, east, north, up, show, ...
    VariableNames=["Role", "East", "North", "Height", "Show"]));
end

function T = emptyPlaces()
T = towercheck.normalizePlaces(table(strings(0, 1), zeros(0, 1), zeros(0, 1), zeros(0, 1), false(0, 1), ...
    VariableNames=["Role", "East", "North", "Height", "Show"]));
end

function file = defaultsFile()
file = fullfile(towercheck.dataFolder("settings"), "scene_defaults.json");
end
