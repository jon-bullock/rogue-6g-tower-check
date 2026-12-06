function [sites, holdout] = drawRogueSites(bounds, towerPos, nTrain, towerH, seed, scene)
% Random rogue sites on the street of one scene, plus one site left out.
% Each of those sites is more than 50 m from the legitimate tower and from the other sites.
% Every rogue antenna, including the neighbor and the left-out tower, is at the legitimate tower height.
% One more trained site sits 200 to 400 m out.
if nargin < 6 || strlength(string(scene)) == 0
    error("towercheck:geom", "Choose a Sionna scene before placing rogue towers.");
end
scene = towercheck.parseScene(scene);
if nTrain < 16 || nTrain ~= round(nTrain)
    error("towercheck:geom", "Rogue towers need to be a whole number of at least 16.");
end
if numel(bounds) < 6 || any(~isfinite(bounds))
    error("towercheck:geom", "The scene needs a bounding box.");
end
if scene == "empty"
    [sites, holdout] = emptyRogues(bounds, towerPos, nTrain, towerH, seed);
    return
end
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "place_rogues.py");
request = struct( ...
    "scene", scene, ...
    "tower", [towerPos(1), towerPos(2), towerH], ...
    "count", round(nTrain), ...
    "seed", round(seed), ...
    "bounds", bounds(:).');
reqFile = tempname + ".json";
outFile = tempname + ".json";
fid = fopen(reqFile, "w");
fwrite(fid, jsonencode(request));
fclose(fid);
cmd = sprintf('"%s" "%s" "%s" "%s"', pythonExe, script, reqFile, outFile);
[status, message] = system(cmd);
if isfile(reqFile)
    delete(reqFile);
end
if status ~= 0 || ~isfile(outFile)
    if isfile(outFile)
        delete(outFile);
    end
    lines = splitlines(string(message));
    reason = lines(contains(lines, "RuntimeError:"));
    if isempty(reason)
        reason = strtrim(string(message));
    else
        reason = strtrim(extractAfter(reason(end), "RuntimeError:"));
    end
    error("towercheck:geom", "%s", reason);
end
listed = jsondecode(fileread(outFile));
delete(outFile);
raw = listed.sites;
if numel(raw) < nTrain + 1
    error("towercheck:geom", "Found %d street sites for rogue towers. Asked for %d.", numel(raw), nTrain + 1);
end
sites = zeros(numel(raw), 3);
for k = 1:numel(raw)
    sites(k, :) = [double(raw(k).east), double(raw(k).north), double(raw(k).height)];
end
holdout = [double(listed.holdout.east), double(listed.holdout.north), double(listed.holdout.height)];
fprintf("Street under the legitimate tower %.4g m. Every rogue antenna is at %.4g m. Tried %d, dropped %d on a roof.\n", ...
    listed.street_under_tower, towerH, listed.tried, listed.rejected_roof);
noteNeighbor(sites(end, :), towerPos);
end

function [sites, holdout] = emptyRogues(bounds, towerPos, nTrain, towerH, seed)
% Flat-ground rogues inside the empty-scene square, plus one left out.
% Height matches the legitimate tower. Sites stay more than 50 m apart.
rng(round(seed), "twister");
need = nTrain + 1;
kept = zeros(0, 3);
tried = 0;
while size(kept, 1) < need && tried < 200000
    tried = tried + 1;
    east = bounds(1) + (bounds(4) - bounds(1)) * rand();
    north = bounds(2) + (bounds(5) - bounds(2)) * rand();
    if hypot(east - towerPos(1), north - towerPos(2)) <= 50
        continue
    end
    if ~isempty(kept) && any(hypot(kept(:, 1) - east, kept(:, 2) - north) <= 50)
        continue
    end
    kept(end + 1, :) = [east, north, towerH]; %#ok<AGROW>
end
if size(kept, 1) < need
    error("towercheck:geom", "Found %d open-field sites for rogue towers. Asked for %d.", size(kept, 1), nTrain);
end
sites = kept(1:nTrain, :);
holdout = kept(nTrain + 1, :);
sites = [sites; sameHeightNeighbor(bounds, towerPos, towerH, [sites; holdout])];
fprintf("Street under the legitimate tower 0 m. Every rogue antenna is at %.4g m. Tried %d, dropped 0 on a roof.\n", towerH, tried);
noteNeighbor(sites(end, :), towerPos);
end

function neighbor = sameHeightNeighbor(bounds, towerPos, towerH, blocked)
% One trained rogue at the tower height, 200 to 400 m out.
avoid = [towerPos(1) + 100, towerPos(2) + 100; towerPos(1) + 300, towerPos(2) + 100];
for k = 1:40000 %#ok<NASGU>
    radius = 200 + 200 * rand();
    ang = 2 * pi * rand();
    east = towerPos(1) + radius * cos(ang);
    north = towerPos(2) + radius * sin(ang);
    if east < bounds(1) || east > bounds(4) || north < bounds(2) || north > bounds(5)
        continue
    end
    if any(hypot(blocked(:, 1) - east, blocked(:, 2) - north) <= 50)
        continue
    end
    if any(hypot(avoid(:, 1) - east, avoid(:, 2) - north) <= 50)
        continue
    end
    neighbor = [east, north, towerH];
    return
end
error("towercheck:geom", "No open-field site 200 to 400 m from the tower was free for the same-height rogue.");
end

function noteNeighbor(neighbor, towerPos)
dist = hypot(neighbor(1) - towerPos(1), neighbor(2) - towerPos(2));
fprintf("Same-height neighbor [%.4g, %.4g], antenna %.4g m, %.4g m from the tower. It stays in the fit.\n", ...
    neighbor(1), neighbor(2), neighbor(3), dist);
end
