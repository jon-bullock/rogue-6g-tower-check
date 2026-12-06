function phones = placeOpenPhones(scene, count, seed, center)
% Open-air phones in one Sionna scene. Each row is east, north, and height.
% The draw is even across the scene box, 1.5 m above the street.
% A roof is dropped. A hillside is kept. A phone under an overhang, or
% boxed in by walls, is dropped.
% The empty scene draws the same count inside a 1000 m square centered on
% the legitimate tower, at 1.5 m. center defaults to [0, 0].
if nargin < 4
    center = [0, 0];
end
scene = towercheck.parseScene(scene);
if scene == "empty"
    if count < 5 || count ~= round(count)
        error("towercheck:geom", "UE count needs to be a whole number of at least 5.");
    end
    box = towercheck.emptyFieldBox(center);
    rng(round(seed), "twister");
    phones = [box(1) + (box(4) - box(1)) * rand(count, 1), box(2) + (box(5) - box(2)) * rand(count, 1), 1.5 * ones(count, 1)];
    fprintf("Open-air phones %d in empty, 1.5 m above the ground. Square centered on [%.4g, %.4g], side 1000 m.\n", ...
        count, center(1), center(2));
    return
end
if count < 5 || count ~= round(count)
    error("towercheck:geom", "UE count needs to be a whole number of at least 5.");
end
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "open_phones.py");
request = struct("scene", scene, "count", round(count), "seed", round(seed));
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
raw = listed.phones;
if numel(raw) < count
    error("towercheck:geom", "Found %d open-air phones in %s. Asked for %d.", numel(raw), scene, count);
end
phones = zeros(count, 3);
for k = 1:count
    phones(k, :) = [double(raw(k).east), double(raw(k).north), double(raw(k).height)];
end
fprintf("Open-air phones %d in %s, 1.5 m above the street. Tried %d, dropped %d on a roof, %d with no street, %d overhead, %d boxed in by walls.\n", ...
    count, scene, listed.tried, listed.rejected_roof, listed.rejected_no_street, listed.rejected_overhead, listed.rejected_boxed_in);
end
