function summary = trial1000(seed, data, wake, channel, scene, places, enrollment, phoneCount)
% One thousand phones, scored once from the legitimate tower and once from a rogue.
% The second transmitter is the Rogue off the line row, at the east, north, and height in the table.
% Both scores ask whether the signal came from the legitimate tower.
% A city phone is 1.5 m above the street. A roof is skipped. A hillside keeps its ground.
% The empty scene is a 1000 m square centered on the tower, with every phone at 1.5 m.
% The phone rows are written to Results_1000_UE.
% Two maps, one for each transmitter, are written to Results_1000_UE/maps.
% This function returns the two summary rows.
% phoneCount defaults to 1000. The window does not pass it.
if nargin < 1 || isempty(seed)
    seed = 11;
end
if nargin < 2 || strlength(string(data)) == 0
    data = "enrolled";
end
if nargin < 3 || strlength(string(wake)) == 0
    wake = "fixed";
end
if nargin < 4 || strlength(string(channel)) == 0
    channel = "matlab";
end
if nargin < 5 || strlength(string(scene)) == 0
    scene = "empty";
end
if nargin < 6
    places = [];
end
if nargin < 7 || strlength(string(enrollment)) == 0
    enrollment = "matlab";
end
if nargin < 8 || isempty(phoneCount)
    phoneCount = 1000;
end
phoneCount = round(double(phoneCount));
if ~isscalar(phoneCount) || ~isfinite(phoneCount) || phoneCount < 1
    error("towercheck:trial", "The phone count needs to be a whole number of at least 1.");
end
seed = round(double(seed));
wake = towercheck.parseWake(wake);
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
if ~towercheck.hasPlaces(places) || ~any(string(places.Role) == "Legitimate")
    error("towercheck:places", "Add a legitimate tower before the 1000 UE test.");
end
[legit, legitH] = towercheck.enrollmentTower(places);
P = towercheck.resolvePlaces(places);
rogueSites = towercheck.needSite(P.rogueOff, "rogue off the line");
rogue = rogueSites(1, :);
rogueH = P.rogueOffH(1);
if scene == "empty"
    towercheck.progressNote("Placing phones.", 0.02);
    rng(seed, "twister");
    phones = [legit(1) + (rand(phoneCount, 1) - 0.5) * 1000, legit(2) + (rand(phoneCount, 1) - 0.5) * 1000, 1.5 * ones(phoneCount, 1)];
    fprintf("1000 UE test. %d phones. Empty square centered on [%.4g, %.4g], side 1000 m, height 1.5 m, seed %d.\n", phoneCount, legit(1), legit(2), seed);
else
    towercheck.progressNote("Placing open-air phones.", 0.02);
    phones = towercheck.placeOpenPhones(scene, phoneCount, seed);
    fprintf("1000 UE test. %d open-air phones in %s, seed %d. Height is the ground plus 1.5 m.\n", phoneCount, scene, seed);
end
fprintf("Legitimate tower [%.4g, %.4g], height %.4g m.\n", legit(1), legit(2), legitH);
fprintf("Rogue off the line [%.4g, %.4g], height %.4g m. Both scores use the legitimate tower.\n", rogue(1), rogue(2), rogueH);
towercheck.progressNote("Loading the enrollment.", 0.04);
S = towercheck.beginTrial(enrollment, scene, channel);
[tx, ~] = towercheck.selectData(S, data);
towercheck.noteWake(wake);
towercheck.noteChannel(channel);
towercheck.noteScene(channel, scene);
geometric = isfield(S, "bearing") && isstruct(S.bearing) && isfield(S.bearing, "kind") && string(S.bearing.kind) == "geometric";
rng(S.rngTrial);
legitRows = scorePhones(S, phones, tx, legit, legitH, legit, legitH, wake, channel, scene, geometric, "Legitimate", 0.05, 0.45);
rng(S.rngTrial);
rogueRows = scorePhones(S, phones, tx, rogue, rogueH, legit, legitH, wake, channel, scene, geometric, "Rogue", 0.50, 0.45);
towercheck.progressNote("Writing the phone rows and maps.", 0.96);
file = writePhones(scene, seed, phones, legitRows, rogueRows);
[legitMap, rogueMap] = writeMaps(scene, seed, phones, legitRows, rogueRows, legit, rogue);
summary = summaryTable(legitRows, rogueRows);
disp(summary);
fprintf("Phone rows written to %s\n", file);
fprintf("Maps written to %s and %s\n", legitMap, rogueMap);
end

function rows = scorePhones(S, phones, tx, txPos, txH, expectPos, expectH, wake, channel, scene, geometric, label, frac0, fracSpan)
n = size(phones, 1);
rows = blankRows(n);
fprintf("Scoring %d phones from %s [%.4g, %.4g].\n", n, label, txPos(1), txPos(2));
if channel == "sionna"
    links = cell(n, 1);
    batch = 150;
    for start = 1:batch:n
        stop = min(start + batch - 1, n);
        towercheck.progressNote(sprintf("Recording %s, phones %d to %d.", label, start, stop), ...
            frac0 + fracSpan * 0.8 * stop / n);
        got = towercheck.sionnaPathBatch(txPos, phones(start:stop, :), scene, txH, S.fc);
        links(start:stop) = got(:);
    end
    for k = 1:n
        if k == 1 || k == n || mod(k, 20) == 0
            towercheck.progressNote(sprintf("Scoring %s, phone %d of %d.", label, k, n), ...
                frac0 + fracSpan * (0.8 + 0.2 * k / n));
        end
        if isempty(links{k})
            continue
        end
        wakeSamples = [];
        if wake == "random"
            wakeSamples = randi([0, numel(tx) - 1]);
        end
        [a1, a2, a3, a4, sigPower] = towercheck.applyPaths(tx, S.fs, links{k}, S.c, S.lambda, S.dAnt, 0, wakeSamples);
        rx1 = towercheck.addNoise(a1, sigPower, S.snrDb);
        rx2 = towercheck.addNoise(a2, sigPower, S.snrDb);
        rx3 = towercheck.addNoise(a3, sigPower, S.snrDb);
        rx4 = towercheck.addNoise(a4, sigPower, S.snrDb);
        rows(k) = quietRow(S, sprintf("UE%d", k), rx1, rx2, rx3, rx4, phones(k, 1:2), wakeSamples, numel(tx), expectH, phones(k, 3), expectPos, geometric);
    end
