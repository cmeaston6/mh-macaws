function plot_trace(samples, percentile)

arguments
    % The posterior samples
    samples (:,1) double

    % The quartile percentage
    percentile (1,1) double = 0.25
end

hold on;
sz = length(samples);

meanOverTime = zeros(1,sz);
upperQOverTime = zeros(1,sz);
lowerQOverTime = zeros(1,sz);

runningSum = 0;
avl = AVL();

for i = 1:sz
    runningSum = runningSum + samples(i);
    meanOverTime(i) = runningSum ./ i;

    avl.Add(samples(i));
    upperQOverTime(i) = avl.Percentile(1 - percentile);
    lowerQOverTime(i) = avl.Percentile(percentile);
end

x = 1:sz;
plot(x, samples,...
    'Color', '#1E88E5',...
    'LineWidth', 0.6 );
plot(x, meanOverTime,...
    'Color', '#D81B60',...
    'LineWidth', 2 );
plot(x, lowerQOverTime,...
    'Color', '#004D40',...
    'LineWidth', 1.8 );
plot(x, upperQOverTime,...
    'Color', '#004D40',...
    'LineWidth', 1.8,...
    'HandleVisibility', 'off' );

xlabel("Iteration");
ylabel("Sample Value");
hold off;
end