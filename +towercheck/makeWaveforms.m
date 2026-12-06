function [txIdeal, fs, txLegit, txOther, featureWindow] = makeWaveforms(C)
% Ideal NR carrier, then the legitimate radio and the other radio.
% This is the enrolled waveform. The payload check builds its own carrier.
[txIdeal, fs] = towercheck.makeCarrier(C, "enroll");
featureWindow = round(C.featureSec * fs);         % samples in 1 ms
txLegit = towercheck.applyRadio(txIdeal, fs, towercheck.legitRadio());
txOther = towercheck.applyRadio(txIdeal, fs, towercheck.otherRadio());
end
