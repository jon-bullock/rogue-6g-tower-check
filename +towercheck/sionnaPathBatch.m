function listed = sionnaPathBatch(txPos, receivers, scene, txHeight, fc)
% Paths for many phones and one tower. receivers is [east north height], one row each.
% A row with no arrival comes back as an empty path list.
scene = towercheck.parseScene(scene);
txHeight = towercheck.parseHeight(txHeight);
if nargin < 5 || isempty(fc)
    fc = towercheck.constants().fc;
end
pythonExe = towercheck.sionnaPython();
script = fullfile(fileparts(fileparts(mfilename("fullpath"))), "sionna", "link_paths.py");
rx = cell(size(receivers, 1), 1);
for k = 1:size(receivers, 1)
    rx{k} = receivers(k, :);
end
request = struct("tx", [txPos(1), txPos(2), txHeight], "rx", {rx}, "fc", fc, ...
    "scene", scene, "paths", towercheck.pathOptions());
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
if status ~= 0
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
    error("towercheck:sionna", "%s", reason);
end
text = string(fileread(outFile));
delete(outFile);
rows = splitlines(text);
listed = cell(size(receivers, 1), 1);
cursor = 0;
for k = 1:numel(rows)
    line = strtrim(rows(k));
    if strlength(line) == 0
        continue
    end
    cursor = cursor + 1;
    listed{cursor} = packPaths(jsondecode(line));
end
if cursor ~= size(receivers, 1)
    error("towercheck:sionna", "Sionna returned %d links for %d phones.", cursor, size(receivers, 1));
end
end

function paths = packPaths(row)
if ~isfield(row, "n") || row.n == 0
    paths = struct("tau", {}, "real", {}, "imag", {}, "sin_bearing", {}, "north_bearing", {}, "kind", {});
    return
end
n = row.n;
paths = repmat(struct("tau", 0, "real", 0, "imag", 0, "sin_bearing", 0, "north_bearing", 0, "kind", "arrival"), n, 1);
tau = row.tau(:);
realPart = row.real(:);
imagPart = row.imag(:);
east = row.sin_bearing(:);
north = row.north_bearing(:);
kind = repmat("arrival", n, 1);
if isfield(row, "kind") && ~isempty(row.kind)
    named = string(row.kind);
    named = named(:);
    if numel(named) == n
        kind = named;
    end
end
for k = 1:n
    paths(k).tau = tau(k);
    paths(k).real = realPart(k);
    paths(k).imag = imagPart(k);
    paths(k).sin_bearing = east(k);
    paths(k).north_bearing = north(k);
    paths(k).kind = kind(k);
end
end
