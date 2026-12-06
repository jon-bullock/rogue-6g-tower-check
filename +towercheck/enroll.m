function S = enroll(channel, scene, observers)
% Build the autoencoder from one set of captures and save it for the trial sections.
% The captures below use one PSS and SSS search per snapshot. The noise draws
% still follow the saved enrollment seed, so a trial repeats when that seed is reloaded.
% Omitted channel and scene stay on the MATLAB tap. "sionna" records those same copies
% through the named scene. Omitted observers stay at the three saved sites, height 0.
% A location table uses the rows marked Observer, including each row's height.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "matlab";
end
if nargin < 2 || strlength(string(scene)) == 0
    scene = "empty";
end
if nargin < 3
    observers = [];
end
channel = towercheck.parseChannel(channel);
[obsPos, obsH] = towercheck.enrollmentObservers(observers);
[towerPos, towerH] = towercheck.enrollmentTower(observers);
C = towercheck.constants();
nStep = 3;
if channel == "sionna"
    scene = towercheck.parseScene(scene);
    nStep = 4;
    setStep(channel, scene, 1, nStep);
    towercheck.progressNote("Checking that each observer hears the tower.", 0);
    for obs = 1:size(obsPos, 1)
        setStep(channel, scene, 1, nStep);
        towercheck.progressNote(sprintf("Checking observer %d of %d.", obs, size(obsPos, 1)), obs / size(obsPos, 1) * 0.05);
        pos = obsPos(obs, :);
        link = towercheck.sionnaPaths(towerPos, pos, scene, towerH, obsH(obs));
        if isempty(link.paths)
            reason = string(link.reason);
            extra = towercheck.outsideScene(scene, towerPos, towerH, "Transmitter");
            who = towercheck.outsideScene(scene, pos, obsH(obs), "Observer");
            if strlength(extra) > 0
                reason = reason + " " + extra;
            end
            if strlength(who) > 0
                reason = reason + " " + who;
            end
            msg = sprintf("Observer %d at [%.4g, %.4g, %.4g] has no arrival from the tower at [%.4g, %.4g, %.4g], so enrollment stopped. ", ...
                obs, pos(1), pos(2), obsH(obs), towerPos(1), towerPos(2), towerH) + reason;
            error("towercheck:sionna", "%s", msg);
        end
    end
    fprintf("Enrollment uses Sionna.\n");
    towercheck.noteScene(channel, scene);
else
    scene = "empty";
end
rng(42);
[txIdeal, fs, txLegit, txOther, featureWindow] = towercheck.makeWaveforms(C);
sync = towercheck.syncRef();
nFeat = 2 * (numel(sync.pss) + numel(sync.sss));

refCheck = randn(1000, 1) + 1j * randn(1000, 1);     % same delay-check draw as the old script
delayedCheck = [zeros(100, 1); refCheck; zeros(20, 1)];
gotDelay = towercheck.estimateDelaySamples(delayedCheck, refCheck, 200);
if gotDelay ~= 100
    error("Delay measurement returned %d samples.", gotDelay);
end
rngState = rng;
rng(7, "twister");
towercheck.drawPhones(4, C.legitPos);                % same phone draw as the geometry check
rng(rngState);

nObs = size(obsPos, 1);
recordStep = 1;
if channel == "sionna"
    recordStep = 2;
end
setStep(channel, scene, recordStep, nStep);
towercheck.progressNote(sprintf("Recording %d copies at each of %d observers.", C.nRepeats, nObs), 0.05);
F64 = zeros(nObs * C.nRepeats, nFeat);
holdout = false(nObs * C.nRepeats, 1);
tauObs = zeros(nObs, 1);
row = 0;
for obs = 1:nObs
    for k = 1:C.nRepeats
        if k == 1 || k == C.nRepeats || mod(k, 20) == 0
            done = ((obs - 1) * C.nRepeats + k) / (nObs * C.nRepeats);
            setStep(channel, scene, recordStep, nStep);
            towercheck.progressNote(sprintf("Observer %d of %d, copy %d of %d.", obs, nObs, k, C.nRepeats), 0.05 + 0.75 * done);
        end
        [rx1, rx2] = towercheck.receiveSnapshot(txLegit, fs, towerPos, obsPos(obs, :), ...
            C.snrDb, C.c, C.lambda, C.dAnt, 0, channel, scene, towerH, obsH(obs));
        [f64, tau, ~] = towercheck.measureBoth(rx1, rx2, txIdeal, fs, featureWindow, C.lambda, C.dAnt);
        row = row + 1;
        F64(row, :) = f64;
        holdout(row) = k > C.nRepeats - C.nHold;
        if k == 1
            tauObs(obs) = tau;
        end
    end
