function [ result ] = computeStatistics( result, quantiles)
    
    kappa = result.prediction.samples.attenuation;
    eta = result.prediction.samples.refractive;

    lb = quantiles.lowerBound;
    ub = quantiles.upperBound;

    result.statistics.attenuation.mean = mean( kappa );
    result.statistics.attenuation.median = quantile( kappa, 0.500);
    result.statistics.attenuation.lowerBound = quantile( kappa, lb);
    result.statistics.attenuation.upperBound = quantile( kappa, ub);

    result.statistics.refractive.mean = mean( eta );
    result.statistics.refractive.median = quantile( eta, 0.500);
    result.statistics.refractive.lowerBound = quantile( eta, lb);
    result.statistics.refractive.upperBound = quantile( eta, ub);
end