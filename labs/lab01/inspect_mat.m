clear;clc;
load lineup.mat
whos
fprintf('=== lineup.mat ===\n');
vars = whos;
for i=1:numel(vars)
    fprintf('var: %s  size: %s  class: %s\n', vars(i).name, mat2str(vars(i).size), vars(i).class);
end
fprintf('y length = %d\n', length(y));

load lineup_n.mat
whos
fprintf('=== lineup_n.mat ===\n');
vars2 = whos;
for i=1:numel(vars2)
    fprintf('var: %s  size: %s  class: %s\n', vars2(i).name, mat2str(vars2(i).size), vars2(i).class);
end
