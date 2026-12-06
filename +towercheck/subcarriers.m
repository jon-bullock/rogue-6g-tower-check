function sc = subcarriers(rx, useful1, ref)
% Carrier subcarriers from one useful OFDM symbol, then the PSS or SSS bins.
seg = rx(useful1:useful1 + ref.nfft - 1);
spectrum = fftshift(fft(seg));
guard = (ref.nfft - ref.nsc) / 2;
used = spectrum(guard + 1:guard + ref.nsc);
sc = used(ref.bins);
end
