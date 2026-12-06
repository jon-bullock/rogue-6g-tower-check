function ref = syncRef()
% PSS and SSS for the enrolled cell, and the FFT bins they occupy.
% This does not store a sample index. The phone searches for these sequences.
C = towercheck.constants();
carrier = nrCarrierConfig;
carrier.NSizeGrid = C.nSizeGrid;
carrier.SubcarrierSpacing = C.subcarrierSpacingKHz;
carrier.NCellID = C.nCellID;
info = nrOFDMInfo(carrier);
ref.nfft = info.Nfft;
ref.cpLong = info.CyclicPrefixLengths(1);
ref.cpShort = info.CyclicPrefixLengths(2);
ref.nsc = carrier.NSizeGrid * 12;
ref.pss = nrPSS(C.nCellID);
ref.sss = nrSSS(C.nCellID);
ssbStart = (ref.nsc - 240) / 2;                 % centered 20-RB SSB, 0-based
ref.bins = (ssbStart + 56 + 1):(ssbStart + 182 + 1);
ref.pssTime = usefulSymbol(carrier, ref);
symbol = pssSymbol(C.ssbCase);
cp = info.CyclicPrefixLengths(:);
ref.nominalPss = sum(cp(1:symbol)) + ref.nfft * symbol + cp(symbol + 1);
% nominalPss is the first sample of the useful PSS. The search scans the whole capture.
end

function symbol = pssSymbol(ssbCase)
% First transmitted SSB. Case B starts on symbol 4. Case A and Case C start on symbol 2.
if string(ssbCase) == "Case B"
    symbol = 4;
else
    symbol = 2;
end
end

function x = usefulSymbol(carrier, ref)
grid = nrResourceGrid(carrier);
grid(:, 1) = 0;
grid(ref.bins, 1) = ref.pss;
wave = nrOFDMModulate(carrier, grid(:, 1));
x = wave(end - ref.nfft + 1:end);
end
