function [net, loss] = trainFingerprintNet(XTrain)
% Learn the repeatable PSS and SSS leftover. The mean pattern is still in XTrain.
% Extra noise is added only to the input. The target is the clean row, so the
% network keeps the radio pattern and lets one capture's noise go.
nFeat = size(XTrain, 2);
layers = [
    featureInputLayer(nFeat)
    fullyConnectedLayer(64)          % room to mix the 508 leftover numbers
    reluLayer
    fullyConnectedLayer(16)          % narrow middle. This is what the model keeps.
    reluLayer
    fullyConnectedLayer(64)
    reluLayer
    fullyConnectedLayer(nFeat)];
options = trainingOptions("adam", ...
    MaxEpochs=200, ...
    MiniBatchSize=32, ...
    InitialLearnRate=1e-3, ...
    L2Regularization=1e-4, ...
    Shuffle="every-epoch", ...
    Verbose=false, ...
    Plots="none", ...
    OutputFcn=@fingerprintProgress);
XNoisy = XTrain + 0.2 * randn(size(XTrain));
[net, info] = trainnet(XNoisy, XTrain, layers, "mse", options);
loss = info.TrainingHistory.Loss;
end

function stop = fingerprintProgress(info)
% One line on the enrollment popup each time the epoch number changes.
% trainnet calls this once per iteration, and the first call can omit the epoch.
stop = false;
persistent lastEpoch
if isempty(lastEpoch)
    lastEpoch = -1;
end
if ~isstruct(info) || ~isfield(info, "Epoch") || isempty(info.Epoch)
    return
end
epoch = double(info.Epoch);
if ~isscalar(epoch) || ~isfinite(epoch) || epoch == lastEpoch
    return
end
lastEpoch = epoch;
towercheck.progressNote(sprintf("Epoch %d of 200.", epoch), 0.80 + 0.18 * epoch / 200);
end
