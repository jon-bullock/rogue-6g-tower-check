function fp = otherRadio()
% Analog errors of the other hardware profile. Trial 5 uses this radio.
signal = towercheck.signalOptions();
if isempty(signal)
    signal = towercheck.defaultSignal();
end
fp = struct("CFOHz", signal.otherCfoHz, "AmpImb", signal.otherAmpImbalance, ...
    "PhaseImbDeg", signal.otherPhaseImbalanceDeg, "Nonlinearity", signal.otherNonlinearity);
end
