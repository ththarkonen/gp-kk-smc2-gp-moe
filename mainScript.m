
clear
close all

fileNames = ["nkRGaAs.xlsx",...
             "nk-KCl.xlsx",...
             "tw.txt",...
             "twr.txt"];

nFiles = length( fileNames );

for fileName = fileNames

    filePath = "./data/" + fileName;
    fileData = readmatrix( filePath );

    if fileName == "nk-KCl.xlsx"
        fileData = fileData(1:2:end,:);
    end

    if fileName == "tw.txt"
        fileData = fileData(1:2:end,:);
    end

    if fileName == "twr.txt"
        fileData = fileData(1:2:end,:);
    end

    positiveInds = fileData(:,3) > 0;
    fileData = fileData( positiveInds, :);

    data = {};
    data.x = fileData(:,1);
    data.y = log( fileData(:,3) );

    [ data, settings] = preprocess( data );

    resultObject = smc2gpmoe( data, settings);
    saveResults( resultObject, fileName);
end

