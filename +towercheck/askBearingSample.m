function sample = askBearingSample(channel, scene)
% Ask for the bearing-network sample. Cancel returns an empty sample.
% Heights are a list. East and north are the two ends of the box, in meters.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "matlab";
end
if nargin < 2 || strlength(string(scene)) == 0
    scene = "empty";
end
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
bounds = [];
if channel == "sionna"
    bounds = towercheck.sceneBounds(scene);
end
if isempty(bounds)
    eastDefault = "-400, 400";
    northDefault = "-300, 300";
else
    eastDefault = sprintf("%.3f, %.3f", bounds(1), bounds(4));
    northDefault = sprintf("%.3f, %.3f", bounds(2), bounds(5));
end
answer = inputdlg( ...
    ["Location count", "Heights (m)", "Seed", "East min, east max", "North min, north max"], ...
    "Bearing enrollment", [1 48], ...
    ["3000", "1, 5, 10", "21", eastDefault, northDefault]);
if isempty(answer)
    sample = [];
    return
end
sample.count = str2double(strtrim(answer{1}));
sample.heights = numberList(answer{2});
sample.seed = str2double(strtrim(answer{3}));
sample.eastLim = numberList(answer{4});
sample.northLim = numberList(answer{5});
if ~isscalar(sample.count) || ~isfinite(sample.count) || sample.count < 5 || sample.count ~= round(sample.count)
    error("towercheck:bearing", "Location count needs to be a whole number of at least 5.");
end
sample.count = round(sample.count);
if isempty(sample.heights) || any(~isfinite(sample.heights)) || any(sample.heights < 0)
    error("towercheck:bearing", "Heights need to be finite meters, zero or higher.");
end
if ~isscalar(sample.seed) || ~isfinite(sample.seed)
    error("towercheck:bearing", "Seed needs to be a finite number.");
end
if numel(sample.eastLim) ~= 2 || numel(sample.northLim) ~= 2 || sample.eastLim(2) <= sample.eastLim(1) || sample.northLim(2) <= sample.northLim(1)
    error("towercheck:bearing", "East and north each need a minimum and a larger maximum.");
end
sample.heights = sample.heights(:).';
sample.eastLim = sample.eastLim(:).';
sample.northLim = sample.northLim(:).';
end

function values = numberList(text)
parts = split(string(text), [",", ";"]);
values = [];
for k = 1:numel(parts)
    piece = strtrim(parts(k));
    if strlength(piece) == 0
        continue
    end
    values(end + 1) = str2double(piece); %#ok<AGROW>
end
end
