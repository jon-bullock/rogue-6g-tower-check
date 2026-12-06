function [txIdeal, fs, txPayload] = makePayloadWaveform(C)
% Test-only carrier. Same cell-42 SSB and the enrolled analog radio.
% Different PDSCH and PDCCH. Enrollment does not call this.
[txIdeal, fs] = towercheck.makeCarrier(C, "payload");
txPayload = towercheck.applyRadio(txIdeal, fs, towercheck.legitRadio());
end
