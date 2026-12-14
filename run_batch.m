function run_batch
root=uw_setup;
files=dir(fullfile(root,'data','SQUID_RGB','*_input_rgb.jpg'));
assert(~isempty(files),'没有找到 SQUID_RGB 样本。');
allstats=table; photos={}; labels=strings(0);
for k=1:numel(files)
    tic
    [R,T,F]=run_underwater(fullfile(files(k).folder,files(k).name),root,1369);
    allstats=[allstats;T]; %#ok<AGROW>
    photos(end+1:end+2)={F{1},R};
    id=extractBefore(string(files(k).name),"_input");
    labels(end+1:end+2)=[id+"   原图",id+"   五步增强"];
    fprintf('%d/%d %.2f s\n',k,numel(files),toc);
end
writetable(allstats,fullfile(root,'results','all_steps.csv'));
uw_sheet(photos,labels,2,420,fullfile(root,'results','all_pairs.png'));
for j=1:6:numel(photos)
    ix=j:min(j+5,numel(photos));
    uw_sheet(photos(ix),labels(ix),2,540,fullfile(root,'results',"group_"+ceil(j/6)+".png"));
end
disp('BATCH_OK')
end
