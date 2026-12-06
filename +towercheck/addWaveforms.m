function y = addWaveforms(a, b)
% Sample-by-sample sum. The two delays can make the vectors different lengths.
n = max(length(a), length(b));
y = zeros(n, 1);
y(1:length(a)) = a;
y(1:length(b)) = y(1:length(b)) + b;
end
