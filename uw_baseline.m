function path=uw_baseline(root)
% 优先使用本项目中由 run_ablation 重建的基线，也兼容移到上级的历史版本。
path=fullfile(root,'baseline');
if ~isfolder(fullfile(path,'results'))
    path=fullfile(fileparts(root),'历史版本','第二版');
end
assert(isfolder(fullfile(path,'results')),'请先运行 run_ablation 生成第二版对照。')
end