end

S = C;
S.txIdeal = txIdeal;
S.fs = fs;
S.txLegit = txLegit;
S.txOther = txOther;
S.featureWindow = featureWindow;
S.observerPos = obsPos;
S.observerH = obsH;
S.modelPos = towercheck.estimatePositionTDOA(obsPos, tauObs, C.c);
S.sigmaTau = 1 / (240 * C.subcarrierSpacingKHz * 1e3);
S.sigmaTheta = sin(deg2rad(5));

trainRows = F64(~holdout, :);
patternScale = sqrt(mean(trainRows.^2, "all"));   % one scale, so loud bins keep their size
if patternScale < 1e-8
    patternScale = 1;
end
S.model2.xMean = zeros(1, size(trainRows, 2));    % do not remove the mean leftover
S.model2.xStd = patternScale;                      % phone divides by this same scale
XTrain = trainRows ./ patternScale;
rngTrain = rng;
setStep(channel, scene, recordStep + 1, nStep);
towercheck.progressNote("Training the autoencoder.", 0.80);
[S.model2.net, S.trainLoss] = towercheck.trainFingerprintNet(XTrain);
rng(rngTrain);
S.dHold = towercheck.networkScore(F64(holdout, :), S.model2);
S.gammaV2 = prctile(S.dHold, 99);
S.nTrain = sum(~holdout);
S.nHoldout = sum(holdout);
S.enrollChannel = channel;
S.enrollScene = scene;
active = towercheck.signalOptions();
if isempty(active)
    active = towercheck.defaultSignal();
end
S.signal = towercheck.defaultSignal(active);
S.rngTrial = rng;

setStep(channel, scene, nStep, nStep);
towercheck.progressNote("Saving the autoencoder.", 0.98);
dest = towercheck.enrollmentFile(channel, scene);
save(dest, "S");
if channel == "sionna" && string(scene) ~= "empty"
    copyfile(dest, towercheck.enrollmentFile("sionna"));
end
setStep(channel, scene, nStep, nStep);
towercheck.progressNote("Autoencoder saved.", 1);
if channel == "sionna" || ~isempty(observers)
    fprintf("Observers used for enrollment:\n");
    for obs = 1:nObs
        if obsH(obs) ~= 0
            fprintf("  Observer %d [%g,%g], height %.4g m\n", obs, obsPos(obs, 1), obsPos(obs, 2), obsH(obs));
        else
            fprintf("  Observer %d [%g,%g]\n", obs, obsPos(obs, 1), obsPos(obs, 2));
        end
    end
end
fprintf("%s\n", towercheck.signalSentence(S.signal));
fprintf("Saved the %s autoencoder to %s\n", channel, dest);
fprintf("Enrolled position error %.1f m.\n", norm(S.modelPos - towerPos));
fprintf("Autoencoder trained on %d, held out %d. Final loss %.3g. Pass line %.3g.\n", ...
    S.nTrain, S.nHoldout, S.trainLoss(end), S.gammaV2);
end

function setStep(channel, scene, step, nStep)
% Keep the scene and the step number in front of the next progress line.
if channel == "sionna"
    title = shortScene(scene);
else
    title = "MATLAB tap";
end
towercheck.progressNote("__banner__", title + ". Step " + step + " of " + nStep + ". ");
end

function label = shortScene(scene)
% The scene menu name, without the bounding-box numbers.
[names, labels] = towercheck.sceneCatalog();
idx = find(names == string(scene), 1);
if isempty(idx)
    label = string(scene);
    return
end
label = string(labels(idx));
label = replace(label, " (no bounding box)", "");
cut = strfind(label, "  x [");
if ~isempty(cut)
    label = extractBefore(label, cut(1));
end
end
