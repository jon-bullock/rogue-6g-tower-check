function [f64, tau, sines, spread, ratio] = measureBoth(rx1, rx2, txIdeal, fs, featureWindow, lambda, dAnt, wakeSamples, periodSamples, rx3, rx4)
% Find PSS and SSS on antenna 1, then fingerprint only those subcarriers.
% txIdeal and featureWindow stay in the argument list so older calls still run.
% The search does not use them.
% A random wake-up passes the recording start and the waveform period. Those
% samples are removed so tau stays the flight time. An empty wake leaves the
% fixed-frame delay unchanged.
% rx3 is the north antenna and rx4 is the far corner. Both can be omitted.
if nargin < 8
    wakeSamples = [];
end
if nargin < 10
    rx3 = [];
end
if nargin < 11
    rx4 = [];
end
ref = towercheck.syncRef();
found = towercheck.findPssSss(rx1, ref);
if isempty(wakeSamples)
    tau = found.delaySamples / fs;
else
    tau = mod(found.delaySamples + wakeSamples, periodSamples) / fs;
end
pss1 = towercheck.subcarriers(rx1, found.pssUseful, ref);
sss1 = towercheck.subcarriers(rx1, found.sssUseful, ref);
pss2 = towercheck.subcarriers(rx2, found.pssUseful, ref);
known = [ref.pss; ref.sss];
obs = [pss1; sss1];
H = (known' * obs) / (known' * known);
z = obs / H - known;
f64 = towercheck.residualVector(z);
spread = NaN;
ratio = NaN;
if nargout > 3
    [spread, ratio] = towercheck.channelSummary(pss1, sss1, ref);
end
sines.east12 = pairSine(pss2, pss1, lambda, dAnt);
sines.east34 = NaN;
sines.north13 = NaN;
sines.north24 = NaN;
if isempty(rx3) || isempty(rx4)
    return
end
pss3 = towercheck.subcarriers(rx3, found.pssUseful, ref);
pss4 = towercheck.subcarriers(rx4, found.pssUseful, ref);
sines.east34 = pairSine(pss4, pss3, lambda, dAnt);
sines.north13 = pairSine(pss3, pss1, lambda, dAnt);
sines.north24 = pairSine(pss4, pss2, lambda, dAnt);
end

function sine = pairSine(far, near, lambda, dAnt)
% Sine of one baseline. The far antenna is half a wavelength from the near one.
dphi = angle(sum(far .* conj(near)));
sine = max(-1, min(1, lambda * dphi / (2 * pi * dAnt)));
end
