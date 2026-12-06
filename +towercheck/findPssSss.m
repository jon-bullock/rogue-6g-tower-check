function found = findPssSss(rx, ref)
% Search the whole capture for the PSS, then confirm the SSS two symbols later.
% The winning sample index is whatever the correlation finds.
rx = rx(:);
nfft = ref.nfft;
nCorr = 2^nextpow2(numel(rx) + nfft - 1);
corr = ifft(fft(rx, nCorr) .* conj(fft(ref.pssTime, nCorr)));
mag = abs(corr(1:numel(rx)));
bestScore = -inf;
best = struct();
used = false(numel(mag), 1);
cpTry = [ref.cpShort ref.cpShort
         ref.cpLong  ref.cpShort
         ref.cpShort ref.cpLong
         ref.cpLong  ref.cpLong];
for attempt = 1:12
    mag(used) = 0;
    [~, idx] = max(mag);
    if mag(idx) == 0
        break
    end
    used(max(1, idx - nfft):min(numel(mag), idx + nfft)) = true;
    lag0 = idx - 1;
    if lag0 + nfft > numel(rx)
        continue
    end
    pssObs = towercheck.subcarriers(rx, lag0 + 1, ref);
    pssScore = abs(sum(pssObs .* conj(ref.pss))) / (norm(pssObs) * norm(ref.pss) + eps);
    for c = 1:size(cpTry, 1)
        sss0 = lag0 + 2 * nfft + cpTry(c, 1) + cpTry(c, 2);
        if sss0 < 0 || sss0 + nfft > numel(rx)
            continue
        end
        sssObs = towercheck.subcarriers(rx, sss0 + 1, ref);
        sssScore = abs(sum(sssObs .* conj(ref.sss))) / (norm(sssObs) * norm(ref.sss) + eps);
        score = pssScore + sssScore;
        if score > bestScore
            bestScore = score;
            best.pssUseful = lag0 + 1;
            best.sssUseful = sss0 + 1;
            best.delaySamples = lag0 - ref.nominalPss;
            best.pssScore = pssScore;
            best.sssScore = sssScore;
        end
    end
end
if bestScore < 0.8
    error("PSS and SSS were not found.");
end
found = best;
end
