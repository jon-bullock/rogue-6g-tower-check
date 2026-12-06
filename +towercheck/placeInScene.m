function [east, north, height] = placeInScene(scene, east, north)
% Move each east-north point onto the scene and set its height.
% A point that already has a surface stays there. Its height is 0.5 m above that surface.
% A point with no surface moves to another surface in the scene, spread away from the others.
% The empty scene keeps the coordinates and uses height 0.
scene = towercheck.parseScene(scene);
east = double(east(:));
north = double(north(:));
height = zeros(numel(east), 1);
if scene == "empty" || numel(east) == 0
    return
end
cache = readCache();
[cachedEast, cachedNorth, cachedHeight, found] = fromPlacement(cache, scene, east, north);
if found
    east = cachedEast;
    north = cachedNorth;
    height = cachedHeight;
    return
end
rows = askSionna(scene, east, north);
east = columnOf(rows, "east");
north = columnOf(rows, "north");
height = columnOf(rows, "height");
cache = storePlacement(cache, scene, columnOf(rows, "from_east"), columnOf(rows, "from_north"), east, north, height);
writeCache(cache);
end

function cache = readCache()
file = cacheFile();
if ~isfile(file)
    cache = struct("clearance_m", 0.5, "scenes", struct(), "placements", struct());
    return
end
cache = jsondecode(fileread(file));
if ~isfield(cache, "clearance_m") || abs(double(cache.clearance_m) - 0.5) > 1e-9
    cache = struct("clearance_m", 0.5, "scenes", struct(), "placements", struct());
end
if ~isfield(cache, "scenes")
    cache.scenes = struct();
end
if ~isfield(cache, "placements")
    cache.placements = struct();
end
end

function writeCache(cache)
file = cacheFile();
fid = fopen(file, "w");
if fid < 0
    return
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, jsonencode(cache));
clear cleaner
end

function file = cacheFile()
file = fullfile(towercheck.dataFolder("settings"), "scene_ground.json");
end

function [east, north, height, found] = fromPlacement(cache, scene, east, north)
height = zeros(numel(east), 1);
found = false;
if ~isfield(cache.placements, scene)
    return
end
items = cache.placements.(scene);
if ~isstruct(items)
    return
end
for k = 1:numel(items)
    fromEast = double(items(k).from_east(:));
    fromNorth = double(items(k).from_north(:));
    if numel(fromEast) ~= numel(east) || numel(fromNorth) ~= numel(north)
        continue
    end
    if max(abs(fromEast - east)) <= 1e-3 && max(abs(fromNorth - north)) <= 1e-3
        east = double(items(k).east(:));
        north = double(items(k).north(:));
        height = double(items(k).height(:));
        found = true;
        return
    end
end
end

function values = columnOf(item, field)
values = reshape(double([item.(field)]), [], 1);
end

function rows = askSionna(scene, east, north)
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "ground_height.py");
points = cell(numel(east), 1);
for k = 1:numel(east)
    points{k} = [east(k), north(k)];
end
reqFile = tempname + ".json";
outFile = tempname + ".json";
req = struct("scene", scene, "place", true);
req.points = points;
fid = fopen(reqFile, "w");
fwrite(fid, jsonencode(req));
fclose(fid);
cmd = sprintf('"%s" "%s" "%s" "%s"', pythonExe, script, reqFile, outFile);
[status, message] = system(cmd);
if isfile(reqFile)
    delete(reqFile);
end
if status ~= 0 || ~isfile(outFile)
    error("towercheck:sionna", "Placing the radios failed.\n%s", message);
end
raw = jsondecode(fileread(outFile));
delete(outFile);
rows = raw.rows;
if isstruct(rows)
    rows = rows(:);
end
end

function cache = storePlacement(cache, scene, fromEast, fromNorth, east, north, height)
entry = struct("from_east", fromEast(:), "from_north", fromNorth(:), ...
    "east", east(:), "north", north(:), "height", height(:));
if ~isfield(cache.placements, scene)
    cache.placements.(scene) = entry;
    return
end
cache.placements.(scene) = [cache.placements.(scene); entry];
end
