function [delayedCheck, gotDelay] = checkDelay()
% Confirm the delay meter. This section puts the random stream back when it finishes.
rngState = rng;
refCheck = randn(1000, 1) + 1j * randn(1000, 1);
delayedCheck = [zeros(100, 1); refCheck; zeros(20, 1)];
gotDelay = towercheck.estimateDelaySamples(delayedCheck, refCheck, 200);
rng(rngState);
if gotDelay ~= 100
    error("Delay measurement returned %d samples.", gotDelay);
end
fprintf("Delay check passed.\n");
end
