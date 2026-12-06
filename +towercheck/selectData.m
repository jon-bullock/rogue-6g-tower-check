function [txLegit, txOther] = selectData(S, data)
% Pick the carrier for one trial. Enrollment always keeps the original carrier.
% "enrolled" uses that saved carrier. "payload" builds the test carrier:
% same cell-42 SSB and the same analog radio, different PDSCH and PDCCH.
if nargin < 2 || strlength(string(data)) == 0
    data = "enrolled";
end
data = string(data);
if data == "enrolled"
    txLegit = S.txLegit;
    txOther = S.txOther;
    fprintf("Data: enrolled carrier.\n");
    return
end
if data ~= "payload"
    error("Data choice must be enrolled or payload.");
end
rngState = rng;
[txIdealPayload, ~, txLegit] = towercheck.makePayloadWaveform(S);
towercheck.sameSsb(S.txIdeal, txIdealPayload);
txOther = towercheck.applyRadio(txIdealPayload, S.fs, towercheck.otherRadio());
rng(rngState);
fprintf("Data: different PDSCH and PDCCH, same SSB.\n");
end
