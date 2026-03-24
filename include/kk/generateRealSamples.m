function [ result ] = generateRealSamples( result )
    
    disp("Generating refractive (eta) samples:   0.00%")
    
    settings = result.settings;

    attenuationSamples = result.prediction.samples.attenuation;
    etaSamples = zeros( settings.nSamples, settings.nPredictionLocations);

    data_ii = result.smc2.data.raw;
    
    xValid = data_ii.x( data_ii.y > 0 );
    xValidMax = max( xValid );
    xValidMin = min( xValid );

    xInterval = xValidMax - xValidMin;
    
    ignoreLeft = result.smc2.data.raw.y(1) == 0;
    ignoreRight = result.smc2.data.raw.y(end) == 0;
    
    zeroIndsLeft = [];
    zeroIndsRight = [];
    
    if( ignoreLeft )
        zeroIndsLeft = result.prediction.x < 0;
    end
    
    if( ignoreRight )
        zeroIndsRight = result.prediction.x > 1;
    end
    
    x = xInterval * result.prediction.x + xValidMin;
    anchor = result.anchor;
    tolerance = xInterval * anchor.tolerance;
    
    attenuationSamples( :, zeroIndsLeft) = 0;
    attenuationSamples( :, zeroIndsRight) = 0;

    progress = ParforIncrement();

    dq = parallel.pool.DataQueue;
    afterEach( dq, @(n) updateProgress( progress, n, settings.nSamples))

    for ii = 1:settings.nSamples
        
        xa_ii = xInterval * random( anchor.x ) + xValidMin;
        ya_ii = random( anchor.y );
        
        kappa_ii = attenuationSamples( ii, :);

        eta_ii = sampleRealPart( x, kappa_ii, xa_ii, ya_ii, tolerance);
        eta_ii = correctRealPart( x, eta_ii, xa_ii, ya_ii);

        etaSamples( ii, :) = eta_ii;
        send( dq, ii);
    end

    fprintf("\b\b\b\b\b\b\b\b100.00%%\n");
    disp("Refractive sample generation done.")

    result.data.anchor = anchor;
    result.data = result.smc2.data;
    result.prediction.samples.refractive = etaSamples;
end

function [] = updateProgress( progress, ii, iiMax)
    progress.increment = progress.increment + 1;
    percentage = 100 * progress.increment / iiMax;

    fprintf("\b\b\b\b\b\b\b\b");
    fprintf("%6.2f%%\n", percentage)
end