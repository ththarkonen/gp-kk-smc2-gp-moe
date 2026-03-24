function [ kappaSample ] = sampleImaginaryPart( x, y, xStar, theta, settings)
    
    mode = {};
    mode.ignoreLeft = y(1) == 0;
    mode.ignoreRight = y(end) == 0;

    nS = settings.nPredictions;
    
    positiveInds = y > 0;
    xPositive = x( positiveInds );
    yPositive = y( positiveInds );

    xPositiveMin = min( xPositive );
    xPositiveMax = max( xPositive );

    [yStarP, ~, yStarCovP] = createPredictions( xPositive, yPositive, xStar, theta);

    covarianceNanInds = isnan( yStarCovP );
    yStarCovP( covarianceNanInds ) = 0;
    
    predictiveL = chol( yStarCovP + 0.0000001 * eye(nS), "lower");
    logKappaSample = yStarP + predictiveL * randn( nS, 1);

    kappaSample = exp( logKappaSample );

    if mode.ignoreLeft
        kappaSample( xStar < xPositiveMin ) = 0;
    end

    if mode.ignoreRight
        kappaSample( xStar > xPositiveMax ) = 0;
    end
end