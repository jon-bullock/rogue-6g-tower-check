function R = scoreMeasured(S, R, name, rx1, rx2, rx3, rx4, uePos, wakeSamples, periodSamples, towerHeight, phoneHeight, predPos)
% Score one already-built square with the autoencoder and the four baselines.
% wakeSamples is empty on a fixed frame. A number is the recording start.
% predPos and towerHeight are the known legitimate tower. The phone uses phoneHeight.
if nargin < 9
    wakeSamples = [];
    periodSamples = [];
end
if nargin < 11
    towerHeight = 0;
end
if nargin < 12
    phoneHeight = 0;
end
if nargin < 13 || isempty(predPos)
    predPos = S.modelPos;
end
[f64, tau, sines, spread, ratio] = towercheck.measureBoth(rx1, rx2, S.txIdeal, S.fs, S.featureWindow, S.lambda, S.dAnt, wakeSamples, periodSamples, rx3, rx4);
dz = towercheck.networkScore(f64, S.model2);
[dp, branch, earlyOk] = towercheck.pathScore(S, tau, sines, uePos, phoneHeight, predPos, towerHeight, spread, ratio);
if branch == "geometric"
    pathOk = dp >= 0.5;
    call = towercheck.checkCall(dz, 1 - dp, S.gammaV2, 0.5, ~earlyOk, branch);
else
    pathOk = dp <= S.gammaP && branch ~= "missing";
    call = towercheck.checkCall(dz, dp, S.gammaV2, S.gammaP, ~earlyOk, branch);
end
accept = dz <= S.gammaV2 && pathOk && earlyOk && branch ~= "missing";
k = numel(R) + 1;
R(k).name = name;
R(k).dz = dz;
R(k).dp = dp;
R(k).accept = accept;
R(k).call = call;
if branch == "geometric"
    scoreName = "tower chance";
else
    scoreName = "path";
end
if isempty(wakeSamples)
    fprintf("  %s: Autoencoder %.3g, %s %.3g, %s, %s\n", name, dz, scoreName, dp, branch, call);
else
    fprintf("  %s: Autoencoder %.3g, %s %.3g, %s, %s, recording start %d\n", ...
        name, dz, scoreName, dp, branch, call, wakeSamples);
end
end
