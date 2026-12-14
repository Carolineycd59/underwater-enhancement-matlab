function T=measure_stages
% 评估同一步骤的输入输出。对每幅照片使用固定的空间区域和像素集合。
root=uw_setup;
files=dir(fullfile(root,'data','SQUID_RGB','*_input_rgb.jpg'));
assert(~isempty(files),'请先执行 prepare_squid 和 run_batch。')
[~,steps]=uw_setup;
ids=["3158","3204","4376","4485"];
rect=[390 210 510 230;450 205 510 230;430 60 510 230;500 90 510 230];
rows={};
for f=files'
    [~,name]=fileparts(f.name); id=string(name(5:8));
    idx=find(ids==id);
    for k=2:4
        I=imread(fullfile(root,steps(k),'output',[name '.png']));
        assert(isequal(size(I),[914 1369 3]),'本评测仅针对原尺寸 SQUID 网页图。')
        lab=rgb2lab(im2single(I)); L=lab(:,:,1);
        chroma=hypot(lab(:,:,2),lab(:,:,3));
        if k==3
            mask=imerode(max(I,[],3)>12,ones(5));
            colored=mask & chroma>=10;
        end
        C=nan; clip=nan; mid=nan; high=nan; x0=nan; y0=nan;
        if k>=3
            C=mean(chroma(colored));
            clip=100*nnz(mask & any(I==0 | I==255,3))/nnz(mask);
        end
        if ~isempty(idx)
            r=rect(idx,:); x0=r(1); y0=r(2);
            x=x0+(0:r(3)-1); y=y0+(0:r(4)-1);
            M=imgaussfilt(L,2.6)-imgaussfilt(L,25);
            H=L-imgaussfilt(L,1);
            mid=std(M(y,x),0,'all'); high=std(H(y,x),0,'all');
        end
        rows(end+1,:)={char(id),k,x0,y0,mid,high,C,clip}; %#ok<AGROW>
    end
    fprintf('Measured %s\n',id);
end
T=cell2table(rows,'VariableNames',{'ID','Step','X','Y','MidStd','HighStd','ColorRegion','ClipPct'});
writetable(T,fullfile(root,'results','stage_metrics.csv'));
end
