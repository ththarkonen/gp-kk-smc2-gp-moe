function [R] = computePredictionInnerProductMatrix( x1, x2)
    
    n = size( x1, 1);
    m = size( x2, 1);
    R = zeros( n, m);
    
    for ii = 1:n
        for jj = 1:m
            
            x_ii = x1(ii);
            x_jj = x2(jj);
            
            R( ii, jj) = x_ii * x_jj;
        end
    end
end