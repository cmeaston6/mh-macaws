function figure_exporter(fileName, fig, ratio)

pageWidth = 8.27;
margin = 1;
figureSpace = 0.8;

width = figureSpace * (pageWidth - 2*margin);
height = width / ratio;

fig.Units = "inches";
fig.Position(3:4) = [width,height];
fontsize(fig, 12, "points");

for lgd = findall(fig, "Type", "legend")'
    lgd.Box = 'off';
    lgd.Orientation = "horizontal";
    lgd.ItemTokenSize = [10,0];
    if isa(lgd.Parent, 'matlab.graphics.layout.TiledChartLayout')
        lgd.Layout.Tile = 'north';
    else
        lgd.Location = "northoutside";
    end
end

set(findall(gcf, '-property', 'Interpreter'), 'Interpreter', 'latex')
set(findall(gcf, '-property', 'TickLabelInterpreter'), 'TickLabelInterpreter', 'latex')



dir = fileparts(mfilename('fullpath'));
cd(dir); cd('../figures');
exportgraphics(fig, fileName+".pdf",...
    "ContentType","vector",...
    "Padding","figure" ...
);
