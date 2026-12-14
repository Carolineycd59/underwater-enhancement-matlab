function [root,steps,ops]=uw_setup
root=fileparts(mfilename('fullpath'));
steps=["step1_灰度变换与颜色补偿","step2_空域平滑","step3_频域光照校正","step4_直方图均衡化","step5_空域锐化"];
for s=steps, addpath(fullfile(root,s)); end
ops={@uw_balance,@uw_denoise,@uw_flatfield,@uw_equalize,@uw_sharpen};
end
