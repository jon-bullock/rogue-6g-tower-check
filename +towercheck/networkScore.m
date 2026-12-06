function dz = networkScore(X, model)
% Scale a leftover the way training did, then score the reconstruction error.
% xMean is zero and xStd is one scale, so the mean radio pattern stays in Xn.
Xn = (X - model.xMean) ./ model.xStd;
Y = predict(model.net, Xn);
dz = mean((Xn - Y).^2, 2);
end
