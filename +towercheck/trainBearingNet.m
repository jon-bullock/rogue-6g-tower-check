function model = trainBearingNet(positions, targets, flags)
% Fit phone east, north, and height to the received delay and the four baseline sines.
% When flags is passed, targets also include the excess delay and the last output
% is the chance that the straight line is open. That chance has its own loss.
% Full-batch Adam, tanh hidden layers, 16 units, 2500 steps, L2 penalty 1e-4.
positions = double(positions);
targets = double(targets);
hasLos = nargin >= 3 && ~isempty(flags);
if hasLos
    flags = double(flags(:));
    if numel(flags) ~= size(targets, 1)
        error("towercheck:bearing", "The line-of-sight flag needs one value per phone.");
    end
end
xMean = mean(positions, 1);
xStd = std(positions, 0, 1);
xStd(xStd < 1e-6) = 1;
yMean = mean(targets, 1);
yStd = std(targets, 0, 1);
yStd(yStd < 1e-6) = 1;
x = (positions - xMean) ./ xStd;
yn = (targets - yMean) ./ yStd;
nReg = size(targets, 2);
nOut = nReg;
if hasLos
    nOut = nReg + 1;
end
stream = RandStream("mt19937ar", "Seed", 0);
w1 = 0.3 * randn(stream, 3, 16);
b1 = zeros(1, 16);
w2 = 0.3 * randn(stream, 16, 16);
b2 = zeros(1, 16);
w3 = 0.3 * randn(stream, 16, nOut);
b3 = zeros(1, nOut);
m1 = 0; v1 = 0; mb1 = 0; vb1 = 0;
m2 = 0; v2 = 0; mb2 = 0; vb2 = 0;
m3 = 0; v3 = 0; mb3 = 0; vb3 = 0;
beta1 = 0.9;
beta2 = 0.999;
lr = 0.03;
n = size(x, 1);
for step = 1:2500
    if step == 1 || step == 2500 || mod(step, 50) == 0
        towercheck.progressNote(sprintf("Training the bearing network, step %d of 2500.", step), 0.75 + 0.23 * step / 2500);
    end
    h1 = tanh(x * w1 + b1);
    h2 = tanh(h1 * w2 + b2);
    raw = h2 * w3 + b3;
    lossG = zeros(n, nOut);
    lossG(:, 1:nReg) = (2 / n) * (raw(:, 1:nReg) - yn);
    if hasLos
        chance = 1 ./ (1 + exp(-raw(:, end)));
        lossG(:, end) = (2 / n) * (chance - flags);
    end
    gh2 = (lossG * w3.') .* (1 - h2.^2);
    gh1 = (gh2 * w2.') .* (1 - h1.^2);
    g3 = h2.' * lossG + 1e-4 * w3;
    gb3 = sum(lossG, 1);
    g2 = h1.' * gh2 + 1e-4 * w2;
    gb2 = sum(gh2, 1);
    g1 = x.' * gh1 + 1e-4 * w1;
    gb1 = sum(gh1, 1);
    [w3, m3, v3] = adamStep(w3, g3, m3, v3, beta1, beta2, lr, step);
    [b3, mb3, vb3] = adamStep(b3, gb3, mb3, vb3, beta1, beta2, lr, step);
    [w2, m2, v2] = adamStep(w2, g2, m2, v2, beta1, beta2, lr, step);
    [b2, mb2, vb2] = adamStep(b2, gb2, mb2, vb2, beta1, beta2, lr, step);
    [w1, m1, v1] = adamStep(w1, g1, m1, v1, beta1, beta2, lr, step);
    [b1, mb1, vb1] = adamStep(b1, gb1, mb1, vb1, beta1, beta2, lr, step);
end
model.w1 = w1;
model.b1 = b1;
model.w2 = w2;
model.b2 = b2;
model.w3 = w3;
model.b3 = b3;
model.xMean = xMean;
model.xStd = xStd;
model.yMean = yMean;
model.yStd = yStd;
model.hasLos = hasLos;
end

function [value, moment, velocity] = adamStep(value, grad, moment, velocity, beta1, beta2, lr, step)
moment = beta1 * moment + (1 - beta1) * grad;
velocity = beta2 * velocity + (1 - beta2) * grad.^2;
value = value - lr * (moment / (1 - beta1^step)) ./ (sqrt(velocity / (1 - beta2^step)) + 1e-8);
end
