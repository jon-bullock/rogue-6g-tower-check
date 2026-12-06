function result = sionnaPaths(txPos, rxPos, scene, txHeight, rxHeight)
% Direct path, wall bounces, and the corner bend for one tower and one phone.
% txPos and rxPos are [east north] in meters. Heights are meters above the ground.
% scene is "empty" or a built-in Sionna scene. A repeated link reuses its paths.
if nargin < 3
    scene = "empty";
end
if nargin < 4
    txHeight = 0;
end
if nargin < 5
    rxHeight = 0;
end
scene = towercheck.parseScene(scene);
txHeight = towercheck.parseHeight(txHeight);
rxHeight = towercheck.parseHeight(rxHeight);
persistent cache
if isempty(cache)
    cache = containers.Map("KeyType", "char", "ValueType", "any");
end
paths = towercheck.pathOptions();
carrierHz = towercheck.constants().fc;
token = sprintf("%d%d%d%d%d%d|%d", paths.los, paths.specularReflection, paths.diffuseReflection, ...
    paths.refraction, paths.diffraction, paths.edgeDiffraction, paths.maxDepth);
key = sprintf("paths|%s|%.3f,%.3f,%.3f|%.3f,%.3f,%.3f|%.0f|%s", scene, txPos(1), txPos(2), txHeight, rxPos(1), rxPos(2), rxHeight, carrierHz, token);
if isKey(cache, key)
    result = cache(key);
    return
end
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "link_paths.py");
tx = [txPos(1) txPos(2) txHeight];
rx = [rxPos(1) rxPos(2) rxHeight];
reqFile = tempname + ".json";
outFile = tempname + ".json";
fid = fopen(reqFile, "w");
request = struct("tx", tx, "rx", rx, "fc", carrierHz, "scene", scene, "paths", paths);
fwrite(fid, jsonencode(request));
fclose(fid);
cmd = sprintf('"%s" "%s" "%s" "%s"', pythonExe, script, reqFile, outFile);
[status, message] = system(cmd);
if isfile(reqFile)
    delete(reqFile);
end
if status ~= 0
    lines = splitlines(string(message));
    reason = lines(contains(lines, "RuntimeError:"));
    if isempty(reason)
        reason = strtrim(string(message));
    else
        reason = strtrim(extractAfter(reason(end), "RuntimeError:"));
    end
    result.paths = struct("tau", {}, "real", {}, "imag", {}, "sin_bearing", {}, "kind", {});
    result.distanceM = NaN;
    result.reason = reason;
    cache(key) = result;
    return
end
raw = jsondecode(fileread(outFile));
if isfile(outFile)
    delete(outFile);
end
result.paths = raw.paths;
result.distanceM = result.paths(1).tau * 299792458;
result.reason = "";
cache(key) = result;
end
