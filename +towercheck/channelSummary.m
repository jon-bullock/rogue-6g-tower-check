function [spreadSec, firstRatio] = channelSummary(pss, sss, ref)
% RMS delay spread and first-path power share from the PSS and SSS bins.
% The first path is the earliest tap at or above 5 percent of the peak.
if nargin < 3
    ref = towercheck.syncRef();
end
C = towercheck.constants();
scsHz = C.subcarrierSpacingKHz * 1e3;
maskPss = abs(ref.pss(:)) > 1e-6;
maskSss = abs(ref.sss(:)) > 1e-6;
Hp = zeros(numel(maskPss), 1);
Hs = zeros(numel(maskSss), 1);
Hp(maskPss) = pss(maskPss) ./ ref.pss(maskPss);
Hs(maskSss) = sss(maskSss) ./ ref.sss(maskSss);
H = zeros(numel(maskPss), 1);
both = maskPss & maskSss;
H(both) = 0.5 * (Hp(both) + Hs(both));
H(maskPss & ~maskSss) = Hp(maskPss & ~maskSss);
H(maskSss & ~maskPss) = Hs(maskSss & ~maskPss);
power = abs(ifft(H)).^2;
total = sum(power);
if ~isfinite(total) || total <= 0
    spreadSec = 0;
    firstRatio = 0;
    return
end
n = numel(power);
strong = find(power >= 0.05 * max(power));
first = strong(1);
if first > n / 2
    power = circshift(power, n - first + 1);
    first = 1;
end
tau = ((0:n - 1).' - (first - 1)) / (n * scsHz);
tau(tau < 0) = 0;
use = power >= 0.05 * max(power);
weights = power(use) / sum(power(use));
tauMean = sum(tau(use) .* weights);
spreadSec = sqrt(max(0, sum(((tau(use) - tauMean).^2) .* weights)));
firstRatio = power(first) / total;
end
