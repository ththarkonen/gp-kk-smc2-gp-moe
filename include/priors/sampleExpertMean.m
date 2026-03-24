function [expertMeans] = sampleExpertMean( J, kk, K, settings)

    dY = settings.prior.theta.maxY - settings.prior.theta.minY;
    expertMeans = dY * rand( J, 1) + settings.prior.theta.minY;
end