function S = enrollBearing(channel, scene, places, sample)
% Fit the bearing network for one scene and save it in the existing enrollment file.
% This does not retrain the autoencoder. The dialog, or sample, chooses the phones.
% Each phone is recorded with no noise. A phone with no PSS lock is dropped.
% The targets are the lock, the excess over the straight line, and whether that line is open.
% sample.skipSave leaves the enrollment file unchanged and still returns the fit.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "matlab";
end
if nargin < 2 || strlength(string(scene)) == 0
    scene = "empty";
end
if nargin < 3
    places = [];
end
if nargin < 4
    sample = [];
end
channel = towercheck.parseChannel(channel);
if channel == "matlab"
    scene = "empty";
else
    scene = towercheck.parseScene(scene);
end
if isempty(sample)
    sample = towercheck.askBearingSample(channel, scene);
end
if isempty(sample)
    error("towercheck:bearing", "Bearing enrollment cancelled.");
end
S = towercheck.readEnrollment(channel);
priorSignal = towercheck.signalOptions();
towercheck.signalOptions(towercheck.trainedSignal(S));
cleanupSignal = onCleanup(@() restoreSignal(priorSignal)); %#ok<NASGU>
[towerPos, towerH] = towercheck.enrollmentTower(places);
fprintf("Bearing enrollment on the %s channel", channel);
if channel == "sionna"
    fprintf(", scene %s", scene);
end
fprintf(".\n");
fprintf("%s\n", towercheck.pathSentence(towercheck.pathOptions()));
fprintf("Tower [%g, %g], height %.4g m. %d locations, heights %s, seed %.4g.\n", ...
    towerPos(1), towerPos(2), towerH, sample.count, mat2str(sample.heights), sample.seed);
fprintf("East [%g, %g], north [%g, %g].\n", sample.eastLim(1), sample.eastLim(2), sample.northLim(1), sample.northLim(2));

rngState = rng;
rng(sample.seed, "twister");
phoneEast = sample.eastLim(1) + diff(sample.eastLim) * rand(sample.count, 1);
phoneNorth = sample.northLim(1) + diff(sample.northLim) * rand(sample.count, 1);
rng(rngState);

