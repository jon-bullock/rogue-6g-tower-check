function y = applyRadio(x, fs, fp)
% Paint one transmitter's analog errors onto the ideal wave.
n = (0:length(x) - 1).';
y = x .* exp(1j * 2 * pi * fp.CFOHz * n / fs);
phi = deg2rad(fp.PhaseImbDeg);
Ai = 1 + fp.AmpImb / 2;
Aq = 1 - fp.AmpImb / 2;
y = Ai * real(y) + 1j * Aq * (real(y) * sin(phi) + imag(y) * cos(phi));
y = y + fp.Nonlinearity * abs(y).^2 .* y;
y = y ./ rms(y);
end
