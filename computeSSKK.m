
clc
clear
close all

smc2_resultFolder = "results";
resultFolders = dir( smc2_resultFolder );
nFiles = length( resultFolders );

settings = struct();
settings.xMin = -0.25;
settings.xMax =  1.50;

settings.nSamples = 1000;
settings.nPredictionLocations = 2048;

settings.quantiles.lowerBound = 0.025;
settings.quantiles.upperBound = 0.975;

gaasAnchor = {};
gaasAnchor.tolerance = 0.01;

kclAnchor = {};
kclAnchor.tolerance = 0.01;

twAnchor = {};
twAnchor.tolerance = 0.01;

gaasAnchor.x = makedist("normal");
gaasAnchor.x.mu = 0.44;
gaasAnchor.x.sigma = eps;

gaasAnchor.y = makedist("normal");
gaasAnchor.y.mu = 3.541;
gaasAnchor.y.sigma = 0.10;

kclAnchor.x = makedist("normal");
kclAnchor.x.mu = 0.328358;
kclAnchor.x.sigma = 0.01;

kclAnchor.y = makedist("normal");
kclAnchor.y.mu = 1.0600;
kclAnchor.y.sigma = 0.025;

twAnchor.x = makedist("normal");
twAnchor.x.mu = 0.3972;
twAnchor.x.sigma = eps;

twAnchor.y = makedist("uniform");
twAnchor.y.Upper = 1.4921;
twAnchor.y.Lower = 1.4921 - eps;%1.4429;

for ii = 1:nFiles
    
    folder_ii = resultFolders(ii);
    
    skip = folder_ii.name == ".";
    skip = skip || folder_ii.name == "..";
    skip = skip || folder_ii.name == ".gitkeep";
    
    if( skip )
        continue
    end
    
    if( folder_ii.name == "gaas-result-folder-name" )
        rawDataPath = "./data/nkRGaAs.xlsx";
        anchor = gaasAnchor;
        settings.nugget = 1e-4;
    elseif( folder_ii.name == "kcl-result-folder-name" )
        rawDataPath = "./data/nk-KCl.xlsx";
        anchor = kclAnchor;
        settings.nugget = 1e-4;
    elseif( folder_ii.name == "tw-result-folder-name" )
        rawDataPath = "./data/tw.txt";
        anchor = twAnchor;
        settings.nugget = 1e-5;
    elseif( folder_ii.name == "twr-result-folder-name" )
        rawDataPath = "./data/twr.txt";
        anchor = twAnchor;
        settings.nugget = 1e-4;
    end
    
    rawData = readmatrix( rawDataPath );
    rawX = rawData(:,1);
    rawY = rawData(:,3);
    
    filePath = fullfile( folder_ii.folder, folder_ii.name, "resultObject.mat");
    smc2Object = load( filePath );
    
    smc2Object.data.raw.x = rawX;
    smc2Object.data.raw.y = rawY;
    
    result = {};
    result.smc2 = smc2Object;
    result.anchor = anchor;
    result.settings = settings;
    
    result.settings.scaling.x.min = min( smc2Object.data.raw.x );
    result.settings.scaling.x.max = max( smc2Object.data.raw.x );
    
    result = generateImaginarySamples( result );
    result = generateRealSamples( result );
    result = computeStatistics( result, settings.quantiles);
    
    savePath = fullfile( folder_ii.folder, folder_ii.name, "sskk.mat");
    save( savePath, "-struct", "result");
end