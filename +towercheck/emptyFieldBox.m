function bounds = emptyFieldBox(center)
% The open field used to train the empty-scene tower network.
% A 1000 m square centered on the legitimate tower, on flat ground.
if nargin < 1 || numel(center) < 2
    center = [0, 0];
end
half = 500;
bounds = [center(1) - half, center(2) - half, 0, center(1) + half, center(2) + half, 0];
end
