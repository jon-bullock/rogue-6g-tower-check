function y = addNoise(x, sigPower, snrDb)
% Add complex noise at the requested SNR.
nstd = sqrt(sigPower / 10^(snrDb / 10) / 2);        % real-part and imaginary-part noise scale
y = x + nstd * (randn(size(x)) + 1j * randn(size(x)));
end
