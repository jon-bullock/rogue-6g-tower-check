function delaySamples = estimateDelaySamples(rx, ref, featureWindow)
% Correlate against the loudest millisecond. A long correlation washes out under frequency offset.
rx = rx(:);
ref = ref(:);
templateStart = towercheck.loudestStart(ref, featureWindow);
template = ref(templateStart:(templateStart + featureWindow - 1));
nfft = 2^nextpow2(length(rx) + length(template) - 1);
corr = ifft(fft(rx, nfft) .* conj(fft(template, nfft)));
maxLag = length(rx) - length(template);
[~, idx] = max(abs(corr(1:maxLag + 1)));
lag = idx - 1;
delaySamples = lag - (templateStart - 1);
end
