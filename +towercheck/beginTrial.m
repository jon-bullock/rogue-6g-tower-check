function S = beginTrial(which, scene, channel)
% Load one enrollment and put the noise stream back to the end of that enrollment.
% An omitted choice loads the MATLAB enrollment.
% A Sionna scene uses geom_network_<scene>.mat when that file has a tower network.
if nargin < 1 || strlength(string(which)) == 0
    which = "matlab";
end
if nargin < 2
    scene = "";
end
if nargin < 3
    channel = "";
end
which = towercheck.parseEnrollment(which);
scene = string(scene);
if which == "sionna" && strlength(strtrim(scene)) > 0
    enrolledPath = towercheck.enrollmentFile(which, scene);
    if isfile(enrolledPath)
        S = towercheck.readEnrollment(which, scene);
    elseif scene == "empty"
        S = towercheck.readEnrollment(which);
        enrolledPath = towercheck.enrollmentFile(which);
    else
        S = towercheck.readEnrollment(which, scene);
    end
else
    S = towercheck.readEnrollment(which);
    enrolledPath = towercheck.enrollmentFile(which);
end
S = adoptSignal(S);
rng(S.rngTrial);
[~, fileName, fileExt] = fileparts(enrolledPath);
saved = "matlab";
savedScene = "empty";
if isfield(S, "enrollChannel") && strlength(string(S.enrollChannel)) > 0
    saved = string(S.enrollChannel);
end
if isfield(S, "enrollScene") && strlength(string(S.enrollScene)) > 0
    savedScene = string(S.enrollScene);
end
if saved == "sionna"
    fprintf("Using %s. Trained on Sionna scene %s. Pass line %.3g.\n", fileName + fileExt, savedScene, S.gammaV2);
else
    fprintf("Using %s. Trained on the MATLAB tap. Pass line %.3g.\n", fileName + fileExt, S.gammaV2);
end
if strlength(string(scene)) > 0 && strlength(string(channel)) > 0
    S = towercheck.useSceneNetwork(S, channel, scene);
end
fprintf("%s\n", towercheck.bearingSentence(S));
end

function S = adoptSignal(S)
% Use the window settings for this trial. Warn when they differ from the trained signal.
% With no session signal, keep the carrier stored in the enrollment file.
% The phone search reads the session signal, so that carrier has to match the waveform.
active = towercheck.signalOptions();
trained = towercheck.trainedSignal(S);
if isempty(active)
    towercheck.signalOptions(trained);
    fprintf("%s\n", towercheck.signalSentence(trained));
    return
end
active = towercheck.defaultSignal(active);
fprintf("%s\n", towercheck.signalSentence(active));
if towercheck.sameSignal(active, trained)
    return
end
fprintf("These settings differ from the autoencoder (%s). Rebuild autoencoder to train on them.\n", ...
    towercheck.signalSentence(trained));
S.fc = active.fcHz;
S.lambda = S.c / S.fc;
S.dAnt = S.lambda / 2;
S.nCellID = active.nCellID;
S.frequencyRange = active.frequencyRange;
S.channelBandwidthMHz = active.bandwidthMHz;
S.subcarrierSpacingKHz = active.subcarrierSpacingKHz;
S.nSizeGrid = active.nSizeGrid;
S.ssbCase = active.ssbCase;
S.ssbPeriodMs = active.ssbPeriodMs;
S.waveformMs = active.waveformMs;
S.signal = active;
[S.txIdeal, S.fs, S.txLegit, S.txOther, S.featureWindow] = towercheck.makeWaveforms(S);
end
