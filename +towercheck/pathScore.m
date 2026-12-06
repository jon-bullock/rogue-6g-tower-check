function [dp, branch, earlyOk] = pathScore(S, tau, sines, uePos, phoneHeight, towerPos, towerHeight, spread, ratio)
% Score the path. A geometric tower network returns a chance from 0 to 1.
% That chance passes at or above one half. The early bound still applies.
% An older bearing network scores the four baselines. That path passes at or below S.gammaP.
if nargin < 8
    spread = NaN;
end
if nargin < 9
    ratio = NaN;
end
blank = [sines.east12, sines.east34, sines.north13, sines.north24];
if ~isfinite(tau) || any(~isfinite(blank))
    dp = Inf;
    branch = "missing";
    earlyOk = false;
    return
end
if isGeometric(S)
    [dp, branch, earlyOk] = geometricChance(S, tau, sines, uePos, phoneHeight, towerPos, towerHeight, spread, ratio);
    return
end
[slant, lineEast, lineNorth] = towercheck.sightLine(towerPos, towerHeight, uePos, phoneHeight);
gate = sqrt(S.gammaP) * S.sigmaTheta;
southPair = hypot(towercheck.phaseGap(sines.east12, lineEast), towercheck.phaseGap(sines.north13, lineNorth)) <= gate;
northPair = hypot(towercheck.phaseGap(sines.east34, lineEast), towercheck.phaseGap(sines.north24, lineNorth)) <= gate;
[netDelay, netPred, netBranch, losHat] = networkPrediction(S, uePos, phoneHeight);
lineOpen = ~isfinite(losHat) || losHat >= 0.5;
if southPair && northPair && lineOpen
    predDelay = slant / S.c;
    pred = [lineEast, lineEast, lineNorth, lineNorth];
    branch = "direct";
else
    predDelay = netDelay;
    pred = netPred;
    branch = netBranch;
    if branch == "missing"
        % No bearing network is stored. Score the straight-line delay and direction.
        predDelay = slant / S.c;
        pred = [lineEast, lineEast, lineNorth, lineNorth];
        branch = "direct";
    end
end
measured = [sines.east12, sines.east34, sines.north13, sines.north24];
scores = zeros(1, 4);
for k = 1:4
    scores(k) = ((tau - predDelay) / S.sigmaTau)^2 + (towercheck.phaseGap(measured(k), pred(k)) / S.sigmaTheta)^2;
end
dp = max(scores);
earlyOk = tau * S.c >= slant - S.c / S.fs;
end

function ok = isGeometric(S)
ok = isfield(S, "bearing") && isstruct(S.bearing) && isfield(S.bearing, "kind") ...
    && string(S.bearing.kind) == "geometric" && isfield(S.bearing, "net");
end

function [dp, branch, earlyOk] = geometricChance(S, tau, sines, uePos, phoneHeight, towerPos, towerHeight, spread, ratio)
[slant, ~, ~] = towercheck.sightLine(towerPos, towerHeight, uePos, phoneHeight);
earlyOk = tau * S.c >= slant - S.c / S.fs;
row = towercheck.geomFeatures(uePos(1), uePos(2), phoneHeight, towerPos(1), towerPos(2), towerHeight, ...
    tau, sines, spread, ratio, S.c);
if any(~isfinite(row))
    dp = Inf;
    branch = "missing";
    earlyOk = false;
    return
end
dp = towercheck.predictGeom(S.bearing, row);
branch = "geometric";
end

function [predDelay, pred, branch, losHat] = networkPrediction(S, uePos, phoneHeight)
predDelay = NaN;
pred = nan(1, 4);
branch = "missing";
losHat = NaN;
if ~isfield(S, "bearing") || ~isstruct(S.bearing) || ~isfield(S.bearing, "w1")
    return
end
y = towercheck.predictBearing(S.bearing, uePos(1), uePos(2), phoneHeight);
predDelay = y(1) / S.c;
pred = y(2:5);
branch = "network";
if numel(y) >= 7
    losHat = y(7);
end
end
