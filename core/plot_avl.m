function plot_avl(avl)
    root = avl.Root;
    if isempty(root); return; end

    map = containers.Map();
    map('valueMap') = [root.Value];
    map('nodeSet') = [];
    map('edgeSet') = [];

    recurse(root.Left, 1, map);
    recurse(root.Right, 1, map);

    G = digraph(map('nodeSet'), map('edgeSet'));

    hold on;
    p = plot(G, 'Layout', 'layered', 'Direction', 'down', ...
        'Marker', 'o', 'MarkerSize', 28, 'NodeLabel', {});

    vals = map('valueMap');
    for i = 1:numel(vals)
        text(p.XData(i), p.YData(i), string(vals(i)), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', ...
            'FontSize', 20, 'FontWeight', 'bold');
    end
    axis off;
end

function recurse(node, pIdx, data)
    if isempty(node); return; end
    
    data('valueMap') = [data('valueMap'), node.Value];
    data('nodeSet') = [data('nodeSet'), pIdx];
    
    idx = numel(data('valueMap'));
    data('edgeSet') = [data('edgeSet'), idx];
    
    recurse(node.Left, idx, data);
    recurse(node.Right, idx, data);
end