# MATLAB 水下图像增强

用五个可单独调用的函数，逐步处理水下照片的蓝绿色偏、亮度起伏与低对比度。每步保存输入、输出和诊断图。MATLAB R2022b、Image Processing Toolbox，CPU 可运行，无需 OpenCV、深度学习模型或 GPU。

## 单张照片

在 MATLAB 将当前文件夹设为本仓库根目录。不要对父目录使用 genpath，以免载入其他版本的同名函数。

```matlab
run_underwater
```

选择一张短边至少 64 像素的三通道 RGB 照片和输出文件夹。交互模式自动创建带时间戳的目录。也可以用下列形式指定路径，重复使用相同的文件名和目标目录会更新同名结果。

```matlab
[J, stats, frames] = run_underwater('sample.jpg', 'my_output', 1920);
montage(frames,'Size',[2 3])
```

长边超限时等比缩小。返回的 frames 含输入和五步结果。运行时传递浮点数组，PNG 仅供查看。最终图、并排对照、六幅流程图和统计表在输出目录的 results 子目录中。

|步骤|函数|主要操作|
|---|---|---|
|1|uw_balance|弱通道补偿、分位拉伸、幂律映射和 Lab 色偏约束|
|2|uw_denoise|按亮度残差调节高斯平滑，对色度单独滤波|
|3|uw_flatfield|镜像扩展、对数亮度频域低通与中频增强|
|4|uw_equalize|限制对比度自适应直方图均衡、纹理加权、色域限制|
|5|uw_sharpen|带软阈值和幅度限制的非锐化掩模|

## 复现实验

```matlab
prepare_squid(false)  % 仅从作者网站获取 9 张 RGB 网页图
run_batch             % 在仓库目录生成各步图像与 results/all_steps.csv
measure_stages        % 分别比较第 3、4 步的输入和输出，写入 stage_metrics.csv
run_ablation          % 第 3、4 步各选 V2 或 V3，生成 36 条记录
review_v3             % 固定区域色度、对比度、端点像素比例
compare_casts         % 三处局部色轴中位数
```

下载受限时可从 [SQUID 项目网页](https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/index.html) 的 files 目录手动保存 RGT_编号_input_rgb.jpg 到 data/SQUID_RGB。使用 1369 × 914 的 3008、3158、3204、4376、4485、4491、5450、5469、5478 九个编号。指定矩形只适用于上述网页图。第二版的两个函数以 _v2 区分，基线图写入 baseline/results。无需另外下载历史项目。

可选灰阶评测需运行 prepare_squid(true) 获取作者网页结果，再从[官方评测包](https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/files/underwater-dataset-evaluation-undisorted-params.zip) 中取九个 RGT_编号_params.mat 放入 data/gray_patches，然后运行 check_colors 和 make_preview。3158 无色卡标注，统计时跳过。作者输出仅作展示和同口径比较，不参与增强。

## 指标解读

- stage_metrics.csv 取自本次五步流程导出的 PNG。用第 2、3 步输出比较频域处理前后的固定框，用第 3、4 步输出比较均衡化前后的色度和通道端点比例。色度掩模固定在第 3 步结果上。没有对应测量的格子记为 NaN。
- 下述版本对照另在最终输出上进行，和逐步评测采用不同的输入。metrics/gray_history.csv 是前期两次实验的归档数据，供核对灰阶角度。
- GrayStd、Gradient 分别为灰度标准差和平均梯度幅值，采用 0–255 尺度。黑边按输入图的连通性识别。
- ColorRegion 在第二版有效区域中固定 C* ≥ 10 的像素，ClipPct 记录任一通道为 0 或 255 的比例。色度增加不保证颜色准确。
- MidStd 为四个固定区域内两尺度高斯滤波之差的标准差。HighStd 也包含真实细节。没有物理深度、透射率或无水真值。
- gray_check 使用网页 JPEG 缩放后在每张色卡前六个灰块中心取 5 × 5 中位数，计算 RGB 与中性轴的夹角。每图先平均，再跨图等权平均。
- metrics 保存本次实验的 CSV，便于核对。样本也用于调参，结果仅说明这组照片上的变化。

## 资料

图像和坐标来自 [Berman 等的 SQUID](https://doi.org/10.1109/TPAMI.2020.2977624)，仓库不分发数据或作者输出。算法设计参考了 [ACDC](https://github.com/Li-Chongyi/JOE2021_ACDC)、[RGB 与 Lab 联合增强](https://doi.org/10.3390/jmse14030310) 以及数字图像处理教材。本实现采用经验参数，未使用论文模型权重。
