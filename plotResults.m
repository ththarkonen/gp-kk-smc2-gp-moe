clear
close all

dataGaas = readmatrix("data/nkRGaAs.xlsx");
dataKcl = readmatrix("data/nk-KCl.xlsx");
dataTW = readmatrix("data/tw.txt");
dataTWR = readmatrix("data/twr.txt");

etaGaas = dataGaas(:,2);
etaKcl = dataKcl(:,2);
etaTW = NaN(size(dataTW(:,1)));
etaTWR = NaN(size(dataTW(:,1)));

resultGaas = load("results/gaas-result-folder-name/sskk.mat");
resultKcl = load("results/kcl-result-folder-name/sskk.mat");
resultTW = load("results/tw-result-folder-name/sskk.mat");
resultTWR = load("results/twr-result-folder-name/sskk.mat");

%%
close all

etas = { etaGaas, etaKcl, etaTW, etaTWR};
results = [ resultGaas, resultKcl, resultTW, resultTWR];
xLabels = ["$\omega\,\,[\textrm{eV}]$"];
fontSize = 35;

for ii = 1:4
    
    eta_ii = etas{ii};
    result_ii = results(ii);

    data_ii = result_ii.data.raw;
    xMin = min( data_ii.x );
    xMax = max( data_ii.x );
    
    xValid = data_ii.x( data_ii.y > 0 );
    xValidMax = max( xValid );
    xValidMin = min( xValid );

    xInterval = xValidMax - xValidMin;

    xStar = xInterval * result_ii.prediction.x + xValidMin;
    xStarArea = [ xStar; flipud( xStar )];

    kappaMedian = result_ii.statistics.attenuation.median(:);
    kappaLowerBound = result_ii.statistics.attenuation.lowerBound(:);
    kappaUpperBound = result_ii.statistics.attenuation.upperBound(:);

    kappaLowerBound = smooth( kappaLowerBound, 5);
    kappaUpperBound = smooth( kappaUpperBound, 5);
    
    ignoreLeft = result_ii.smc2.data.raw.y(1) == 0;
    
    zeroIndsLeft = [];
    
    if( ignoreLeft )
        zeroIndsLeft = result_ii.prediction.x < 0;
    end

    kappaMedian( zeroIndsLeft ) = 0;
    kappaLowerBound( zeroIndsLeft ) = 0;
    kappaUpperBound( zeroIndsLeft ) = 0;

    etaMedian = result_ii.statistics.refractive.median(:);
    etaLowerBound = result_ii.statistics.refractive.lowerBound(:);
    etaUpperBound = result_ii.statistics.refractive.upperBound(:);

    etaLowerBound = smooth( etaLowerBound, 5);
    etaUpperBound = smooth( etaUpperBound, 5);

    kappaArea = [ kappaLowerBound; flipud( kappaUpperBound )];
    etaArea = [ etaLowerBound; flipud( etaUpperBound )];

    xLabel_ii = xLabels(1);

    figure();
    hold on

    hData = plot( data_ii.x, data_ii.y);
    hData.LineWidth = 3;

    hKappa = plot( xStar, kappaMedian);
    hKappa.Color = "black";
    hKappa.LineWidth = 3;
    hKappa.LineStyle = "-.";

    hKappaArea = fill( xStarArea, kappaArea, hKappa.Color);
    hKappaArea.FaceAlpha = 0.25;
    hKappaArea.LineStyle = "none";

    hXL = xlabel( xLabel_ii );
    hXL.Interpreter = "latex";

    legendString = ["{\boldmath$\kappa$}",...
                    "$\rm{E}[${\boldmath$\kappa$}$^*]$",...
                    "$\rm{Var}_{95\%}[${\boldmath$\kappa$}$^*]$"];
    
    hLegend = legend( legendString );
    hLegend.Interpreter = "latex";
    % hLegend.Location = "southeast";

    ax = gca();
    ax.FontSize = fontSize;
    xlim([ xMin, xMax])
    % ylim([ 0, 4.5])

    figure();
    hold on

    h = plot( data_ii.x, eta_ii);
    h.LineWidth = 3;

    hEta = plot( xStar, etaMedian);
    hEta.Color = "black";
    hEta.LineStyle = "-.";
    hEta.LineWidth = 3;

    hEtaArea = fill( xStarArea, etaArea, hEta.Color);
    hEtaArea.FaceAlpha = 0.25;
    hEtaArea.LineStyle = "none";

    if( result_ii.anchor.x.std < 2 * eps )

        ySamples = random( result_ii.anchor.y, [10000,1]);

        x0 = xInterval * result_ii.anchor.x.mean + xValidMin;
        y0 = mean( ySamples );

        yLB = quantile( ySamples, 0.025);
        yUB = quantile( ySamples, 0.975);
        
        hAnchor = errorbar( x0, y0, yLB - y0, yUB - y0);
        hAnchor.LineStyle = "none";
        hAnchor.LineWidth = 2;
        hAnchor.Marker = ".";
        hAnchor.MarkerSize = 25;
        hAnchor.Color = [ 0.8500, 0.3250, 0.0980];
    else

        xSamples = random( result_ii.anchor.x, [10000,1]);
        xSamples = xInterval * xSamples + xValidMin;
        ySamples = random( result_ii.anchor.y, [10000,1]);

        x0 = mean( xSamples );
        y0 = mean( ySamples );

        xLB = quantile( xSamples, 0.025);
        xUB = quantile( xSamples, 0.975);

        yLB = quantile( ySamples, 0.025);
        yUB = quantile( ySamples, 0.975);
        
        hAnchor = errorbar( x0, y0, yLB - y0, yUB - y0, x0 - xLB, x0 - xUB);
        hAnchor.LineStyle = "none";
        hAnchor.LineWidth = 2;
        hAnchor.Marker = ".";
        hAnchor.MarkerSize = 25;
        hAnchor.Color = [ 0.8500, 0.3250, 0.0980];
    end

    hXL = xlabel( xLabel_ii );
    hXL.Interpreter = "latex";

    legendString = ["{\boldmath$\eta$}",...
                    "$\rm{E}[${\boldmath$\eta$}$^*]$",...
                    "$\rm{Var}_{95\%}[${\boldmath$\eta$}$^*]$",...
                    "$\pi_0( \omega_{\rm{a}}, \eta_{\rm{a}} )$"];

    hLegend = legend( legendString );
    hLegend.Interpreter = "latex";

    ax = gca();
    ax.FontSize = fontSize;
    xlim([ xMin, xMax])
end