nH = numel(sample.heights);
nAll = sample.count * nH;
loc = zeros(nAll, 1);
east = zeros(nAll, 1);
north = zeros(nAll, 1);
height = zeros(nAll, 1);
delayM = nan(nAll, 1);
east12 = nan(nAll, 1);
east34 = nan(nAll, 1);
north13 = nan(nAll, 1);
north24 = nan(nAll, 1);
losFlag = nan(nAll, 1);
excessM = nan(nAll, 1);
lockOnLine = nan(nAll, 1);
directGap = nan(nAll, 1);
cursor = 0;
sampleM = S.c / S.fs;
gate = sqrt(S.gammaP) * S.sigmaTheta;
batch = 150;
towercheck.progressNote(sprintf("Recording %d locations at %d heights.", sample.count, nH), 0);
for h = 1:nH
    phoneH = sample.heights(h);
    for start = 1:batch:sample.count
        stop = min(start + batch - 1, sample.count);
        done = ((h - 1) * sample.count + stop) / nAll;
        towercheck.progressNote(sprintf("Height %.4g m (%d of %d), locations %d to %d.", ...
            phoneH, h, nH, start, stop), 0.75 * done);
        chosen = start:stop;
        if channel == "sionna"
            receivers = [phoneEast(chosen), phoneNorth(chosen), repmat(phoneH, numel(chosen), 1)];
            links = towercheck.sionnaPathBatch(towerPos, receivers, scene, towerH, S.fc);
        else
            links = [];
        end
        heard = 0;
        heardLine = 0;
        arrivals = 0;
        firstError = "";
        if channel == "sionna"
            for k = 1:numel(links)
                if ~isempty(links{k})
                    arrivals = arrivals + 1;
                end
            end
        end
        for k = 1:numel(chosen)
            cursor = cursor + 1;
            loc(cursor) = chosen(k);
            east(cursor) = phoneEast(chosen(k));
            north(cursor) = phoneNorth(chosen(k));
            height(cursor) = phoneH;
            try
                if channel == "sionna"
                    if isempty(links{k})
                        continue
                    end
                    [rx1, rx2, rx3, rx4] = towercheck.applyPaths(S.txLegit, S.fs, links{k}, S.c, S.lambda, S.dAnt, 0);
                else
                    [rx1, rx2, rx3, rx4] = towercheck.propagate(S.txLegit, S.fs, towerPos, [east(cursor), north(cursor)], ...
                        S.c, S.lambda, S.dAnt, 0, channel, scene, towerH, phoneH);
                end
                [~, tau, sines] = towercheck.measureBoth(rx1, rx2, S.txIdeal, S.fs, S.featureWindow, ...
                    S.lambda, S.dAnt, [], [], rx3, rx4);
                delayM(cursor) = tau * S.c;
                east12(cursor) = sines.east12;
                east34(cursor) = sines.east34;
                north13(cursor) = sines.north13;
                north24(cursor) = sines.north24;
                phonePos = [east(cursor), north(cursor)];
                if channel == "sionna"
                    rayList = links{k};
                else
                    rayList = [];
                end
                facts = towercheck.losFacts(rayList, towerPos, towerH, phonePos, phoneH, S.c, S.fs, gate);
                if channel ~= "sionna"
                    facts.los = double(abs(delayM(cursor) - facts.slantM) <= sampleM);
                    facts.directM = facts.slantM;
                    facts.closestDirectGapM = abs(delayM(cursor) - facts.slantM);
                end
                losFlag(cursor) = facts.los;
                excessM(cursor) = delayM(cursor) - facts.slantM;
                lockOnLine(cursor) = double(facts.los == 1 && abs(delayM(cursor) - facts.directM) <= sampleM);
                directGap(cursor) = facts.closestDirectGapM;
                heard = heard + 1;
                heardLine = heardLine + facts.los;
            catch ME
                if strlength(firstError) == 0
                    firstError = string(ME.message);
                end
            end
        end
        fprintf("Height %.4g m, locations %d to %d, arrivals %d, heard %d, valid line %d.\n", ...
            phoneH, start, stop, arrivals, heard, heardLine);
        if heard == 0 && strlength(firstError) > 0
            fprintf("First phone error: %s\n", firstError);
        end
    end
end
loc = loc(1:cursor);
east = east(1:cursor);
north = north(1:cursor);
height = height(1:cursor);
delayM = delayM(1:cursor);
east12 = east12(1:cursor);
east34 = east34(1:cursor);
north13 = north13(1:cursor);
north24 = north24(1:cursor);
losFlag = losFlag(1:cursor);
excessM = excessM(1:cursor);
lockOnLine = lockOnLine(1:cursor);
directGap = directGap(1:cursor);
valid = isfinite(delayM) & isfinite(east12) & isfinite(east34) & isfinite(north13) & isfinite(north24) ...
    & isfinite(losFlag) & isfinite(excessM);
trainMask = valid & mod(loc, 5) ~= 0;
holdMask = valid & mod(loc, 5) == 0;
if nnz(trainMask) < 5
    error("towercheck:bearing", "Only %d phones had a PSS lock in the training fold. Widen the box or raise the location count.", nnz(trainMask));
end
positions = [east(trainMask), north(trainMask), height(trainMask)];
targets = [delayM(trainMask), east12(trainMask), east34(trainMask), north13(trainMask), north24(trainMask), excessM(trainMask)];
fprintf("Training locks with a valid line: %d of %d. The lock followed that line on %d.\n", ...
    nnz(losFlag(trainMask) >= 0.5), nnz(trainMask), nnz(lockOnLine(trainMask) >= 0.5));
if any(isfinite(directGap(trainMask)))
    fprintf("Closest direct-ray length error, median %.2f m.\n", median(directGap(trainMask), "omitnan"));
