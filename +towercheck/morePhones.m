function phones = morePhones(first)
% Saved Trial 2 phones, leaving out a phone that is already the assumed one.
saved = towercheck.savedPhones();
same = abs(saved(:, 1) - first(1)) < 0.5 & abs(saved(:, 2) - first(2)) < 0.5;
phones = saved(~same, :);
end
