function plot_autocorrelation(samples, options)

    arguments
        % The samples to calculate autocorrelation for
        samples (1,:) double
    
        options.Max (1,1) double...
            {   mustBePositive,...                                                                                                                                           
                mustBeReal,...
                mustBeInteger,...
                mustBeLessThanLength(options.Max,samples)   } = length(samples)-1
    end
    mu = mean(samples);
    muDiff = samples-mu;
    denominator = sum(muDiff.^2);
    
    correlations = zeros(1,options.Max+1);
    correlations(1) = 1;
    for k = 1:options.Max
        numerator = dot(muDiff(1:end-k)', muDiff(1+k:end));
        correlations(k+1) = numerator/denominator;
    end

    hold on;
    plot(0:options.Max, correlations,...
        'Color', '#1E88E5',...
        'LineWidth', 2 );
    yline(0);

    xlabel("Lag (k)");
    ylabel("Autocorrelation");
    hold off;
end


function mustBeLessThanLength(val, vec)
    if val < length(vec); return; end
    error('PlotAutocorrelation:Parameters:Max', 'Max must be less than sample size');
end