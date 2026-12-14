function compare_casts
% 用同一位置比较三幅图的局部颜色。有色物体没有中性假设，记录色轴而不计算误差。
root=uw_setup;
ids=["3008" "4376" "4491"];
regions=[60 495 320 200;1000 80 230 150;340 380 190 98];
images={}; labels=strings(1,6);
stats=zeros(3,4);
for k=1:numel(ids)
    folder="RGT_"+ids(k)+"_input_rgb";
    for j=1:2
        if j==1, base=fullfile(uw_baseline(root)); tag="第二版";
        else, base=root; tag="第三版"; end
        I=imread(fullfile(base,'results',folder,'final.png'));
        images{end+1}=I; labels(2*k-2+j)=ids(k)+"   "+tag; %#ok<AGROW>
        r=regions(k,:);
        patch=I(r(2)+(0:r(4)-1),r(1)+(0:r(3)-1),:);
        lab=rgb2lab(patch);
        stats(k,2*j-1:2*j)=[median(lab(:,:,2),'all'),median(lab(:,:,3),'all')];
    end
end
T=[table(ids','VariableNames',{'Image'}),array2table(regions,'VariableNames',{'X','Y','Width','Height'}), ...
    array2table(stats,'VariableNames',{'a_V2','b_V2','a_V3','b_V3'})];
disp(T); writetable(T,fullfile(root,'results','cast_examples.csv'));
uw_sheet(images,labels,2,470,fullfile(root,'results','before_v3.png'));
A=imread(fullfile(root,'results','before_v3.png'));
imwrite(imresize(A,[NaN 900]),fullfile(root,'results','before_v3.jpg'),'Quality',96);
end


