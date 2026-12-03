function bw2 = removeLargeArea(bw, maxArea, conn)
%REMOVELARGEAREA Keep only connected components with at most MAXAREA pixels.
%   BW2 = REMOVELARGEAREA(BW, MAXAREA) is the complement of BWAREAOPEN:
%   it removes every connected component larger than MAXAREA pixels
%   (8-connectivity by default) and keeps the small ones.
%
%   BW2 = REMOVELARGEAREA(BW, MAXAREA, CONN) uses connectivity CONN.
if nargin < 3
    conn = 8;
end
bw = logical(bw);
bw2 = bw & ~bwareaopen(bw, maxArea + 1, conn);
end
