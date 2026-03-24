function [ result ] = generateImaginarySamples( result )

    disp("");
    disp("Generating attenuation (kappa) samples:   0.00%")

    smc2Object = result.smc2;
    settings = result.settings;
    
    xMin = settings.xMin;
    xMax = settings.xMax;

    xStar = linspace( xMin, xMax, settings.nPredictionLocations);
    xStar = xStar(:);

    kappaSamples = zeros( settings.nSamples,...
                          settings.nPredictionLocations);

    progress = ParforIncrement();

    dq = parallel.pool.DataQueue;
    afterEach( dq, @(n) updateProgress( progress, n, settings.nSamples))

    parfor ii = 1:settings.nSamples

        [ logRealization_ii, ~]= computeRealization( smc2Object, settings);
        kappaSamples( ii, :) = exp( logRealization_ii );
        
        send( dq, ii);
    end

    fprintf("\b\b\b\b\b\b\b\b100.00%%\n");
    disp("Attenuation sample generation done.")

    result.prediction.x = xStar;
    result.prediction.samples.attenuation = kappaSamples;
end

function [] = updateProgress( progress, ii, iiMax)
    progress.increment = progress.increment + 1;
    percentage = 100 * progress.increment / iiMax;

    fprintf("\b\b\b\b\b\b\b\b")
    fprintf("%6.2f%%\n", percentage)
end