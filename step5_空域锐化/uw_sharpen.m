function [out,diag]=uw_sharpen(I)
lab=rgb2lab(I); L=lab(:,:,1)/100;
% 非锐化掩模。软阈值滤掉弱噪声，限制高对比边缘的光晕。
D=L-imgaussfilt(L,1.45,'Padding','symmetric');
detail=sign(D).*max(abs(D)-0.005,0);
boost=0.075*tanh(1.15*detail/0.075);
lab(:,:,1)=100*min(1,max(0,L+boost));
out=min(1,max(0,lab2rgb(lab)));
% 观察层 · 图 5-1、5-3 锐化增量放大四倍后平移至中灰，亮为加亮，暗为压暗
diag.detail=min(1,max(0,0.5+4*boost));
end
