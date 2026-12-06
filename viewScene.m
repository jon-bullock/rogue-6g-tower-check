function viewScene(scene, towerHeight, phoneHeight, places, scope)
% Open the Sionna 3D view in the browser.
% From the Matlab folder: viewScene
% scene is "empty" or a built-in name such as "san_francisco".
% Heights are meters. The command with no heights uses a 10 m tower and 1.5 m phones.
% places is the location table. Checked Show rows are drawn. With no table, the page uses the tower and the four saved phones.
% scope chooses observers, legitimate, rogues, and ues. "all" draws every group that is checked.
% The page draws the direct path, wall bounces, and the bend around a corner.
here = fileparts(mfilename("fullpath"));
addpath(here);
if nargin < 1 || strlength(string(scene)) == 0
    scene = "san_francisco";
end
if nargin < 2
    towerHeight = 10;
end
if nargin < 3
    phoneHeight = 1.5;
end
if nargin < 4
    places = [];
end
if nargin < 5 || isempty(scope)
    scope = "all";
end
scene = towercheck.parseScene(scene);
towerHeight = towercheck.parseHeight(towerHeight);
phoneHeight = towercheck.parseHeight(phoneHeight);
pythonExe = towercheck.sionnaPython();
script = fullfile(here, "sionna", "view_scene.py");
specFile = writePlaceSpec(places, scope, towercheck.pathOptions());
cmd = sprintf('"%s" "%s" "%s" %.8g %.8g "%s"', pythonExe, script, scene, towerHeight, phoneHeight, specFile);
[status, message] = system(cmd);
if status ~= 0
    error("Sionna viewer failed.\n%s", message);
end
fprintf("%s", message);
end

function specFile = writePlaceSpec(places, scope, paths)
spec = struct();
spec.paths = paths;
spec.fc = towercheck.constants().fc;
if towercheck.hasPlaces(places)
    chosen = towercheck.viewerRadios(places, scope);
    spec.transmitters = pairList(chosen.transmitters);
    spec.phones = pairList(chosen.phones);
    spec.observers = pairList(chosen.observers);
    spec.transmitterNames = nameList(chosen.transmitterNames);
    spec.phoneNames = nameList(chosen.phoneNames);
    spec.observerNames = nameList(chosen.observerNames);
    spec.caption = chosen.caption;
end
specFile = tempname + ".json";
fid = fopen(specFile, "w");
if fid < 0
    error("Could not write the viewer locations.");
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, jsonencode(spec));
clear cleaner
end

function rows = nameList(names)
% One JSON string per name. A bare string would not stay a list.
names = string(names);
rows = cell(numel(names), 1);
for k = 1:numel(names)
    rows{k} = char(names(k));
end
end

function rows = pairList(xy)
% One JSON row per site, [east, north, height]. A numeric matrix would flatten a single site.
if isempty(xy)
    rows = cell(0, 1);
    return
end
rows = cell(size(xy, 1), 1);
for k = 1:size(xy, 1)
    rows{k} = reshape(xy(k, :), 1, []);
end
end
