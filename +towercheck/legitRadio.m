function fp = legitRadio()
% Analog errors of the enrolled tower. The payload check uses this same radio.
signal = towercheck.signalOptions();
if isempty(signal)
    signal = towercheck.defaultSignal();
end
fp = struct("CFOHz", signal.cfoHz, "AmpImb", signal.ampImbalance, ...
    "PhaseImbDeg", signal.phaseImbalanceDeg, "Nonlinearity", signal.nonlinearity);
end
