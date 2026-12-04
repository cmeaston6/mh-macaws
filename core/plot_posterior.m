function plot_posterior(f, samples, bins, options)

    arguments
        % The prior function
        f (1,1) function_handle
    
        % The posterior samples
        samples (:,:) double
    
        % The histogram bin count
        bins (1,1) double = 10
    
        % The domain size
        options.Domain (:,:) double = [0,1]
    
        % The desired scale anchor
        options.Anchor {mustBeValidAnchor} = 'start'
    
        % Whether to use integration for the scale factor
        options.Integrate (1,1) logical = 0
    end
    
    hold on;
    h = histogram(samples, bins,...
        'Normalization', 'pdf',...
        'FaceColor','#1E88E5',...
        'EdgeColor','k' );
    
    if options.Integrate
        scaleFactor = 1/integral(f,options.Domain(1),options.Domain(2));
    else
        edges = h.BinEdges;
        mid = h.BinWidth/2;
        
        if strcmpi(options.Anchor, 'max')
            [~,idx] = max(h.Values);
            options.Anchor = edges(idx) + mid;
        elseif strcmpi(options.Anchor, 'min')
            [~,idx] = min(h.Values);
            options.Anchor = edges(idx) + mid;
        elseif strcmpi(options.Anchor, 'start')
            options.Anchor = edges(1) + mid;
        elseif strcmpi(options.Anchor, 'end')
            options.Anchor = edges(end) - mid;
        end
        
        bin = find(edges(1:end-1) <= options.Anchor & options.Anchor < edges(2:end));
        
        binHeight = h.Values(bin);
        fHeight = f(options.Anchor);
        scaleFactor = binHeight/fHeight;
    end
    
    
    fplot(@(x) f(x)*scaleFactor, options.Domain,...
        'Color', '#D81B60',...
        'LineWidth', 2);

    xlabel("Sample Bins");
    ylabel("Probability Density");
    hold off;
end

function mustBeValidAnchor(anchor)
    anchors = {'max','min','start','end'};
    if isnumeric(anchor) && isscalar(anchor) && ~isnan(anchor); return; end
    if ismember(anchor, anchors); return; end
    error('PlotPosterior:Parameters:Anchor', 'Invalid anchor provided');
end