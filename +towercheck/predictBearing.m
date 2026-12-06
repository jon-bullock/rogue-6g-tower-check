function y = predictBearing(model, east, north, height)
% Delay in meters, then the two east sines and the two north sines.
% A network trained with a line-of-sight flag appends the excess delay and that chance.
x = ([east, north, height] - model.xMean) ./ model.xStd;
h1 = tanh(x * model.w1 + model.b1);
h2 = tanh(h1 * model.w2 + model.b2);
raw = h2 * model.w3 + model.b3;
if isfield(model, "hasLos") && model.hasLos
    nReg = numel(model.yMean);
    yReg = raw(1:nReg) .* model.yStd + model.yMean;
    chance = 1 ./ (1 + exp(-raw(end)));
    y = [yReg, chance];
    return
end
y = raw .* model.yStd + model.yMean;
end
