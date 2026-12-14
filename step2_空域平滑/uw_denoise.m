function [out,diag]=uw_denoise(I)
% 亮度采用弱高斯平滑，色度使用较大的窗口以抑制彩色斑点。
lab=rgb2lab(I);
L=lab(:,:,1)/100;
S=imgaussfilt(L,0.85,'Padding','symmetric');
% 强边缘处减小平滑权重。
w=0.68./(1+(abs(S-L)/0.035).^2);
lab(:,:,1)=100*(L+w.*(S-L));
for c=2:3
    lab(:,:,c)=imgaussfilt(lab(:,:,c),1.15,'Padding','symmetric');
end
out=min(1,max(0,lab2rgb(lab)));
% 观察层 · 图 2-1 高斯平滑后的归一化明度
diag.gaussian=S;
% 观察层 · 图 2-1、2-3 平滑混合权重，越暗保留的原始明度越多
diag.weight=w;
end
