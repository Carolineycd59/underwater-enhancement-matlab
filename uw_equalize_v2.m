function [out,diag]=uw_equalize_v2(I)
lab=rgb2lab(I); L=lab(:,:,1)/100;
% 全局均衡化仅作对照。局部增强与原亮度融合，避免放大水体中的噪点。
diag.global_equalized=histeq(L,256);
C=adapthisteq(L,'NumTiles',[8 8],'ClipLimit',0.009,'NBins',256);
diag.local_equalized=C;
lab(:,:,1)=100*(0.53*L+0.47*C);
out=min(1,max(0,lab2rgb(lab)));
end

