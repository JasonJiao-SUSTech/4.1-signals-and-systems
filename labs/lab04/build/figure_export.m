function figure_export(prefix)
% Export every open figure to figs/<prefix>_k.png with a printable
% (white) style: the batch-mode default theme is dark, which is useless
% on paper.
figs = findobj('Type','figure');
if isempty(figs)
    return
end
[~, ord] = sort([figs.Number]);
figs = figs(ord);
for j = 1:numel(figs)
    f = figs(j);
    set(f, 'Color', 'w');
    ax = findobj(f, 'Type', 'axes');
    for a = ax'
        set(a, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'ZColor', 'k');
        set(a, 'GridColor', [0.2 0.2 0.2], 'GridAlpha', 0.7);
        set(get(a, 'Title'), 'Color', 'k');
        set(get(a, 'XLabel'), 'Color', 'k');
        set(get(a, 'YLabel'), 'Color', 'k');
    end
    lg = findobj(f, 'Type', 'legend');
    for L = lg'
        set(L, 'Color', 'w', 'TextColor', 'k');
    end
    exportgraphics(f, fullfile('build', 'figs', sprintf('%s_%d.png', prefix, j)), ...
        'Resolution', 150, 'BackgroundColor', 'white');
end
end
