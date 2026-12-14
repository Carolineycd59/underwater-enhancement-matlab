# RGT_3204 · 水下图像增强

[原始 JPEG](original.jpg) · [最终图](final.png) · [统计表](steps.csv) · [返回样本索引](../../README.md)

![五步总览](stages.png)

## [step1　灰度变换与颜色补偿](step1_灰度变换与颜色补偿/)

观察灰白标牌和水体的颜色，比较补偿、拉伸与色轴校正。 灰度标准差 26.90 → 46.76，平均梯度 0.88 → 1.58。

| 输入 | 输出 |
|---|---|
| ![输入](step1_灰度变换与颜色补偿/input.png) | ![输出](step1_灰度变换与颜色补偿/output.png) |

<details><summary>查看观察层 · 3 张</summary>

**Lab 色轴校正**　[查看大图](step1_灰度变换与颜色补偿/details/chroma_corrected.png)

![Lab 色轴校正](step1_灰度变换与颜色补偿/details/chroma_corrected.png)

**弱通道补偿**　[查看大图](step1_灰度变换与颜色补偿/details/compensated.png)

![弱通道补偿](step1_灰度变换与颜色补偿/details/compensated.png)

**分位拉伸**　[查看大图](step1_灰度变换与颜色补偿/details/stretch.png)

![分位拉伸](step1_灰度变换与颜色补偿/details/stretch.png)

</details>

## [step2　空域平滑](step2_空域平滑/)

放大平坦水域和物体边缘，比较颗粒变化与细节损失。 灰度标准差 46.76 → 46.72，平均梯度 1.58 → 1.32。

| 输入 | 输出 |
|---|---|
| ![输入](step2_空域平滑/input.png) | ![输出](step2_空域平滑/output.png) |

<details><summary>查看观察层 · 2 张</summary>

**高斯平滑明度**　[查看大图](step2_空域平滑/details/gaussian.png)

![高斯平滑明度](step2_空域平滑/details/gaussian.png)

**平滑权重，越暗越保留原边缘**　[查看大图](step2_空域平滑/details/weight.png)

![平滑权重，越暗越保留原边缘](step2_空域平滑/details/weight.png)

</details>

## [step3　频域光照校正](step3_频域光照校正/)

观察远处轮廓与背景的明暗分离。权重图不表示真实距离。 灰度标准差 46.72 → 35.97，平均梯度 1.32 → 1.44。

| 输入 | 输出 |
|---|---|
| ![输入](step3_频域光照校正/input.png) | ![输出](step3_频域光照校正/output.png) |

<details><summary>查看观察层 · 5 张</summary>

**估计光照**　[查看大图](step3_频域光照校正/details/illumination.png)

![估计光照](step3_频域光照校正/details/illumination.png)

**低通滤波器中心区域**　[查看大图](step3_频域光照校正/details/lowpass.png)

![低通滤波器中心区域](step3_频域光照校正/details/lowpass.png)

**中频响应，灰色为零附近**　[查看大图](step3_频域光照校正/details/midband.png)

![中频响应，灰色为零附近](step3_频域光照校正/details/midband.png)

**镜像扩展后的对数幅度谱**　[查看大图](step3_频域光照校正/details/spectrum.png)

![镜像扩展后的对数幅度谱](step3_频域光照校正/details/spectrum.png)

**轮廓增强权重**　[查看大图](step3_频域光照校正/details/structure_weight.png)

![轮廓增强权重](step3_频域光照校正/details/structure_weight.png)

</details>

## [step4　直方图均衡化](step4_直方图均衡化/)

留意彩色物体的纹理和高光。全局均衡图仅供对照。 灰度标准差 35.97 → 40.50，平均梯度 1.44 → 2.46。

| 输入 | 输出 |
|---|---|
| ![输入](step4_直方图均衡化/input.png) | ![输出](step4_直方图均衡化/output.png) |

<details><summary>查看观察层 · 5 张</summary>

**色度增益显示图**　[查看大图](step4_直方图均衡化/details/chroma_gain.png)

![色度增益显示图](step4_直方图均衡化/details/chroma_gain.png)

**均衡混合权重**　[查看大图](step4_直方图均衡化/details/clahe_weight.png)

![均衡混合权重](step4_直方图均衡化/details/clahe_weight.png)

**色域保留比例，白色表示无需缩减**　[查看大图](step4_直方图均衡化/details/gamut_weight.png)

![色域保留比例，白色表示无需缩减](step4_直方图均衡化/details/gamut_weight.png)

**全局均衡对照**　[查看大图](step4_直方图均衡化/details/global_equalized.png)

![全局均衡对照](step4_直方图均衡化/details/global_equalized.png)

**局部均衡明度**　[查看大图](step4_直方图均衡化/details/local_equalized.png)

![局部均衡明度](step4_直方图均衡化/details/local_equalized.png)

</details>

## [step5　空域锐化](step5_空域锐化/)

放大细小纹理，检查强边缘两侧是否出现光晕。 灰度标准差 40.50 → 40.88，平均梯度 2.46 → 3.13。

| 输入 | 输出 |
|---|---|
| ![输入](step5_空域锐化/input.png) | ![输出](step5_空域锐化/output.png) |

<details><summary>查看观察层 · 1 张</summary>

**锐化增量，灰色为零附近**　[查看大图](step5_空域锐化/details/detail.png)

![锐化增量，灰色为零附近](step5_空域锐化/details/detail.png)

</details>

原图来自 [SQUID](https://csms.haifa.ac.il/profiles/tTreibitz/datasets/ambient_forwardlooking/index.html)，Berman 等，IEEE TPAMI 2021。其余图像由本项目 MATLAB 代码生成。
