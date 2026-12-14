function review_v3
% 固定在同一机位同一矩形内比较两版。框只用于观察，增强算法不读取这些坐标。
root=uw_setup; old=fullfile(uw_baseline(root));
files=dir(fullfile(root,'data','SQUID_RGB','*_input_rgb.jpg'));
ids=["3158","3204","4376","4485"];
rect=[390 210 510 230;450 205 510 230;430 60 510 230;500 90 510 230];
images=cell(1,8); labels=strings(1,8);
stats=zeros(numel(files),6); details=zeros(4,4); names=strings(numel(files),1);
for k=1:numel(files)
    [~,id]=fileparts(files(k).name);
    names(k)=string(id(5:8)); idx=find(ids==names(k));
    for j=1:2
        if j==1, base=old; tag="第二版"; else, base=root; tag="第三版"; end
        I=imread(fullfile(base,'results',id,'final.png'));
        lab=rgb2lab(im2single(I)); L=lab(:,:,1);
        C=hypot(lab(:,:,2),lab(:,:,3));
        if j==1
            mask=imerode(max(I,[],3)>12,ones(5));
            colored=mask & C>=10;
        end
        stats(k,j)=mean(C(mask)); stats(k,2+j)=mean(C(colored));
        stats(k,4+j)=100*nnz(mask & any(I==0 | I==255,3))/nnz(mask);
        if isempty(idx),continue;end
        r=rect(idx,:); x=r(1)+(0:r(3)-1); y=r(2)+(0:r(4)-1);
        mid=imgaussfilt(L,2.6)-imgaussfilt(L,25);
        noise=L-imgaussfilt(L,1);
        details(idx,j)=std(mid(y,x),0,'all');
        details(idx,2+j)=std(noise(y,x),0,'all');
        images{2*idx-2+j}=I(y,x,:); labels(2*idx-2+j)=names(k)+"   "+tag;
    end
end
T=[table(names,'VariableNames',{'ID'}),array2table(stats,'VariableNames', ...
    {'Chroma2','Chroma3','ColorRegion2','ColorRegion3','ClipPct2','ClipPct3'})];
U=[table(ids','VariableNames',{'ID'}),array2table([rect details],'VariableNames', ...
    {'X','Y','Width','Height','MidStd2','MidStd3','HighStd2','HighStd3'})];
disp(T);disp(U);disp(mean(stats));disp(mean(details));
p=fullfile(root,'results');
writetable(T,fullfile(p,'color_v3.csv'));writetable(U,fullfile(p,'regions_v3.csv'));
uw_sheet(images,labels,2,510,fullfile(p,'distance_v3.png'));
out=imread(fullfile(p,'distance_v3.png'));
imwrite(imresize(out,[NaN 930]),fullfile(p,'distance_v3.jpg'),'Quality',96);
end

