function h = groundHeights(scene, east, north)
% Device height for each east-north point, from the surface under that point.
% The ray starts above the scene and goes down. The stored height is 0.5 m above the hit.
% A point inside the scene box with no surface uses 0.5 m. A point outside stays at 0.
scene = towercheck.parseScene(scene);
east = double(east(:));
north = double(north(:));
h = zeros(numel(east), 1);
if scene == "empty" || numel(east) == 0
    return
end
cache = readCache();
[h, missEast, missNorth, missAt] = fromCache(cache, scene, east, north, h);
if isempty(missEast)
    return
end
found = askSionna(scene, missEast, missNorth);
cache = storeRows(cache, scene, found);
writeCache(cache);
for k = 1:numel(missAt)
    if found(k).hit
        h(missAt(k)) = double(found(k).height);
    elseif insideBox(scene, missEast(k), missNorth(k))
        h(missAt(k)) = 0.5;
    end
end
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
text = jsonencode(cache);
fid = fopen(file, "w");
if fid < 0
    return
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, text);
clear cleaner
end

function file = cacheFile()
file = fullfile(towercheck.dataFolder("settings"), "scene_ground.json");
end

function [h, missEast, missNorth, missAt] = fromCache(cache, scene, east, north, h)
missEast = zeros(0, 1);
missNorth = zeros(0, 1);
missAt = zeros(0, 1);
known = knownPoints(cache, scene);
for k = 1:numel(east)
    if isempty(known)
        missEast(end + 1, 1) = east(k); %#ok<AGROW>
        missNorth(end + 1, 1) = north(k); %#ok<AGROW>
        missAt(end + 1, 1) = k; %#ok<AGROW>
        continue
    end
    dist = hypot(known(:, 1) - east(k), known(:, 2) - north(k));
    [nearest, idx] = min(dist);
    if nearest <= 1e-3
        if known(idx, 4) > 0
            h(k) = known(idx, 3);
        elseif insideBox(scene, east(k), north(k))
            h(k) = 0.5;
        end
    else
        missEast(end + 1, 1) = east(k); %#ok<AGROW>
        missNorth(end + 1, 1) = north(k); %#ok<AGROW>
        missAt(end + 1, 1) = k; %#ok<AGROW>
    end
end
end

function known = knownPoints(cache, scene)
known = zeros(0, 4);
if ~isfield(cache.scenes, scene)
    return
end
item = cache.scenes.(scene);
if isempty(item)
    return
end
if isstruct(item)
    known = [columnOf(item, "east"), columnOf(item, "north"), columnOf(item, "height"), columnOf(item, "hit")];
    return
end
if isnumeric(item) && size(item, 2) >= 3
    known = [item(:, 1), item(:, 2), item(:, 3), ones(size(item, 1), 1)];
end
end

function inside = insideBox(scene, east, north)
bounds = towercheck.sceneBounds(scene);
inside = ~isempty(bounds) && east >= bounds(1) && east <= bounds(4) && north >= bounds(2) && north <= bounds(5);
end

function values = columnOf(item, field)
values = reshape(double([item.(field)]), [], 1);
end

function found = askSionna(scene, east, north)
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "ground_height.py");
points = cell(numel(east), 1);
for k = 1:numel(east)
    points{k} = [east(k), north(k)];
end
reqFile = tempname + ".json";
outFile = tempname + ".json";
req = struct("scene", scene);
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
    error("towercheck:sionna", "Ground height failed.\n%s", message);
end
raw = jsondecode(fileread(outFile));
delete(outFile);
found = raw.rows;
if isstruct(found)
    found = found(:);
end
end

function cache = storeRows(cache, scene, found)
rows = struct("east", {}, "north", {}, "height", {}, "hit", {});
if isfield(cache.scenes, scene)
    old = cache.scenes.(scene);
    if isstruct(old)
        rows = old(:);
    end
end
for k = 1:numel(found)
    rows(end + 1).east = double(found(k).east); %#ok<AGROW>
    rows(end).north = double(found(k).north);
    rows(end).height = double(found(k).height);
    rows(end).hit = logical(found(k).hit);
end
cache.scenes.(scene) = rows;
end
