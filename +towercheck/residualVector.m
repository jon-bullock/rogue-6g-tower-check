function f = residualVector(z)
% Real and imaginary part of every PSS and SSS leftover sample, in order.
z = z(:);
f = reshape([real(z) imag(z)].', 1, []);
end