end
towercheck.progressNote(sprintf("Training the bearing network on %d locks.", nnz(trainMask)), 0.75);
bearing = towercheck.trainBearingNet(positions, targets, losFlag(trainMask));
bearing.towerPos = towerPos;
bearing.towerH = towerH;
bearing.nTrain = nnz(trainMask);
bearing.nHold = nnz(holdMask);
bearing.count = sample.count;
bearing.heights = sample.heights;
bearing.seed = sample.seed;
bearing.eastLim = sample.eastLim;
bearing.northLim = sample.northLim;
bearing.channel = channel;
bearing.scene = scene;
keepFile = ~isfield(sample, "skipSave") || ~logical(sample.skipSave);
if ~keepFile
    bearing.probeEast = east(holdMask);
    bearing.probeNorth = north(holdMask);
    bearing.probeHeight = height(holdMask);
    bearing.probeLos = losFlag(holdMask);
    bearing.probeDelayM = delayM(holdMask);
    bearing.probeEast12 = east12(holdMask);
    bearing.probeEast34 = east34(holdMask);
    bearing.probeNorth13 = north13(holdMask);
    bearing.probeNorth24 = north24(holdMask);
end
S.bearing = bearing;
if keepFile
    towercheck.progressNote("Saving the bearing network.", 0.98);
    save(towercheck.enrollmentFile(channel), "S");
    towercheck.progressNote("Bearing network saved.", 1);
else
    towercheck.progressNote("Temporary bearing fit kept out of the enrollment file.", 1);
end
fprintf("Bearing network trained on %d locks, held out %d.\n", bearing.nTrain, bearing.nHold);
trainRows = find(trainMask);
trainChance = zeros(numel(trainRows), 1);
for k = 1:numel(trainRows)
    pred = towercheck.predictBearing(bearing, east(trainRows(k)), north(trainRows(k)), height(trainRows(k)));
    trainChance(k) = pred(end);
end
trainLos = losFlag(trainRows) >= 0.5;
if any(trainLos)
    fprintf("Training open lines called open: %d of %d. Median chance %.2f.\n", ...
        nnz(trainChance(trainLos) >= 0.5), nnz(trainLos), median(trainChance(trainLos)));
end
if any(~trainLos)
    fprintf("Training blocked lines called blocked: %d of %d. Median chance %.2f.\n", ...
        nnz(trainChance(~trainLos) < 0.5), nnz(~trainLos), median(trainChance(~trainLos)));
end
if bearing.nHold > 0
    err = zeros(bearing.nHold, 6);
    chance = zeros(bearing.nHold, 1);
    rows = find(holdMask);
    for k = 1:numel(rows)
        pred = towercheck.predictBearing(bearing, east(rows(k)), north(rows(k)), height(rows(k)));
        got = [delayM(rows(k)), east12(rows(k)), east34(rows(k)), north13(rows(k)), north24(rows(k)), excessM(rows(k))];
        err(k, :) = abs(pred(1:6) - got);
        chance(k) = pred(7);
    end
    heldLos = losFlag(rows) >= 0.5;
    calledOpen = chance >= 0.5;
    fprintf("Held-out absolute error, median: delay %.1f m, east %.3f and %.3f, north %.3f and %.3f, excess %.1f m.\n", ...
        median(err(:, 1)), median(err(:, 2)), median(err(:, 3)), median(err(:, 4)), median(err(:, 5)), median(err(:, 6)));
    fprintf("Held-out line: %d of %d open. Flag agreed on %d of %d.\n", ...
        nnz(heldLos), numel(rows), nnz(calledOpen == heldLos), numel(rows));
    if any(heldLos)
        fprintf("Open lines called open: %d of %d. Median chance on those phones %.2f.\n", ...
            nnz(calledOpen(heldLos)), nnz(heldLos), median(chance(heldLos)));
    end
    if any(~heldLos)
        fprintf("Blocked lines called blocked: %d of %d. Median chance on those phones %.2f.\n", ...
            nnz(~calledOpen(~heldLos)), nnz(~heldLos), median(chance(~heldLos)));
    end
end
if keepFile
    fprintf("Saved the bearing network in %s. The autoencoder was left in place.\n", towercheck.enrollmentFile(channel));
else
    fprintf("Temporary bearing fit was not written to %s.\n", towercheck.enrollmentFile(channel));
end
end

function restoreSignal(priorSignal)
% The PSS search follows the waveform stored in the enrollment file.
if isempty(priorSignal)
    towercheck.signalOptions("reset");
else
    towercheck.signalOptions(priorSignal);
end
end
