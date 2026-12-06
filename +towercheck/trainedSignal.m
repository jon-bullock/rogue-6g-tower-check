function signal = trainedSignal(S)
% Transmission settings stored in an enrollment file.
% An older file has the carrier fields and the built-in radios.
if isstruct(S) && isfield(S, "signal") && isstruct(S.signal)
    signal = towercheck.defaultSignal(S.signal);
    return
end
raw = struct();
if isfield(S, "fc")
    raw.fcHz = double(S.fc);
end
if isfield(S, "nCellID")
    raw.nCellID = double(S.nCellID);
end
if isfield(S, "channelBandwidthMHz")
    raw.bandwidthMHz = double(S.channelBandwidthMHz);
end
if isfield(S, "subcarrierSpacingKHz")
    raw.subcarrierSpacingKHz = double(S.subcarrierSpacingKHz);
end
if isfield(S, "nSizeGrid")
    raw.nSizeGrid = double(S.nSizeGrid);
end
if isfield(S, "ssbCase")
    raw.ssbCase = char(string(S.ssbCase));
end
if isfield(S, "ssbPeriodMs")
    raw.ssbPeriodMs = double(S.ssbPeriodMs);
end
raw.carrierId = carrierMatching(raw);
signal = towercheck.defaultSignal(raw);
end

function id = carrierMatching(raw)
carriers = towercheck.signalCarriers();
id = carriers(1).id;
if ~isfield(raw, "bandwidthMHz") || ~isfield(raw, "subcarrierSpacingKHz") || ~isfield(raw, "ssbCase")
    return
end
for k = 1:numel(carriers)
    item = carriers(k);
    if item.bandwidthMHz == raw.bandwidthMHz ...
            && item.subcarrierSpacingKHz == raw.subcarrierSpacingKHz ...
            && string(item.ssbCase) == string(raw.ssbCase)
        id = item.id;
        return
    end
end
end
