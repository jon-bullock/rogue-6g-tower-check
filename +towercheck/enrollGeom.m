function S = enrollGeom(channel, scene, places, sample)
% Train the geometric tower network the way the stored Etoile network was trained.
% Phones are open-air draws 1.5 m above the street. Rogue towers sit on the
% street. Every rogue antenna, including the neighbor and the left-out tower,
% is at the legitimate tower's own antenna height.
% One more street rogue, 200 to 400 m out, stays in the fit. One further rogue is recorded and left out.
% The fit is written to Geometric_bearing_data/geom_network_<scene>.mat.
% The enrollment file stays as it is.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "sionna";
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
scene = towercheck.parseScene(scene);
if channel ~= "sionna"
    error("towercheck:geom", "Choose Sionna. The tower network is trained on the selected scene, including Empty.");
end
if isempty(sample)
    sample = towercheck.askGeomTrain();
end
if isempty(sample)
    error("towercheck:bearing", "Bearing enrollment cancelled.");
end
keepFile = ~isfield(sample, "skipSave") || ~logical(sample.skipSave);
sample = towercheck.geomTrainSample(sample.count, sample.rogues);
[towerPos, towerH] = towercheck.enrollmentTower(places);
if scene == "empty"
    bounds = towercheck.emptyFieldBox(towerPos);
else
    bounds = towercheck.sceneBounds(scene);
end
S = towercheck.readEnrollment(channel);
priorSignal = towercheck.signalOptions();
priorPaths = towercheck.pathOptions();
towercheck.signalOptions(towercheck.trainedSignal(S));
towercheck.pathOptions(struct( ...
    "los", true, "specularReflection", true, "diffuseReflection", true, ...
    "refraction", true, "diffraction", true, "edgeDiffraction", true, "maxDepth", 5));
cleanupRun = onCleanup(@() restoreRun(priorSignal, priorPaths)); %#ok<NASGU>
fprintf("Tower network training on Sionna scene %s.\n", scene);
fprintf("%s\n", towercheck.pathSentence(towercheck.pathOptions()));
fprintf("Tower [%g, %g], height %.4g m. UE count %d, phone %.4g m above the street, phone seed %.4g.\n", ...
    towerPos(1), towerPos(2), towerH, sample.count, sample.phoneH, sample.phoneSeed);
fprintf("Rogue towers %d on the street, plus one neighbor in the fit, plus one left out, rogue seed %.4g. Every rogue antenna is at the legitimate tower height.\n", sample.rogues, sample.rogueSeed);
[sites, holdout] = towercheck.drawRogueSites(bounds, towerPos, sample.rogues, towerH, sample.rogueSeed, scene);
for k = 1:size(sites, 1)
    fprintf("Rogue %d [%.4g, %.4g], height %.4g m.\n", k, sites(k, 1), sites(k, 2), sites(k, 3));
