function i1 = loudestStart(x, win)
% First sample of the strongest window of length win.
power = conv(abs(x).^2, ones(win, 1), "valid");
[~, i1] = max(power);
end