else
    for k = 1:n
        if k == 1 || k == n || mod(k, 20) == 0
            towercheck.progressNote(sprintf("Scoring %s, phone %d of %d.", label, k, n), ...
                frac0 + fracSpan * k / n);
        end
        if wake == "fixed"
            [rx1, rx2, rx3, rx4] = towercheck.receiveSnapshot(tx, S.fs, txPos, phones(k, 1:2), S.snrDb, S.c, S.lambda, S.dAnt, 0, channel, scene, txH, phones(k, 3));
            wakeSamples = [];
        else
            wakeSamples = randi([0, numel(tx) - 1]);
            [rx1, rx2, rx3, rx4] = towercheck.receiveWake(tx, S.fs, txPos, phones(k, 1:2), S.snrDb, S.c, S.lambda, S.dAnt, 0, wakeSamples, channel, scene, txH, phones(k, 3));
        end
        rows(k) = quietRow(S, sprintf("UE%d", k), rx1, rx2, rx3, rx4, phones(k, 1:2), wakeSamples, numel(tx), expectH, phones(k, 3), expectPos, geometric);
    end
end
fprintf("Reached %d. Autoencoder %d. Bearing %d. Both %d.\n", nnz([rows.heard]), nnz([rows.ae]), nnz([rows.bearing]), nnz([rows.both]));
end

function row = quietRow(S, name, rx1, rx2, rx3, rx4, uePos, wakeSamples, periodSamples, towerH, phoneH, predPos, geometric)
R = towercheck.emptyLog();
scored = @() towercheck.scoreMeasured(S, R, name, rx1, rx2, rx3, rx4, uePos, wakeSamples, periodSamples, towerH, phoneH, predPos);
assert(isa(scored, "function_handle"));
try
    [~, R] = evalc("scored()");
catch
    row = blankRows(1);
    row.heard = true;
    row.call = "Not scored";
    return
end
item = R(end);
row = blankRows(1);
row.heard = true;
row.dz = item.dz;
row.dp = item.dp;
row.call = string(item.call);
row.ae = isfinite(item.dz) && item.dz <= S.gammaV2;
if geometric
    row.bearing = isfinite(item.dp) && item.dp >= 0.5;
else
    row.bearing = isfinite(item.dp) && item.dp <= S.gammaP;
end
row.both = logical(item.accept);
end

function rows = blankRows(n)
one = struct("heard", false, "dz", NaN, "dp", NaN, "ae", false, "bearing", false, "both", false, "call", "No path");
rows = repmat(one, n, 1);
end

function summary = summaryTable(legitRows, rogueRows)
summary = table(["Legitimate"; "Rogue"], [nnz([legitRows.heard]); nnz([rogueRows.heard])], ...
    [nnz([legitRows.ae]); nnz([rogueRows.ae])], [nnz([legitRows.bearing]); nnz([rogueRows.bearing])], ...
    [nnz([legitRows.both]); nnz([rogueRows.both])], ...
    VariableNames=["Transmitter", "Reached", "Autoencoder", "Bearing", "Both"]);
end

function file = writePhones(scene, seed, phones, legitRows, rogueRows)
root = fileparts(fileparts(mfilename("fullpath")));
outDir = fullfile(root, "Results_1000_UE");
if ~isfolder(outDir)
    mkdir(outDir);
end
file = fullfile(outDir, scene + "_seed" + seed + ".csv");
T = table(phones(:, 1), phones(:, 2), phones(:, 3), ...
    [legitRows.heard].', [legitRows.dz].', [legitRows.dp].', [legitRows.ae].', [legitRows.bearing].', [legitRows.both].', string({legitRows.call}).', ...
    [rogueRows.heard].', [rogueRows.dz].', [rogueRows.dp].', [rogueRows.ae].', [rogueRows.bearing].', [rogueRows.both].', string({rogueRows.call}).', ...
    VariableNames=["East", "North", "Height", ...
    "LegitHeard", "LegitDz", "LegitDp", "LegitAe", "LegitBearing", "LegitBoth", "LegitCall", ...
    "RogueHeard", "RogueDz", "RogueDp", "RogueAe", "RogueBearing", "RogueBoth", "RogueCall"]);
writetable(T, file);
end

function [legitMap, rogueMap] = writeMaps(scene, seed, phones, legitRows, rogueRows, legit, rogue)
root = fileparts(fileparts(mfilename("fullpath")));
mapDir = fullfile(root, "Results_1000_UE", "maps");
if ~isfolder(mapDir)
    mkdir(mapDir);
end
legitMap = fullfile(mapDir, scene + "_seed" + seed + "_legitimate.png");
rogueMap = fullfile(mapDir, scene + "_seed" + seed + "_rogue.png");
towercheck.saveOutcomeMap(legitMap, phones, legitRows, legit, rogue, scene + " seed " + seed + " legitimate tower");
towercheck.saveOutcomeMap(rogueMap, phones, rogueRows, legit, rogue, scene + " seed " + seed + " rogue");
end
