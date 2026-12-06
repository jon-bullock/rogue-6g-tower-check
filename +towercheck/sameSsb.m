function sameSsb(txEnrolled, txPayload)
% Stop if the test carrier changed the PSS or SSS, or if it matches the enrolled wave.
ref = towercheck.syncRef();
foundA = towercheck.findPssSss(txEnrolled, ref);
foundB = towercheck.findPssSss(txPayload, ref);
pssErr = shapeGap(towercheck.subcarriers(txEnrolled, foundA.pssUseful, ref), ...
    towercheck.subcarriers(txPayload, foundB.pssUseful, ref));
sssErr = shapeGap(towercheck.subcarriers(txEnrolled, foundA.sssUseful, ref), ...
    towercheck.subcarriers(txPayload, foundB.sssUseful, ref));
n = min(numel(txEnrolled), numel(txPayload));
waveDiff = rms(txEnrolled(1:n) - txPayload(1:n));
fprintf("PSS shape gap %.3g. SSS shape gap %.3g. Waveform rms difference %.3f.\n", ...
    pssErr, sssErr, waveDiff);
if pssErr > 1e-3 || sssErr > 1e-3
    error("Payload waveform changed the PSS or SSS (PSS %.3g, SSS %.3g).", pssErr, sssErr);
end
if waveDiff < 1e-3
    error("Payload waveform matches the enrolled carrier.");
end
end

function e = shapeGap(a, b)
% Size of the leftover after one complex scale lines the two sequences up.
g = (a' * b) / (a' * a);
e = rms(b - g * a) / rms(b);
end
