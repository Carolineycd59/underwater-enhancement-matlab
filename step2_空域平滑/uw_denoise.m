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
diag.gaussian=S;
diag.weight=w;
end
