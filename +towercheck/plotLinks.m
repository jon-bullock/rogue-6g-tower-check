function plotLinks(from, phones, color)
% Dashed lines from one site to each phone.
n = size(phones, 1);
x = nan(3 * n, 1);
y = nan(3 * n, 1);
for u = 1:n
    x(3 * u - 2) = from(1);
    y(3 * u - 2) = from(2);
    x(3 * u - 1) = phones(u, 1);
    y(3 * u - 1) = phones(u, 2);
end
plot(x, y, "--", "Color", color)
end
