function which = parseEnrollment(which)
% "matlab" loads enrolled.mat. "sionna" loads enrolled_sionna.mat.
if nargin < 1 || strlength(string(which)) == 0
    which = "matlab";
end
which = lower(strtrim(string(which)));
if which ~= "matlab" && which ~= "sionna"
    error("Enrollment must be ""matlab"" or ""sionna"".");
end
end
