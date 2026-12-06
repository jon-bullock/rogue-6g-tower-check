function signal = defaultSignal(signal)
% Fill any missing transmission setting. The built-in signal is unchanged.
% 3.5 GHz, cell 42, 150 Hz offset, 10 MHz Case A, and the two saved radios.
if nargin < 1 || isempty(signal) || ~isstruct(signal)
    signal = struct();
end
carrier = towercheck.signalCarrier(textOf(signal, "carrierId", "10-15-a"));
signal.carrierId = char(carrier.id);
signal.bandwidthMHz = carrier.bandwidthMHz;
signal.subcarrierSpacingKHz = carrier.subcarrierSpacingKHz;
signal.nSizeGrid = carrier.nSizeGrid;
signal.ssbCase = char(carrier.ssbCase);
signal.frequencyRange = "FR1";
signal.fcHz = min(6e9, max(0.4e9, numberOf(signal, "fcHz", 3.5e9)));
signal.nCellID = min(1007, max(0, round(numberOf(signal, "nCellID", 42))));
signal.ssbPeriodMs = periodOf(numberOf(signal, "ssbPeriodMs", 20));
signal.waveformMs = signal.ssbPeriodMs;
signal.cfoHz = numberOf(signal, "cfoHz", 150);
signal.ampImbalance = numberOf(signal, "ampImbalance", 0.04);
signal.phaseImbalanceDeg = numberOf(signal, "phaseImbalanceDeg", 3);
signal.nonlinearity = numberOf(signal, "nonlinearity", 0.02);
signal.otherCfoHz = numberOf(signal, "otherCfoHz", -400);
signal.otherAmpImbalance = numberOf(signal, "otherAmpImbalance", 0.15);
signal.otherPhaseImbalanceDeg = numberOf(signal, "otherPhaseImbalanceDeg", -8);
signal.otherNonlinearity = numberOf(signal, "otherNonlinearity", 0.08);
end

function value = numberOf(signal, name, fallback)
if isfield(signal, name) && ~isempty(signal.(name)) && isfinite(double(signal.(name)))
    value = double(signal.(name));
else
    value = double(fallback);
end
end

function value = textOf(signal, name, fallback)
if isfield(signal, name) && strlength(string(signal.(name))) > 0
    value = string(signal.(name));
else
    value = string(fallback);
end
end

function period = periodOf(period)
choices = [5 10 20 40 80 160];
period = double(period);
if ~any(period == choices)
    period = 20;
end
end
