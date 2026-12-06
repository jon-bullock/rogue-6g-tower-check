function line = signalSentence(signal)
% One line naming the carrier frequency, cell, offset, and carrier size.
signal = towercheck.defaultSignal(signal);
line = sprintf("Signal: %.3f GHz, cell %d, offset %.4g Hz, %g MHz at %g kHz, %s, period %g ms.", ...
    signal.fcHz / 1e9, signal.nCellID, signal.cfoHz, signal.bandwidthMHz, ...
    signal.subcarrierSpacingKHz, signal.ssbCase, signal.ssbPeriodMs);
end