end
fprintf("Left-out tower [%.4g, %.4g], height %.4g m.\n", holdout(1), holdout(2), holdout(3));
towercheck.progressNote("Placing open-air phones.", 0.02);
phones = towercheck.placeOpenPhones(scene, sample.count, sample.phoneSeed, towerPos);
nAll = size(phones, 1);
txPos = [towerPos; sites(:, 1:2); holdout(1:2)];
txH = [towerH; sites(:, 3); holdout(3)];
txName = ["Legitimate"; "Rogue " + string(1:size(sites, 1)).'; "Left-out"];
nTx = size(txPos, 1);
delaySec = nan(nAll, nTx);
sineMat = nan(nAll, 4, nTx);
spread = nan(nAll, nTx);
ratio = nan(nAll, nTx);
heard = false(nAll, nTx);
for t = 1:nTx
    frac0 = 0.05 + 0.7 * (t - 1) / nTx;
    towercheck.progressNote(sprintf("Recording %s.", txName(t)), frac0);
    [delaySec(:, t), sineMat(:, :, t), spread(:, t), ratio(:, t), heard(:, t)] = recordTower( ...
        S, scene, txPos(t, :), txH(t), phones, txName(t), frac0, 0.7 / nTx);
    fprintf("%s heard %d of %d phones.\n", txName(t), nnz(heard(:, t)), nAll);
end
trainCols = 2:(size(sites, 1) + 1);
[X, y, trainPhones] = pairRows(phones, delaySec, sineMat, spread, ratio, heard, towerPos, towerH, S.c, trainCols);
if size(X, 1) < 8 || nnz(y == 1) < 4 || nnz(y == 0) < 4
    error("towercheck:geom", "Only %d training rows had both a legitimate lock and a rogue lock.", size(X, 1));
end
fprintf("Training rows %d. Yes %d. No %d. Phones %d. Rogue towers %d.\n", ...
    size(X, 1), nnz(y == 1), nnz(y == 0), trainPhones, size(sites, 1));
xMean = mean(X, 1);
xStd = std(X, 0, 1);
xStd(xStd < 1e-8) = 1;
Xn = (X - xMean) ./ xStd;
towercheck.progressNote(sprintf("Training the tower network on %d rows.", size(X, 1)), 0.8);
rng(0, "twister");
net = trainnet(Xn, y, geomLayers(), @probabilityLoss, geomOptions());
trainChance = scoreRows(net, Xn);
fprintf("Training legitimate rows: %d of %d at or above one half, median %.3f.\n", ...
    nnz(trainChance(y == 1) >= 0.5), nnz(y == 1), median(trainChance(y == 1)));
fprintf("Training rogue rows: %d of %d at or above one half, median %.3f.\n", ...
    nnz(trainChance(y == 0) >= 0.5), nnz(y == 0), median(trainChance(y == 0)));
[yesHold, noHold] = holdoutRows(phones, delaySec, sineMat, spread, ratio, heard, towerPos, towerH, S.c, nTx);
if ~isempty(yesHold)
    yesChance = scoreRows(net, scaleRows(yesHold, xMean, xStd));
    fprintf("Left-out check, legitimate phones %d, %d at or above one half, median %.3f.\n", ...
        size(yesHold, 1), nnz(yesChance >= 0.5), median(yesChance));
end
if ~isempty(noHold)
    noChance = scoreRows(net, scaleRows(noHold, xMean, xStd));
    fprintf("Left-out tower reached %d phones, %d at or above one half, median %.3f.\n", ...
        size(noHold, 1), nnz(noChance >= 0.5), median(noChance));
end
bearing.kind = "geometric";
bearing.net = net;
bearing.xMean = xMean;
bearing.xStd = xStd;
bearing.inputOrder = ["dE", "dN", "dH", "distance", "tauLock", "tauExcess", ...
    "east12", "east34", "north13", "north24", "sinAz", "cosAz", "sinEl", "cosEl", ...
    "rmsDelay", "firstPathRatio"];
bearing.pass = 0.5;
bearing.towerPos = towerPos;
bearing.towerH = towerH;
bearing.nTrain = trainPhones;
bearing.nRows = size(X, 1);
bearing.nRogue = size(sites, 1);
bearing.nPhones = nAll;
bearing.phoneH = sample.phoneH;
bearing.phoneSeed = sample.phoneSeed;
bearing.rogueSeed = sample.rogueSeed;
bearing.holdout = holdout;
bearing.channel = channel;
bearing.scene = scene;
savedFile = fullfile(towercheck.dataFolder("bearing"), "geom_network_" + scene + ".mat");
bearing.savedFile = savedFile;
S.bearing = bearing;
if keepFile
    towercheck.progressNote("Saving the tower network.", 0.98);
    save(savedFile, "net", "xMean", "xStd", "bearing", "-v7.3");
    towercheck.progressNote("Tower network saved.", 1);
    fprintf("Saved the geometric tower network in %s.\n", savedFile);
    fprintf("The enrollment file was not written. The autoencoder was left in place.\n");
else
    towercheck.progressNote("Temporary tower fit kept out of the scene file.", 1);
    fprintf("Temporary tower fit was not written to %s.\n", savedFile);
end
fprintf("%s\n", towercheck.bearingSentence(S));
end

function [delaySec, sineMat, spread, ratio, heard] = recordTower(S, scene, txPos, txH, phones, name, frac0, fracSpan)
nAll = size(phones, 1);
delaySec = nan(nAll, 1);
sineMat = nan(nAll, 4);
spread = nan(nAll, 1);
ratio = nan(nAll, 1);
heard = false(nAll, 1);
batch = 150;
firstError = "";
for start = 1:batch:nAll
    stop = min(start + batch - 1, nAll);
    chosen = start:stop;
    towercheck.progressNote(sprintf("Recording %s, phones %d to %d.", name, start, stop), ...
        frac0 + fracSpan * stop / nAll);
    links = towercheck.sionnaPathBatch(txPos, phones(chosen, :), scene, txH, S.fc);
    for k = 1:numel(chosen)
        idx = chosen(k);
        try
            if isempty(links{k})
                continue
            end
            [rx1, rx2, rx3, rx4] = towercheck.applyPaths(S.txLegit, S.fs, links{k}, S.c, S.lambda, S.dAnt, 0);
            [~, tau, sines, spread(idx), ratio(idx)] = towercheck.measureBoth(rx1, rx2, S.txIdeal, S.fs, ...
                S.featureWindow, S.lambda, S.dAnt, [], [], rx3, rx4);
            delaySec(idx) = tau;
            sineMat(idx, :) = [sines.east12, sines.east34, sines.north13, sines.north24];
            heard(idx) = true;
        catch ME
            if strlength(firstError) == 0
                firstError = string(ME.message);
            end
        end
    end
end
if nnz(heard) == 0 && strlength(firstError) > 0
    fprintf("First phone error at %s: %s\n", name, firstError);
end
end

function [X, y, nPhones] = pairRows(phones, delaySec, sineMat, spread, ratio, heard, towerPos, towerH, c, rogueCols)
blocks = cell(size(phones, 1), 1);
marks = cell(size(phones, 1), 1);
for i = 1:size(phones, 1)
    if ~heard(i, 1) || ~rowReady(delaySec(i, 1), sineMat(i, :, 1), spread(i, 1), ratio(i, 1))
        continue
    end
    yes = featureRow(phones(i, :), towerPos, towerH, delaySec(i, 1), sineMat(i, :, 1), spread(i, 1), ratio(i, 1), c);
    noRows = zeros(0, numel(yes));
    for t = rogueCols
        if ~heard(i, t) || ~rowReady(delaySec(i, t), sineMat(i, :, t), spread(i, t), ratio(i, t))
            continue
        end
        noRows(end + 1, :) = featureRow(phones(i, :), towerPos, towerH, delaySec(i, t), sineMat(i, :, t), spread(i, t), ratio(i, t), c); %#ok<AGROW>
    end
    if isempty(noRows)
        continue
    end
    rows = zeros(2 * size(noRows, 1), numel(yes));
    mark = zeros(2 * size(noRows, 1), 1);
    for k = 1:size(noRows, 1)
        rows(2 * k - 1, :) = yes;
        mark(2 * k - 1) = 1;
        rows(2 * k, :) = noRows(k, :);
        mark(2 * k) = 0;
    end
    blocks{i} = rows;
    marks{i} = mark;
end
keep = ~cellfun(@isempty, blocks);
nPhones = nnz(keep);
if nPhones == 0
    X = zeros(0, 16);
    y = zeros(0, 1);
    return
end
X = vertcat(blocks{keep});
y = vertcat(marks{keep});
end

function [yesRows, noRows] = holdoutRows(phones, delaySec, sineMat, spread, ratio, heard, towerPos, towerH, c, holdCol)
yesRows = zeros(0, 16);
noRows = zeros(0, 16);
for i = 1:size(phones, 1)
    if heard(i, 1) && rowReady(delaySec(i, 1), sineMat(i, :, 1), spread(i, 1), ratio(i, 1))
        yesRows(end + 1, :) = featureRow(phones(i, :), towerPos, towerH, delaySec(i, 1), sineMat(i, :, 1), spread(i, 1), ratio(i, 1), c); %#ok<AGROW>
    end
    if heard(i, holdCol) && rowReady(delaySec(i, holdCol), sineMat(i, :, holdCol), spread(i, holdCol), ratio(i, holdCol))
        noRows(end + 1, :) = featureRow(phones(i, :), towerPos, towerH, delaySec(i, holdCol), sineMat(i, :, holdCol), spread(i, holdCol), ratio(i, holdCol), c); %#ok<AGROW>
    end
end
end

function ready = rowReady(delaySec, sineRow, spread, ratio)
ready = isfinite(delaySec) && all(isfinite(sineRow)) && isfinite(spread) && isfinite(ratio);
end

function row = featureRow(phone, towerPos, towerH, delaySec, sineRow, spread, ratio, c)
sines.east12 = sineRow(1);
sines.east34 = sineRow(2);
sines.north13 = sineRow(3);
sines.north24 = sineRow(4);
row = towercheck.geomFeatures(phone(1), phone(2), phone(3), towerPos(1), towerPos(2), towerH, ...
    delaySec, sines, spread, ratio, c);
end

function layers = geomLayers()
layers = [
    featureInputLayer(16, Normalization="none")
    fullyConnectedLayer(128)
    layerNormalizationLayer
    leakyReluLayer
    dropoutLayer(0.1)
    fullyConnectedLayer(64)
    layerNormalizationLayer
    leakyReluLayer
    dropoutLayer(0.1)
    fullyConnectedLayer(32)
    layerNormalizationLayer
    leakyReluLayer
    fullyConnectedLayer(1)
    sigmoidLayer];
end

function options = geomOptions()
options = trainingOptions("adam", ...
    MaxEpochs=100, ...
    MiniBatchSize=128, ...
    InitialLearnRate=1e-3, ...
    Shuffle="every-epoch", ...
    L2Regularization=0, ...
    Verbose=true, ...
    VerboseFrequency=200, ...
    Plots="none", ...
    ExecutionEnvironment="cpu");
end

function loss = probabilityLoss(Y, T)
Y = reshape(Y, 1, []);
T = reshape(T, 1, []);
Y = 1e-7 + (1 - 2e-7) .* Y;
loss = -mean(T .* log(Y) + (1 - T) .* log(1 - Y));
end

function chance = scoreRows(net, Xn)
if isempty(Xn)
    chance = zeros(0, 1);
    return
end
raw = minibatchpredict(net, Xn, MiniBatchSize=256);
chance = double(gather(raw(:)));
end

function Z = scaleRows(X, xMean, xStd)
if isempty(X)
    Z = X;
    return
end
Z = (X - xMean) ./ xStd;
end

function restoreRun(priorSignal, priorPaths)
if isempty(priorSignal)
    towercheck.signalOptions("reset");
else
    towercheck.signalOptions(priorSignal);
end
if isempty(priorPaths)
    towercheck.pathOptions("reset");
else
    towercheck.pathOptions(priorPaths);
end
end
