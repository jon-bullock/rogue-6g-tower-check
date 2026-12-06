function chance = predictGeom(model, row)
% Chance that this row came from the expected tower.
x = (row - model.xMean) ./ model.xStd;
raw = minibatchpredict(model.net, x, MiniBatchSize=1);
chance = double(gather(raw(1)));
end
