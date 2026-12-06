function resultTable = showComparison(R)
% Results table for the rows passed in. The last column names the failed check.
names = string({R.name})';
calls = string({R.call})';
missed = isnan([R.dz]');
calls(missed) = "Not scored";
resultTable = table(names, [R.dz]', [R.dp]', calls, ...
    VariableNames=["Case", "Autoencoder", "Path", "Check"]);
fprintf("Accepted on %d of %d rows.\n", sum([R.accept]), numel(R));
if any(missed)
    fprintf("%d rows were not scored because that link had no arrival.\n", sum(missed));
end
end
