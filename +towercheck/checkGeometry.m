function ueCheck = checkGeometry()
% Noiseless delay and sine check on the four-antenna square.
% The four extra phones always come from seed 7.
% Does not use the autoencoder, and does not load enrolled.mat.
rngState = rng;
C = towercheck.constants();
[txIdeal, fs, ~, ~, featureWindow] = towercheck.makeWaveforms(C);
rng(7, "twister");
ueFixed = [0 400];
ueRandom = towercheck.drawPhones(4, C.legitPos);
ueCheck = [ueFixed; ueRandom];
fprintf("\nGeometry check. The first phone is fixed. The tower is due south of it.\n");
for k = 1:size(ueCheck, 1)
    [r1, r2, r3, r4] = towercheck.propagate(txIdeal, fs, C.legitPos, ueCheck(k, :), C.c, C.lambda, C.dAnt, 0);
    [~, tauCheck, sines] = towercheck.measureBoth(r1, r2, txIdeal, fs, featureWindow, C.lambda, C.dAnt, [], [], r3, r4);
    tauTrue = norm(C.legitPos - ueCheck(k, :)) / C.c;
    [eastTrue, northTrue] = towercheck.horizontalSines(C.legitPos, ueCheck(k, :));
    delayErrNs = (tauCheck - tauTrue) * 1e9;
    measured = [sines.east12, sines.east34, sines.north13, sines.north24];
    truth = [eastTrue, eastTrue, northTrue, northTrue];
    fprintf("  [%g,%g]: delay error %.2f ns, east %.4f and %.4f, north %.4f and %.4f\n", ...
        ueCheck(k, 1), ueCheck(k, 2), delayErrNs, measured(1), measured(2), measured(3), measured(4));
    if abs(delayErrNs) > 40 || any(sineMiss(measured, truth) > 1e-3)
        error("Geometry check failed at [%g,%g].", ueCheck(k, 1), ueCheck(k, 2));
    end
end
rng(rngState);
fprintf("Geometry check passed.\n");
end

function err = sineMiss(measured, truth)
% A half-wavelength baseline maps sine +1 and sine -1 onto the same phase.
err = abs(measured - truth);
wrapped = abs(measured + truth);
useWrap = abs(truth) > 0.999;
err(useWrap) = min(err(useWrap), wrapped(useWrap));
end
