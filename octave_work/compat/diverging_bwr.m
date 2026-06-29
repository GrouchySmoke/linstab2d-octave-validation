function cmap = diverging_bwr(n)
  if nargin < 1
    n = 256;
  end

  n1 = floor(n/2);
  n2 = n - n1;

  % blue -> white
  b = [linspace(0,1,n1)', linspace(0,1,n1)', ones(n1,1)];

  % white -> red
  r = [ones(n2,1), linspace(1,0,n2)', linspace(1,0,n2)'];

  cmap = [b; r];
end
