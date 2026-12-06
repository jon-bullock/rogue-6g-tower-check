function C = constants()
% Scene numbers shared by enrollment and every trial.
% A trial window can replace the carrier and the radios for one run.
C = baseConstants();
chosen = towercheck.signalOptions();
if isempty(chosen)
    return
end
chosen = towercheck.defaultSignal(chosen);
C.fc = chosen.fcHz;
C.lambda = C.c / C.fc;
C.dAnt = C.lambda / 2;
C.nCellID = chosen.nCellID;
C.frequencyRange = chosen.frequencyRange;
C.channelBandwidthMHz = chosen.bandwidthMHz;
C.subcarrierSpacingKHz = chosen.subcarrierSpacingKHz;
C.nSizeGrid = chosen.nSizeGrid;
C.ssbCase = chosen.ssbCase;
C.ssbPeriodMs = chosen.ssbPeriodMs;
C.waveformMs = chosen.waveformMs;
end

function C = baseConstants()
C.c = 299792458;              % speed of light, m/s
C.fc = 3.5e9;                 % carrier frequency, Hz. Antenna spacing and the Sionna scene use it
C.lambda = C.c / C.fc;        % wavelength, meters
C.dAnt = C.lambda / 2;        % side of the phone's four-antenna square
C.snrDb = 20;                 % signal-to-noise ratio on every enrollment link
C.nRepeats = 200;             % noisy copies each observer records
C.nHold = 40;                 % last 40 copies at each observer set the autoencoder pass line
C.nCellID = 42;               % PSS and SSS identity. The phone searches for this cell
C.frequencyRange = "FR1";     % NR frequency range of the generated carrier
C.channelBandwidthMHz = 10;   % channel bandwidth, MHz
C.subcarrierSpacingKHz = 15;  % subcarrier spacing, kHz
C.nSizeGrid = 52;             % resource blocks in that 10 MHz carrier
C.ssbCase = "Case A";         % SSB pattern
C.ssbPeriodMs = 20;           % SSB period, ms
C.waveformMs = 20;            % length of the generated waveform, ms
C.featureSec = 1e-3;          % waveform figure uses 1 ms. The fingerprint does not
C.gammaP = 6;                 % path passes at or below this number
C.legitPos = [0 0];           % legitimate tower, meters. East and north
C.rogueOffAxis = [700 300];   % rogue site used when the phone is off the line of sight
C.rogueOnLine = [0 500];      % rogue site due north of the legitimate tower
C.observerPos = [-600 -400;   % observer 1
                  700 -300;   % observer 2
                 -200  800];  % observer 3. The tower at [0 0] is inside this triangle
end
