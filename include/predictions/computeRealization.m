function [ yRealization, classProbability] = computeRealization( smc2Object, settings)

    data = smc2Object.data;
    psi = smc2Object.psiParticles;
    
    gatingProbabilities = smc2Object.gatingProbabilities;
    innerSMCs = smc2Object.innerSmcObjects;
    
    N = smc2Object.settings.nInputDimensions;
    K = smc2Object.K;
    
    yMin = min( data.y );
    yMax = max( data.y );
    
    nX = settings.nPredictionLocations;
    
    xStar = linspace( settings.xMin, settings.xMax, nX)';
    yStar = linspace( yMin, yMax, nX)';

    leftExtrapolationInds = xStar < 0;
    rightExtrapolationInds = xStar > 1;

    dataStar = {};
    dataStar.x = xStar;
    dataStar.y = yStar;
    dataStar.R = computeDistanceMatrix( xStar );
    dataStar.innerR = computeInnerProductMatrix( xStar );

    dataLeft = {};
    dataLeft.x = [0];
    dataLeft.y = [0];
    dataLeft.R = computeDistanceMatrix( dataLeft.x );
    dataLeft.innerR = computeInnerProductMatrix( dataLeft.x );

    dataRight = {};
    dataRight.x = [1];
    dataRight.y = [0];
    dataRight.R = computeDistanceMatrix( dataRight.x );
    dataRight.innerR = computeInnerProductMatrix( dataRight.x);
    
    yRealization = zeros( nX, 1);

    J = smc2Object.settings.outerParticleAmount;
    M = smc2Object.settings.innerParticleAmount;
        
    nugget = settings.nugget;

    minN = Inf;
    
    while( true )
        
        try

            jj = randsample( J, 1, true, gatingProbabilities);
            m = randi( M );

            psi_jj = psi( jj, :);
            innerSmcObject_jj = innerSMCs{jj};
            thetaParticles_jj = innerSmcObject_jj.thetaParticles;

            muInds = 1:K;
            sigmaInds = (K+1):2*K;
            piInds = (2*K + 1):3*K;

            mu_jj = psi_jj( muInds );
            sigma_jj = psi_jj( sigmaInds );
            pi_jj = psi_jj( piInds );

            C_jj = innerSmcObject_jj.C;
            [~, ~, classProbability, ~] = partition( dataStar, mu_jj, sigma_jj, pi_jj);
            [~, ~, classProbabilityLeft, ~] = partition( dataLeft, mu_jj, sigma_jj, pi_jj);
            [~, ~, classProbabilityRight, ~] = partition( dataRight, mu_jj, sigma_jj, pi_jj);
            
            [ ~, leftExtrapolationClass] = max( classProbabilityLeft );
            [ ~, rightExtrapolationClass] = max( classProbabilityRight );

            for kk = 1:K

                C_jj_kk = C_jj{kk};

                if( ~isempty( C_jj_kk ) && size( C_jj_kk, 1) > 4  )
                    continue;
                end

                classProbability(:,kk) = 0;
            end

            classProbability( leftExtrapolationInds, :) = 0;
            classProbability( leftExtrapolationInds, leftExtrapolationClass) = 1;

            classProbability( rightExtrapolationInds, :) = 0;
            classProbability( rightExtrapolationInds, rightExtrapolationClass) = 1;

            rowSum = sum( classProbability, 2);
            rowSums = repmat( rowSum, 1, K);
            classProbability = classProbability ./ rowSums;

            % figure();
            % hold on

            for kk = 1:K

                C_jj_kk = C_jj{kk};

                if( isempty( C_jj_kk ) )
                    continue;
                end

                x_kk = C_jj_kk(:,1);
                y_kk = C_jj_kk(:,2);

                classProbability_kk = classProbability(:,kk);

                thetaInds_kk = computeThetaInds( kk, K, N);

                theta_m = thetaParticles_jj( m, thetaInds_kk);
                [ yStar_m, ~, yStarCov_m] = createResultPredictions( x_kk, y_kk, xStar, theta_m);

                L_kk = chol( yStarCov_m + nugget * eye( nX ), "lower");
                yRealization_kk = yStar_m + L_kk * randn( nX, 1);
                yRealization = yRealization + classProbability_kk .* yRealization_kk;

                % plot( x_kk, y_kk, '.', "MarkerSize", 25)
            end
            break
        catch
            
        end
        
%         nugget = 10 * nugget
    end
end