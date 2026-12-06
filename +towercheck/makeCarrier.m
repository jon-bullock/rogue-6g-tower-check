function [tx, fs] = makeCarrier(C, variant)
% One downlink carrier for cell C.nCellID.
% "enroll" is the waveform the models are fit on.
% "payload" keeps that SSB and replaces the PDSCH and PDCCH. Tests call it. Enrollment does not.
if nargin < 2 || strlength(string(variant)) == 0
    variant = "enroll";
end
variant = string(variant);
cfgDL = nrDLCarrierConfig( ...
    "FrequencyRange", C.frequencyRange, ...
    "ChannelBandwidth", C.channelBandwidthMHz, ...
    "NumSubframes", C.waveformMs, ...
    "NCellID", C.nCellID);
cfgDL.SCSCarriers = {nrSCSCarrierConfig( ...
    "SubcarrierSpacing", C.subcarrierSpacingKHz, ...
    "NSizeGrid", C.nSizeGrid)};
cfgDL.BandwidthParts = {nrWavegenBWPConfig( ...
    "SubcarrierSpacing", C.subcarrierSpacingKHz, ...
    "NSizeBWP", C.nSizeGrid)};
cfgDL.SSBurst = nrWavegenSSBurstConfig( ...
    "BlockPattern", C.ssbCase, ...
    "TransmittedBlocks", [1 0 0 0], ...
    "Period", C.ssbPeriodMs);
cfgDL = fitAllocations(cfgDL, C.nSizeGrid);
if variant == "payload"
    cfgDL.PDSCH{1}.RNTI = 61;              % different scrambling from the enrolled PDSCH
    cfgDL.PDSCH{1}.NID = 311;
    cfgDL.PDSCH{1}.DataSource = "PN23";
    cfgDL.PDSCH{1}.Modulation = "16QAM";
    cfgDL.PDCCH{1}.RNTI = 61;
    cfgDL.PDCCH{1}.DataSource = "PN23";
end
[tx, info] = nrWaveformGenerator(cfgDL);
fs = info.ResourceGrids(1).Info.SampleRate;
tx = tx ./ rms(tx);
end

function cfgDL = fitAllocations(cfgDL, nSize)
% The default control and data allocations are 48 and 52 resource blocks.
% A 25-block or 24-block carrier is narrower than that, so those maps are cut
% to the bandwidth part. A wider carrier already contains them and stays as it is.
nGroups = floor(nSize / 6);
for k = 1:numel(cfgDL.CORESET)
    freq = double(cfgDL.CORESET{k}.FrequencyResources(:).');
    if 6 * numel(freq) > nSize
        cfgDL.CORESET{k}.FrequencyResources = ones(1, nGroups);
    end
end
for k = 1:numel(cfgDL.PDSCH)
    prb = double(cfgDL.PDSCH{k}.PRBSet(:).');
    cfgDL.PDSCH{k}.PRBSet = prb(prb >= 0 & prb < nSize);
end
end
