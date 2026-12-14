# MATLAB 水下图像增强

用五个可单独调用的函数，逐步处理水下照片的蓝绿色偏、亮度起伏与低对比度。每步保存输入、输出和诊断图。MATLAB R2022b、Image Processing Toolbox，CPU 可运行，无需 OpenCV、深度学习模型或 GPU。

## 九张实拍样图

点击左侧编号进入单图目录，展开每步的「查看观察层」可直接查看滤波权重、频谱、色度增益等 16 张诊断图。右列左半为原图，右半为最终效果。下载仓库后用浏览器打开 **查看效果.html**，可以拖动分界线比较任意两个步骤或观察层。

| 样本与五步详情 | 原图与增强结果 |
|---|---|
| [RGT_3008](examples/RGT_3008/) | [![原图与增强](examples/RGT_3008/before_after.png)](examples/RGT_3008/) |
| [RGT_3158](examples/RGT_3158/) | [![原图与增强](examples/RGT_3158/before_after.png)](examples/RGT_3158/) |
| [RGT_3204](examples/RGT_3204/) | [![原图与增强](examples/RGT_3204/before_after.png)](examples/RGT_3204/) |
| [RGT_4376](examples/RGT_4376/) | [![原图与增强](examples/RGT_4376/before_after.png)](examples/RGT_4376/) |
| [RGT_4485](examples/RGT_4485/) | [![原图与增强](examples/RGT_4485/before_after.png)](examples/RGT_4485/) |
| [RGT_4491](examples/RGT_4491/) | [![原图与增强](examples/RGT_4491/before_after.png)](examples/RGT_4491/) |
| [RGT_5450](examples/RGT_5450/) | [![原图与增强](examples/RGT_5450/before_after.png)](examples/RGT_5450/) |
| [RGT_5469](examples/RGT_5469/) | [![原图与增强](examples/RGT_5469/before_after.png)](examples/RGT_5469/) |
| [RGT_5478](examples/RGT_5478/) | [![原图与增强](examples/RGT_5478/before_after.png)](examples/RGT_5478/) |

每张样本位于 examples/RGT_编号，包含 original.jpg、final.png、before_after.png、stages.png 和 steps.csv。五个 step 子目录各有 input.png、output.png、details 和说明。图像按原有像素尺寸保存。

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
prepare_squid(false)  % 优先复制 examples 里的原图，缺失时从作者网站获取
run_batch             % 在仓库目录生成各步图像与 results/all_steps.csv
measure_stages        % 输出第 3、4 步的局部统计
```

批处理结果与示例分开存放。运行 run_batch 后，各算法目录包含 input、output 和 details，results 子目录保存每张照片的终图和对照表。可将结果与 examples 逐项比较。

灰阶验证需要从[作者评测包](https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/files/underwater-dataset-evaluation-undisorted-params.zip) 中取出九个对应的 RGT_编号_params.mat，放入 data/gray_patches 后运行 check_colors。3158 没有灰阶标注。坐标仅用于评估。

## 指标说明

- all_steps.csv 给出各阶段的通道均值、灰度标准差与平均梯度，采用 0–255 尺度。
- stage_metrics.csv 使用四个固定区域的中频与高频残差标准差比较第 3 步前后。第 4 步的色度评测采用输入图中 C* ≥ 10 的固定彩色区域，ClipPct 表示有效区域内至少一通道到达端点的比例。
- gray_check.csv 在各色卡前六个灰块中心取 5 × 5 RGB 中位数，计算与中性轴的夹角。网页图缩放与压缩会影响结果。
- metrics 为本次测量的存档。中频对比度不代表物理距离，色度增大也不保证色彩真实。

## 数据与参考

来自 [SQUID 项目网页](https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/index.html) 的九张 RGB 样图用于课程实验。原始摄影作品权利归原作者所有。作者论文展示图和评测包未随附。

Berman D, Levy D, Avidan S, Treibitz T. [Underwater Single Image Color Restoration Using Haze-Lines and a New Quantitative Dataset](https://doi.org/10.1109/TPAMI.2020.2977624). IEEE TPAMI, 2021, 43(8), 2822–2837.

算法设计参考 [ACDC](https://github.com/Li-Chongyi/JOE2021_ACDC)、[RGB 与 Lab 联合增强](https://doi.org/10.3390/jmse14030310) 及数字图像处理教材。
