function saveSceneDefaults(scene, observers, rogues, places)
% Store one location table as the defaults for one Sionna scene.
% Every trial uses that same table. MATLAB propagate does not read this file.
scene = towercheck.parseScene(scene);
if scene == "empty"
    error("towercheck:places", "The empty scene keeps the open-field sites.");
end
file = defaultsFile();
if isfile(file)
    saved = jsondecode(fileread(file));
    if ~isstruct(saved)
        saved = struct();
    end
else
    saved = struct();
end
entry = struct();
entry.observers = rowsOf(observers);
entry.rogues = rowsOf(rogues);
entry.places = rowsOf(places);
saved.(scene) = entry;
fid = fopen(file, "w");
if fid < 0
    error("towercheck:places", "Could not write the scene defaults.");
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, jsonencode(saved, PrettyPrint=true));
clear cleaner
end

function rows = rowsOf(T)
T = towercheck.normalizePlaces(T);
rows = struct("role", {}, "east", {}, "north", {}, "height", {}, "show", {});
for i = 1:height(T)
    rows(i).role = char(string(T.Role(i))); %#ok<AGROW>
    rows(i).east = double(T.East(i));
    rows(i).north = double(T.North(i));
    rows(i).height = double(T.Height(i));
    rows(i).show = logical(T.Show(i));
end
end

function file = defaultsFile()
file = fullfile(towercheck.dataFolder("settings"), "scene_defaults.json");
end
