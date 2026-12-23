<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第6层 · 结果图：实验数据怎么画

前五层收的是结构图：硬件长什么样。这一层收的是**结果图**：实验数据怎么画出来。范围是同样的 51 篇论文，把其中每一张用数据说话的图（柱状图、折线图、散点图、分布图、热力图，以及版图和芯片实测图）都过了一遍，逐张记下它是什么图型、用来说明什么，再从中挑出 124 张收进来，并标注每张图用了哪些画法。
本页分三部分：6.1–6.2 是统计和选图型的对照表；6.3–6.12 按“这张图要回答什么问题”分节，每节先讲要点再看原图；6.13–6.15 是配色、样式和检查清单。

**目录**：[6.1 全貌](#61-先看全貌这-51-篇论文的结果图) · [6.2 选图型](#62-先定要说什么再选图型) · [6.3 和别人比](#63-和别人比分组柱状图) · [6.4 柱 + 线](#64-柱--线一张图说两件事) · [6.5 构成与分解](#65-拆开看构成与分解) · [6.6 趋势](#66-随参数怎么变折线图) · [6.7 权衡](#67-权衡与设计空间散点pareto-前沿roofline) · [6.8 分布](#68-分布与波动) · [6.9 二维数据](#69-两个参数同时变热力图和其他二维图) · [6.10 消融](#610-消融一步一步加上去) · [6.11 时间](#611-时间与过程) · [6.12 物理实现](#612-物理实现与实测) · [6.13 配色](#613-配色) · [6.14 样式](#614-样式约定) · [6.15 检查清单](#615-画结果图之前的检查清单)

---

## 6.1 先看全貌：这 51 篇论文的结果图

### 数量

| 项目 | 数量 |
|---|---|
| 论文 | 51 篇 |
| 这些论文里的图（按图号数） | 566 张 |
| 其中结果图 | **260 张**（46%） |
| 每篇论文的结果图 | 最少 1 张，中位数 5 张，最多 18 张 |
| 结果图里的物理实现类（版图、布局截图、芯片照片） | 9 张 |
| 结果图里通栏排版的 | 32 张（12%） |
| 结果图的图文件 | 299 个：矢量文件 264，直接写在 LaTeX 源码里（pgfplots）26，位图 9 |
| 收进本层的 | **124 张** |


- **什么算结果图**：主体是数据的图。评估部分的对比图算，动机部分用来说明“问题有多严重”的数据图也算；版图、布局截图、芯片照片和实测图归为物理实现类，一并算进来。示意图里顺手画的几根柱子不算。
- **这些论文里接近一半的图是结果图**。一篇论文少则 1 张，多则 18 张。
- **怎么收的**：
  - 作者有单独矢量图文件的，和前五层一样从 arXiv 源码包里取出来转成 SVG。
  - 有 26 张图是用 pgfplots 直接写在 LaTeX 源码里的，源码包里没有图文件。这类图从 arXiv 上编译好的论文 PDF 的页面上按图的范围裁出，同样是矢量，本层收了 11 张。
  - 位图不收；同一篇论文里画法相同的图只收一两张；转成 SVG 后体积过大的（几千个散点、几百条线）不收。没收的图也都记在 `catalog/result_figures.tsv` 里，有图号、图型和用途，可以按图号去原文看。

### 都是些什么图

| 大类 | 包含的图型 | 图数 | 占结果图的比例 |
|---|---|---:|---:|
| 柱状图一族 | 分组柱状图、柱线组合图、堆叠柱状图、简单柱状图、百分比堆叠柱、三维柱状图 | 144 | 55% |
| 折线图 | 折线图 | 56 | 22% |
| 散点图与 Pareto 图 | 散点图、Pareto 前沿图、Roofline 图 | 31 | 12% |
| 分布类 | 箱线图、直方图、范围与误差线图、累积分布图、小提琴图 | 20 | 8% |
| 物理实现类 | 版图与照片、Shmoo 图 | 10 | 4% |
| 二维着色类 | 热力图、等高线图、点阵图 | 7 | 3% |
| 其他 | 表格、时间线、堆叠面积图 | 6 | 2% |
| 饼图与层次分解 | 饼图、层次分解图 | 5 | 2% |


- **柱状图一族占了一半以上**，其中最多的是分组柱状图；折线图约占两成；散点图和 Pareto 前沿图合起来一成多。
- 饼图、热力图、箱线图各只有几张。它们不是不能用，而是只在特定的问题上才比柱状图合适，见 6.2。
- 下面是细分到每种图型的数字，“例图”一栏可以直接点开。

| 图型 | 含这种图型的图 | 占结果图的比例 | 本层收录 | 例图 |
|---|---:|---:|---:|---|
| 分组柱状图 | 78 | 30% | 29 | [ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg)、[各基准上的加速比](svg/speedup_bars_baseline_geomean__comefa2022.svg) |
| 折线图 | 56 | 22% | 21 | [ADP 随 LUT 大小的变化](svg/adp_vs_lut_size_lines__kratos2024.svg)、[精度随层数的变化](svg/accuracy_vs_layers_annotated_lines__polylut2023.svg) |
| 柱线组合图 | 30 | 12% | 15 | [面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg)、[位宽扫描：时间柱 + 周期数线](svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg) |
| 堆叠柱状图 | 23 | 9% | 13 | [峰值吞吐：基础部分 + 各方案增量](svg/throughput_base_plus_increment_bars__comefa2022.svg)、[延迟随输入 / 输出长度的变化](svg/latency_grayscale_stack_axis_arrow__dfx2022.svg) |
| 散点图 | 17 | 7% | 7 | [CAD 运行时间与电路规模](svg/runtime_scatter_trendline__koios2021.svg)、[候选设计的能效与面积效率](svg/efficiency_scatter_colorbar__accelcim2026.svg) |
| Pareto 前沿图 | 12 | 5% | 5 | [错误率与资源的 Pareto 前沿](svg/error_vs_luts_pareto_steps__polylut2023.svg)、[错误率与延迟的 Pareto 前沿](svg/error_vs_latency_pareto_labeled__neuralut2024.svg) |
| 简单柱状图 | 12 | 5% | 6 | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[多 FPGA 可扩展性](svg/scalability_bars_step_ratios__dfx2022.svg) |
| 百分比堆叠柱 | 11 | 4% | 7 | [运算量占比与延迟占比](svg/ops_vs_latency_share_linked_bars__dfx2022.svg)、[指令与停顿占比](svg/stall_fraction_table_bars__terapool2026.svg) |
| 版图与照片 | 9 | 3% | 5 | [FPGA 布局图与资源占用表](svg/fpga_layout_resource_table__dfx2022.svg)、[不同规模下的布线拥塞图](svg/routing_congestion_maps__terapool2026.svg) |
| 箱线图 | 8 | 3% | 5 | [ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg)、[有无跳连的精度分布](svg/accuracy_boxplots_ablation__neuralut2024.svg) |
| 直方图 | 6 | 2% | 5 | [布线通道利用率分布对比](svg/channel_utilization_histogram_pair__doubleduty2025.svg)、[能效下降幅度的分布](svg/efficiency_drop_histogram__accelcim2026.svg) |
| 热力图 | 4 | 2% | 4 | [加速比随矩阵尺寸的变化](svg/speedup_heatmap_grid__bramac2023.svg)、[片上网络流量热图](svg/network_traffic_heat_on_topology__gemini2024.svg) |
| 饼图 | 4 | 2% | 3 | [延迟分解](svg/latency_breakdown_pie__dfx2022.svg)、[面积与延迟分解](svg/area_delay_breakdown_grayscale_pies__bramac2023.svg) |
| Roofline 图 | 3 | 1% | 2 | [Roofline 模型](svg/roofline_hand_drawn__hgpipe2024.svg)、[Roofline 模型](svg/roofline_bandwidth_lines__topkspmv2021.svg) |
| 范围与误差线图 | 3 | 1% | 3 | [最高频率的范围](svg/fmax_range_plot__kratos2024.svg)、[两套基准的指标范围与平均值](svg/benchmark_metric_ranges__koios2021.svg) |
| 表格 | 3 | 1% | 3 | [FPGA 布局图与资源占用表](svg/fpga_layout_resource_table__dfx2022.svg)、[指令与停顿占比](svg/stall_fraction_table_bars__terapool2026.svg) |
| 三维柱状图 | 2 | 1% | 1 | [并行因子与分块大小的消融](svg/ablation_3d_bars__hida2024.svg) |
| 时间线 | 2 | 1% | 2 | [流水线各模块的实测时序](svg/pipeline_timing_trace__hgpipe2024.svg)、[注意力加速比与阶段时间线](svg/speedup_bars_stage_timeline__sparta2027.svg) |
| 等高线图 | 2 | 1% | 1 | [神经元输出的等高线图](svg/decision_surface_contours__polylut2023.svg) |
| 累积分布图 | 2 | 1% | 2 | [SRAM 需求的累积分布](svg/sram_demand_cdf_panels__regate2025.svg)、[块占用率的分布与累积分布](svg/occupancy_distribution_zoom_inset__tailors2023.svg) |
| Shmoo 图 | 1 | 0% | 1 | [Shmoo 图与实测能效](svg/shmoo_and_measured_efficiency__gemmchip2026.svg) |
| 堆叠面积图 | 1 | 0% | 1 | [片上网络延迟遥测](svg/latency_telemetry_stacked_area__radsim2022.svg) |
| 小提琴图 | 1 | 0% | 1 | [权重稀疏度](svg/sparsity_violins_attention_heatmap__sparta2027.svg) |
| 层次分解图 | 1 | 0% | 1 | [层次化面积分解](svg/hierarchical_area_breakdown_bars__terapool2026.svg) |
| 点阵图 | 1 | 0% | 1 | [每一层最优的数据流](svg/best_dataflow_per_layer_dots__flexagon2023.svg) |


### 用什么软件画的

这一栏读的是每个图文件自带的元数据（PDF 的 Creator / Producer 字段），不是猜的。

| 导出图文件的软件 | 结果图的图文件（共 299 个） | 结构图（前五层，共 157 张） |
|---|---:|---:|
| Matplotlib | 136（45%） | 1（1%） |
| Inkscape | 36（12%） | 42（27%） |
| LaTeX（TikZ / pgfplots） | 33（11%） | 6（4%） |
| macOS 导出（Quartz） | 15（5%） | 12（8%） |
| cairo | 13（4%） | 2（1%） |
| PowerPoint | 11（4%） | 7（4%） |
| 未记录 | 11（4%） | — |
| Excel | 9（3%） | — |
| 位图（来源不明） | 9（3%） | — |
| draw.io | 5（2%） | 32（20%） |
| Chromium 导出（draw.io 桌面版等） | 5（2%） | 17（11%） |
| OmniGraffle | 5（2%） | 15（10%） |
| CorelDRAW | 5（2%） | 4（3%） |
| Google 文档 / 幻灯片 | 3（1%） | 2（1%） |
| 其他 | 3（1%） | — |
| Visio | — | 9（6%） |
| Illustrator | — | 4（3%） |
| Canva | — | 2（1%） |
| Windows 打印（Distiller 等） | — | 2（1%） |


- **结果图接近一半出自 Matplotlib**；结构图几乎不用它，主要用 Inkscape、draw.io、OmniGraffle 和 Visio。画数据和画框图是两套工具。
- **用 pgfplots 画的约占一成**。好处是字体、字号和正文完全一致，见 6.3 和 6.7 里标了 pgfplots 的几张。
- Excel 和 PowerPoint 加起来不到一成，但没有消失：DFX（MICRO 2022）的结果图全部是 Excel 画的。
- 读这张表要注意：
  - 记录下来的是**最后一个写出这个文件的软件**。用 Matplotlib 画完再拿到 Inkscape 里调整位置、加标注，记录的就是 Inkscape；结果图里那一成多的 Inkscape，从图的样子看多数是这种情况。
  - “macOS 导出”是在苹果电脑上通过系统的打印功能存成 PDF，原软件可能是 Keynote、PowerPoint 或 Excel。
  - “未记录”是文件里没有写这两个字段。

---

## 6.2 先定要说什么，再选图型

下表是统计出来的：每种用途下，这些论文实际用得最多的是哪几种图型。

| 想说明什么 | 图数 | 论文里最常用的图型（括号里是图数） | 例图 |
|---|---:|---|---|
| 性能对比 | 76 | 分组柱状图（40）、柱线组合图（12）、折线图（11）、堆叠柱状图（9） | [最高频率的范围](svg/fmax_range_plot__kratos2024.svg)、[峰值吞吐：基础部分 + 各方案增量](svg/throughput_base_plus_increment_bars__comefa2022.svg) |
| 与已有工作对比 | 54 | 分组柱状图（34）、Pareto 前沿图（8）、堆叠柱状图（5）、折线图（4） | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[错误率与延迟的 Pareto 前沿](svg/error_vs_latency_pareto_labeled__neuralut2024.svg) |
| 负载特征与动机 | 54 | 折线图（11）、分组柱状图（10）、百分比堆叠柱（9）、堆叠柱状图（6） | [两套基准的指标范围与平均值](svg/benchmark_metric_ranges__koios2021.svg)、[延迟随输入 / 输出长度的变化](svg/latency_grayscale_stack_axis_arrow__dfx2022.svg) |
| 能耗与能效 | 39 | 分组柱状图（17）、柱线组合图（12）、堆叠柱状图（9）、折线图（3） | [节能量按部件分解](svg/energy_savings_stack_total_labels__regate2025.svg)、[能耗与加速比随稀疏度的变化](svg/energy_bars_speedup_line_takeaway__s2ta2022.svg) |
| 构成分解 | 37 | 堆叠柱状图（15）、百分比堆叠柱（10）、柱线组合图（9）、饼图（4） | [运算量占比与延迟占比](svg/ops_vs_latency_share_linked_bars__dfx2022.svg)、[延迟分解](svg/latency_breakdown_pie__dfx2022.svg) |
| 面积与资源 | 35 | 分组柱状图（15）、折线图（7）、柱线组合图（6）、堆叠柱状图（3） | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg) |
| 权衡与设计空间 | 33 | Pareto 前沿图（12）、散点图（7）、折线图（6）、分组柱状图（4） | [ADP 随 LUT 大小的变化](svg/adp_vs_lut_size_lines__kratos2024.svg)、[错误率与资源的 Pareto 前沿](svg/error_vs_luts_pareto_steps__polylut2023.svg) |
| 随参数的趋势 | 27 | 折线图（14）、柱线组合图（5）、分组柱状图（3）、堆叠柱状图（1） | [多 FPGA 可扩展性](svg/scalability_bars_step_ratios__dfx2022.svg)、[ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg) |
| 敏感性分析 | 22 | 折线图（14）、柱线组合图（5）、三维柱状图（1）、堆叠柱状图（1） | [位宽扫描：时间柱 + 周期数线](svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg)、[能效随 bank 数的变化](svg/efficiency_eight_lines_color_dash__accelcim2026.svg) |
| 精度与质量 | 20 | 折线图（8）、柱线组合图（5）、分组柱状图（3）、散点图（2） | [精度随层数的变化](svg/accuracy_vs_layers_annotated_lines__polylut2023.svg)、[面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg) |
| 算法过程 | 18 | 折线图（8）、分组柱状图（4）、散点图（3）、直方图（2） | [神经元输出的等高线图](svg/decision_surface_contours__polylut2023.svg)、[CAD 运行时间与电路规模](svg/runtime_scatter_trendline__koios2021.svg) |
| 物理实现与实测 | 13 | 版图与照片（9）、折线图（2）、表格（2）、Shmoo 图（1） | [FPGA 布局图与资源占用表](svg/fpga_layout_resource_table__dfx2022.svg)、[布线通道利用率分布对比](svg/channel_utilization_histogram_pair__doubleduty2025.svg) |
| 消融 | 11 | 分组柱状图（4）、三维柱状图（2）、柱线组合图（2）、简单柱状图（2） | [有无跳连的精度分布](svg/accuracy_boxplots_ablation__neuralut2024.svg)、[逐步优化的 DSP 用量与精度](svg/ablation_dsp_bars_accuracy_lines__hgpipe2024.svg) |
| 模型与工具验证 | 8 | 散点图（3）、分组柱状图（2）、折线图（2）、箱线图（1） | [加法器综合算法的验证](svg/cad_validation_sequential_bars__doubleduty2025.svg)、[模拟器验证](svg/simulator_validation_scatter__regate2025.svg) |
| 误差分析 | 4 | 折线图（4）、直方图（1） | [查找表误差曲线](svg/lut_error_curves_direct_labels__hgpipe2024.svg)、[多阈值阶梯函数逼近 tanh](svg/tanh_step_approximation__finngl2025.svg) |
| 运行时行为 | 3 | 时间线（2）、分组柱状图（1）、堆叠面积图（1）、柱线组合图（1） | [流水线各模块的实测时序](svg/pipeline_timing_trace__hgpipe2024.svg)、[片上网络延迟遥测](svg/latency_telemetry_stacked_area__radsim2022.svg) |


把它整理成一张可以照着选的对照表：

| 想说明的事 | 首选 | 什么时候换一种 | 看哪一节 |
|---|---|---|---|
| 我的设计比别人快 / 省多少 | 分组柱状图 | 数值跨几个数量级：改对数轴并在柱顶标数值；要比的是两个指标之间的取舍：改散点图或 Pareto 图 | 6.3 |
| 同时给出代价和收益（如加速比和精度） | 柱 + 线的双轴图 | 两个量单位相同或可以归一化：画成两个并排的面板更不容易读错 | 6.4 |
| 时间 / 面积 / 能耗花在哪里 | 堆叠柱状图；只看占比用 100% 堆叠柱 | 只有一组数据：一根 100% 横条或一个饼图；有层次关系：逐级展开的横条 | 6.5 |
| 某个量随参数怎么变 | 折线图 | 横轴只有两三个取值、或者是互不相干的类别：改柱状图 | 6.6 |
| 两个指标之间的取舍、设计空间里哪些点最好 | 散点图加 Pareto 前沿 | 想说明瓶颈在带宽还是在算力：Roofline 图 | 6.7 |
| 数据有波动，要给出范围或分布 | 箱线图、直方图、带范围带的折线 | 只关心“有百分之多少低于某个值”：累积分布图 | 6.8 |
| 两个参数同时变化 | 热力图 | 其中一个参数只有两三个取值：改成几条折线或小多图 | 6.9 |
| 每一项优化各贡献多少 | 每一步一根柱子，按叠加顺序排 | 同时看两个指标：对称的横向柱，或者柱 + 线 | 6.10 |
| 事情发生的先后和重叠 | 时间线 | — | 6.11 |
| 设计真的做出来了 | 版图、芯片照片配规格表、Shmoo 图 | — | 6.12 |

选图型时只需要回答两个问题：

1. **横轴是什么**：互不相干的类别（基准程序、设计方案）用柱，有顺序的数值（位宽、规模、时间）用线，两个都是指标用散点。
2. **读者要读出什么**：谁高谁低、各占多少、怎么变化、落在哪个范围。一张图只回答其中一个。

---

## 6.3 和别人比：分组柱状图

### 知识要点

- **基本结构**：横轴是基准程序或工作负载，每组里一根柱子代表一种设计，纵轴是指标。自己的设计一般排在每组最右。
- **归一化**：各个基准的绝对值相差很大时，把数值除以基线，基线恒为 1。这时在 1 的位置画一条横线，读者一眼看得出谁高于基线。
- **平均值放在最后一组**。加速比、归一化能耗这类**比值**的平均要用几何平均（图上写 GeoMean / geomean），算术平均会被个别很大的值带偏。
- **数值跨几个数量级时用对数轴**。对数轴上柱子的长度不再和数值成正比，所以要在柱顶把数值标出来。
- **个别柱子特别高**时有三种处理：改用对数轴；把纵轴断开（断轴）；把这根柱子在顶端截断，旁边写出真实数值。
- **纵轴不从 0 起要说明**。读者默认柱长正比于数值，从 0.5 起的柱状图会把 10% 的差别画成一倍。本层收的图里有近两成数值轴不从 0 起，其中做得好的会在图上画出 1.0 的参照线并标数值。
- **分组多于一层**时用两级横轴标签（如上面写位宽、下面写模型），大组之间用竖线或留空隔开。
- **黑白打印和色觉障碍**：只靠颜色区分系列的图，印成黑白就分不开了。办法是同时用纹理（斜线、网格、点），或者让各系列的明暗差得足够开。

### 图：最基本的形态

<p align="center"><a href="svg/speedup_bars_baseline_geomean__comefa2022.svg"><img src="svg/speedup_bars_baseline_geomean__comefa2022.svg" width="500" alt="各基准上的加速比（分组柱 + 基线 + 几何平均）"></a></p>

> **各基准上的加速比（分组柱 + 基线 + 几何平均）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 9 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：三种 BRAM 存内计算方案在七个基准上的加速比。纵轴 1 处画一条深蓝横线并写明 Baseline，哪些柱子高过基线一眼可见；最后一组 GeoMean 加了下划线，和单个基准区分开。左上角内嵌的渐变色条说明三种方案的实用性从低到高，这条色标在这篇论文的几张结果图里重复出现。  
> 图型：分组柱状图 · 用途：性能对比 · 绘图工具：CorelDRAW  
> 用色：<img src="palette/speedup_bars_baseline_geomean__comefa2022.svg" height="28" alt="palette">


**画法要点**

- **基线画成一条贯穿全图的横线**，并在轴旁写上 Baseline，而不是只靠刻度 1 让读者自己找。
- **GeoMean 那一组加下划线**，和前面单个基准区分开；也可以像后面几张图那样用竖线隔出单独一栏。
- 图例带框放在图内左上角的空白处，没有挡住任何一根柱子。

<p align="center"><a href="svg/speedup_log_bars_many_workloads__tailors2023.svg"><img src="svg/speedup_log_bars_many_workloads__tailors2023.svg" width="760" alt="22 个负载上的加速比（对数柱，Matplotlib 默认配色）"></a></p>

> **22 个负载上的加速比（对数柱，Matplotlib 默认配色）** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 7 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：两种分块策略相对基线 ExTensor-N 的加速比，横轴是 22 个稀疏矩阵负载，最后一组是几何平均。红色横虚线标出基线的位置（加速比 1）。蓝、橙是 Matplotlib 默认的前两种颜色，柱子不描边，是最典型的 Matplotlib 柱状图。  
> 图型：分组柱状图 · 用途：性能对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/speedup_log_bars_many_workloads__tailors2023.svg" height="28" alt="palette">


### 图：数值跨几个数量级

<p align="center"><a href="svg/latency_log_bars_value_labels__dfx2022.svg"><img src="svg/latency_log_bars_value_labels__dfx2022.svg" width="760" alt="与 GPU 的延迟对比（对数柱，逐柱标数值）"></a></p>

> **与 GPU 的延迟对比（对数柱，逐柱标数值）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 14 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：DFX 与 GPU 服务器在三种规模的 GPT-2 模型上的文本生成延迟。纵轴是对数刻度，所以每根柱顶都标了具体数值；横轴分两级，上一级是 [输入长度:输出长度]，下一级是模型和设备数。每个模型最后一组是平均值，平均加速比用红色粗体单独标出（3.20×、4.46×、5.58×）。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Excel  
> 用色：<img src="palette/latency_log_bars_value_labels__dfx2022.svg" height="28" alt="palette">


**画法要点**

- **对数轴 + 每根柱顶标数值**：柱子给出量级，数字给出精确值，两者都不能少。
- **只把要读者记住的数字做大做红**：三个平均加速比（3.20×、4.46×、5.58×）用红色粗体，其余数值都是小号黑字。
- 横轴两级标签加一条竖线，把 48 组柱子分成三个模型。通栏图才放得下这么多数据。

<p align="center"><a href="svg/gflops_log_bars__dfx2022.svg"><img src="svg/gflops_log_bars__dfx2022.svg" width="500" alt="GPU / TPU / FPGA 的 GFLOPS 对比（对数柱）"></a></p>

> **GPU / TPU / FPGA 的 GFLOPS 对比（对数柱）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 17 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：GPU、TPU 和单块 FPGA 在摘要阶段、生成阶段和总体上的 GFLOPS。对数纵轴配合柱顶数值：GPU 和 TPU 在摘要阶段很高、到生成阶段掉了一两个数量级，FPGA 三组基本持平。三个平台用绿、黄、红三色加黑色描边，是 Excel 的画法。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Excel  
> 用色：<img src="palette/gflops_log_bars__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/latency_grayscale_log_bars__matcha2022.svg"><img src="svg/latency_grayscale_log_bars__matcha2022.svg" width="500" alt="延迟对比（纯灰度对数柱）"></a></p>

> **延迟对比（纯灰度对数柱）** — Lei Jiang, Qian Lou, Nrushad Joshi, *MATCHA: A Fast and Energy-Efficient Accelerator for Fully Homomorphic Encryption over the Torus*, **DAC 2022**，原图 Fig. 9 · [arXiv:2202.08814](https://arxiv.org/abs/2202.08814) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：TFHE 门电路在 CPU、GPU、本文设计、已有 FPGA 和 ASIC 上的延迟，横轴是展开系数 m。全图只有黑、白和三档灰，靠明度区分五个系列；对数纵轴画了主、次两级横向网格线。字号很大，缩到很窄的栏宽里仍然看得清。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比  
> 用色：纯黑白灰


<p align="center"><a href="svg/memory_bars_gap_arrows__hida2024.svg"><img src="svg/memory_bars_gap_arrows__hida2024.svg" width="500" alt="存储占用对比（2 的幂刻度 + 差距箭头）"></a></p>

> **存储占用对比（2 的幂刻度 + 差距箭头）** — Hanchen Ye, Hyegang Jun, Deming Chen, *HIDA: A Hierarchical Dataflow Compiler for High-Level Synthesis*, **ASPLOS 2024**，原图 Fig. 9 · [arXiv:2311.03379](https://arxiv.org/abs/2311.03379) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：HIDA 与 ScaleHLS 生成的三个网络加速器的片上存储占用。纵轴按 2 的幂取刻度（8、32、128、512、2048），相当于对数轴。每组两根柱子之间画一条带端帽的竖直双向箭头，旁边写出差了多少倍（75.6×、41.5×、57.0×），这张图要说的话就在箭头上。  
> 图型：分组柱状图 · 用途：面积与资源, 与已有工作对比 · 绘图工具：Google 文档 / 幻灯片  
> 用色：颜色在图里内嵌的位图上，没有提取


### 图：系列多、分组多

<p align="center"><a href="svg/speedup_hatched_bars_two_level_axis__m4bram2023.svg"><img src="svg/speedup_hatched_bars_two_level_axis__m4bram2023.svg" width="760" alt="各模型各位宽的加速比（纹理柱 + 两级横轴）"></a></p>

> **各模型各位宽的加速比（纹理柱 + 两级横轴）** — Yuzong Chen, Jordan Dotzel, Mohamed S. Abdelfattah, *M4BRAM: Mixed-Precision Matrix-Matrix Multiplication in FPGA Block RAMs*, **FPT 2023**，原图 Fig. 10 · [arXiv:2311.02758](https://arxiv.org/abs/2311.02758) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：四种 BRAM 存内计算结构相对 Intel DLA 的加速比。每种结构一种“颜色 + 纹理”（绿斜线、黄横线、红网格、紫方格），黑白打印也分得开。横轴两级：下面是模型，上面是 2、4、8 位三种精度，模型之间用竖线隔开；最右单独一栏是几何平均，只有这一栏在柱顶写出倍数。注意纵轴从 0.5 起。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Inkscape  
> 用色：<img src="palette/speedup_hatched_bars_two_level_axis__m4bram2023.svg" height="28" alt="palette">


**画法要点**

- **每个系列一种“颜色 + 纹理”**，柱子内部留白、只画彩色的纹理线，整张图不显得重。
- **两级横轴**：位宽在上、模型名加粗在下，模型之间用通到底的竖线分隔。
- **平均值单独一栏**，栏名加下划线；只在这一栏的柱顶竖排写倍数，其余柱子不标，图面不乱。

<p align="center"><a href="svg/throughput_bars_five_systems__ouroboros2026.svg"><img src="svg/throughput_bars_five_systems__ouroboros2026.svg" width="760" alt="五个系统的归一化吞吐（淡色分组柱）"></a></p>

> **五个系统的归一化吞吐（淡色分组柱）** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 13 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：Ouroboros 与四个对比系统的吞吐，全部归一化到 DGX A100。五个系统用五种低饱和的浅色加黑色描边，自己的方法排在每组最右。横轴两级标签：上面竖排的是数据集或提示 / 解码长度，下面是模型名，模型之间用伸出轴外的短竖线分隔。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/throughput_bars_five_systems__ouroboros2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/edp_paired_color_bars__tasd2025.svg"><img src="svg/edp_paired_color_bars__tasd2025.svg" width="760" alt="归一化能量延迟积对比（配对配色 + 截断柱）"></a></p>

> **归一化能量延迟积对比（配对配色 + 截断柱）** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 12 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：六种加速器设计在四类负载上的能量延迟积，归一化到稠密基线 TC。颜色是成对的：黑和灰是两个基线，浅红 / 红、浅蓝 / 蓝各是同一种设计的 M4、M8 两个配置，一眼能看出谁和谁是一家。超出纵轴上限的柱子在顶端截断，上方用灰色粗体写出真实数值（5.9、6.0 等）。  
> 图型：分组柱状图 · 用途：能耗与能效, 性能对比, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/edp_paired_color_bars__tasd2025.svg" height="28" alt="palette">


**画法要点**

- **配对配色**：同一种设计的两个配置用同一色相的浅、深两档（浅红 / 红，浅蓝 / 蓝），基线用黑和灰。六个系列读起来像三组。
- **截断的柱子要写出真实值**，并且用和柱子不同的颜色（这里是灰色粗体），免得和别的标注混在一起。

<p align="center"><a href="svg/clipped_bars_brace_groups__gemini2024.svg"><img src="svg/clipped_bars_brace_groups__gemini2024.svg" width="500" alt="四种构建方案的能耗、延迟与成本（截断柱 + 花括号分组）"></a></p>

> **四种构建方案的能耗、延迟与成本（截断柱 + 花括号分组）** — Jingwei Cai et al., *Gemini: Mapping and Architecture Co-exploration for Large-scale DNN Chiplet Accelerators*, **HPCA 2024**，原图 Fig. 8 · [arXiv:2312.16436](https://arxiv.org/abs/2312.16436) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：128 TOPS 和 512 TOPS 两档加速器各用四种方式构建时的能耗、延迟、成本和三者乘积，归一化到各自的最优方案（棕色，恒为 1）。横轴下方用花括号把四组指标归到两档算力名下。太高的柱子被截断，旁边写出倍数（2.86×、8.40×）。纵轴从 0.5 起。  
> 图型：分组柱状图 · 用途：权衡与设计空间, 与已有工作对比 · 绘图工具：PowerPoint  
> 用色：<img src="palette/clipped_bars_brace_groups__gemini2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/energy_efficiency_color_hatch_log_panels__regate2025.svg"><img src="svg/energy_efficiency_color_hatch_log_panels__regate2025.svg" width="760" alt="各代 NPU 的能效（颜色与纹理双重编码，对数面板）"></a></p>

> **各代 NPU 的能效（颜色与纹理双重编码，对数面板）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 2 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：四代 NPU（A 到 D）在五类机器学习负载上的能耗。五个面板各有自己的对数纵轴和单位。四代芯片用“颜色 + 纹理”双重区分：灰色实心、蓝色横线、浅青斜线、深蓝反斜线，这篇论文后面的图都沿用这一套。没有图例，A、B、C、D 直接写在每组柱子下面。  
> 图型：分组柱状图 · 用途：负载特征与动机, 能耗与能效 · 绘图工具：Matplotlib  
> 用色：<img src="palette/energy_efficiency_color_hatch_log_panels__regate2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/utilization_bars_value_labels__regate2025.svg"><img src="svg/utilization_bars_value_labels__regate2025.svg" width="500" alt="脉动阵列的时间利用率（柱顶标数值）"></a></p>

> **脉动阵列的时间利用率（柱顶标数值）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 4 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：脉动阵列的时间利用率（有多少比例的周期在工作），四类负载各一个面板，共用纵轴。柱顶标整数百分比，是 0 也照样标出来，读者不会把“没有柱子”误当成漏画。A 到 D 的颜色和纹理与上一张图完全一致。  
> 图型：分组柱状图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/utilization_bars_value_labels__regate2025.svg" height="28" alt="palette">


### 图：小多图和分面

<p align="center"><a href="svg/alm_vs_precision_small_multiples__kratos2024.svg"><img src="svg/alm_vs_precision_small_multiples__kratos2024.svg" width="500" alt="ALM 用量随位宽和稀疏度的变化（2×4 小多图）"></a></p>

> **ALM 用量随位宽和稀疏度的变化（2×4 小多图）** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 6 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：八种电路的 ALM 用量随位宽（8、4、2、1 位）和稀疏度（0、0.5、0.9）的变化，归一化到各自 8 位、不稀疏的情形。2×4 个小面板共用顶部的一个图例和同样的纵轴范围，电路名用粗体写在每个面板下面。三种稀疏度用淡蓝、淡红、淡绿。  
> 图型：分组柱状图 · 用途：面积与资源, 随参数的趋势 · 绘图工具：Inkscape  
> 用色：<img src="palette/alm_vs_precision_small_multiples__kratos2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/speedup_facet_bars__flexagon2023.svg"><img src="svg/speedup_facet_bars__flexagon2023.svg" width="500" alt="八个模型上的加速比（分面柱状图）"></a></p>

> **八个模型上的加速比（分面柱状图）** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 12 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：Flexagon 与 CPU 及三种固定数据流加速器在八个 DNN 模型上的加速比（以 SIGMA-like 为 1）。这是 ggplot2 的分面画法：每个模型一个小格，格顶写模型名，最后一格是几何平均；没有图例，系列名直接竖排写在每根柱子下面。纵轴是平方根刻度，刻度下疏上密，既能画下一百多倍的 MB，也不会把其他模型压扁。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：cairo  
> 用色：<img src="palette/speedup_facet_bars__flexagon2023.svg" height="28" alt="palette">


**画法要点**

- **分面**：每个模型一个小格，共用纵轴，只在最左边画刻度。比起把 9 组柱子挤在一根横轴上，每格都有自己的标题，不需要两级标签。
- **不画图例**：四根柱子是什么，直接竖排写在柱子下面。
- **平方根刻度**介于线性和对数之间：小的值不会被压成一条线，大的值也画得下。刻度线间距上密下疏，是认出它的标志。

<p align="center"><a href="svg/area_delay_adp_three_panels__doubleduty2025.svg"><img src="svg/area_delay_adp_three_panels__doubleduty2025.svg" width="500" alt="两种逻辑块结构的面积、延迟与 ADP（三面板）"></a></p>

> **两种逻辑块结构的面积、延迟与 ADP（三面板）** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 7 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：DD5 和 DD6 两种逻辑块结构在三套基准上的面积、关键路径延迟和面积延迟积，各占一个面板，共用顶部的图例。数值归一化到基线结构，1.0 处画虚线，柱顶竖排写 0.78× 这样的倍数。纵轴从 0.5 起，把 10% 量级的差别放大了，读的时候要留意。  
> 图型：分组柱状图 · 用途：面积与资源, 权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/area_delay_adp_three_panels__doubleduty2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/speedup_hatched_errorbar_panels__topkspmv2021.svg"><img src="svg/speedup_hatched_errorbar_panels__topkspmv2021.svg" width="500" alt="FPGA 与 GPU 相对 CPU 的加速比（纹理柱 + 误差线）"></a></p>

> **FPGA 与 GPU 相对 CPU 的加速比（纹理柱 + 误差线）** — Alberto Parravicini et al., *Scaling up HBM Efficiency of Top-K SpMV for Approximate Embedding Similarity on FPGAs*, **DAC 2021**，原图 Fig. 5 · [arXiv:2103.04808](https://arxiv.org/abs/2103.04808) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：Top-K SpMV 在四组数据上相对 CPU 的加速比。GPU 的柱子分两段（下段含排序的 Top-K SpMV，上段只算 SpMV），FPGA 用由深到浅的绿色加斜线纹理区分四种数值格式。柱顶竖排写倍数并带误差线；纵轴刻度直接写成 1x、36x、71x；每个面板下方用橙色字给出 CPU 基线的绝对时间，读者能把倍数还原成毫秒。  
> 图型：分组柱状图, 堆叠柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/speedup_hatched_errorbar_panels__topkspmv2021.svg" height="28" alt="palette">


**画法要点**

- **纵轴刻度直接写成倍数**（1x、36x、71x），省掉“Speedup”这个轴标题。
- **倍数是相对量，就把绝对量也给出来**：每个面板下面写一行 CPU 基线的绝对时间，数值用橙色。
- 同一个平台用同一个色相（GPU 黄橙、FPGA 绿），平台内部的不同配置用深浅和纹理区分。图例很长，放在所有面板的下方。

### 图：把差距直接写在图上

<p align="center"><a href="svg/compression_ratio_bars_gap_labels__sst2025.svg"><img src="svg/compression_ratio_bars_gap_labels__sst2025.svg" width="500" alt="压缩率对比（柱间标差距 + 竖线分区）"></a></p>

> **压缩率对比（柱间标差距 + 竖线分区）** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 9b · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：SST 硬核与 AIE-ML 在三种稀疏度下的压缩率。每一对柱子之间画一个竖直的双向小箭头，旁边用粗体写出差距（0%、20%、8.4% 等），读者不用自己做减法。竖虚线把图分成 int8 和 bfloat16 两个区，区名写在顶部带箭头的横线上。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/compression_ratio_bars_gap_labels__sst2025.svg" height="28" alt="palette">


### 图：让颜色带上含义

<p align="center"><a href="svg/cad_validation_sequential_bars__doubleduty2025.svg"><img src="svg/cad_validation_sequential_bars__doubleduty2025.svg" width="500" alt="加法器综合算法的验证（同色深浅 + 灰色参照）"></a></p>

> **加法器综合算法的验证（同色深浅 + 灰色参照）** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 5 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：改进后的三种加法器综合算法（Cascade、Wallace、Dadda）与基线 VTR 的对比，四组指标都归一化到基线。四个 VTR 方案用同一种蓝色由浅到深，商用工具 Quartus 的结果用灰色，表示它是外部参照而不是同一序列里的一员。每根柱顶标数值，1.0 处一条虚线。  
> 图型：分组柱状图 · 用途：模型与工具验证, 面积与资源 · 绘图工具：Matplotlib  
> 用色：<img src="palette/cad_validation_sequential_bars__doubleduty2025.svg" height="28" alt="palette">


**画法要点**

- **同一家族的方案用同一色相由浅到深**，外来的参照（这里是商用工具）用灰色。颜色本身就说明了“这四个是一组，那个是另一回事”。
- 柱顶的数值字号很小，但因为是矢量图，放大看得清；1.0 处的虚线帮读者判断高低。

<p align="center"><a href="svg/arch_density_sequential_bars__koios2021.svg"><img src="svg/arch_density_sequential_bars__koios2021.svg" width="500" alt="硬核列密度对频率和线长的影响（有序类别用同色深浅）"></a></p>

> **硬核列密度对频率和线长的影响（有序类别用同色深浅）** — Aman Arora et al., *Koios: A Deep Learning Benchmark Suite for FPGA Architecture and CAD Research*, **FPL 2021**，原图 Fig. 5 · [arXiv:2106.07087](https://arxiv.org/abs/2106.07087) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：把 FPGA 上的 DSP 和 BRAM 列排得更密，对两套基准的频率和总线长有什么影响。Baseline、Denser、Densest 是有顺序的三档，所以用同一种蓝色由浅到深，而不是三种不相干的颜色。两个面板的标题写在各自上方，数值归一化到基线。  
> 图型：分组柱状图 · 用途：权衡与设计空间 · 绘图工具：cairo  
> 用色：<img src="palette/arch_density_sequential_bars__koios2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/relative_performance_paired_shades__mempool2021.svg"><img src="svg/relative_performance_paired_shades__mempool2021.svg" width="500" alt="各互连拓扑的相对性能（深浅配对色）"></a></p>

> **各互连拓扑的相对性能（深浅配对色）** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 7 · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：三个基准程序在各种互连拓扑上的性能，归一化到基线拓扑 Top_X。每种拓扑一个色相，浅色是原始版本，深色是加了地址重排逻辑（下标 S）的版本，深浅成对；1.0 处一条点线。pgfplots 绘制，字体与论文正文一致，图例带框放在图下方。  
> 图型：分组柱状图 · 用途：性能对比 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/relative_performance_paired_shades__mempool2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/per_layer_energy_annotated_bars__s2ta2022.svg"><img src="svg/per_layer_energy_annotated_bars__s2ta2022.svg" width="500" alt="AlexNet 逐层能耗对比（图内红字说明原因）"></a></p>

> **AlexNet 逐层能耗对比（图内红字说明原因）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 12 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：AlexNet 五个卷积层和总计的每次推理能耗，五种加速器对比，图例里连工艺节点一起写出。两段红色粗体文字配黑色箭头，直接在图上说明原因：稠密的层上额外开销反而抬高了能耗，稀疏度高的层才省电。Office 主题色，柱子不描边。  
> 图型：分组柱状图 · 用途：能耗与能效, 与已有工作对比 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/per_layer_energy_annotated_bars__s2ta2022.svg" height="28" alt="palette">


### 图：几种绘图工具的默认样子

同样是两三个系列的分组柱状图，不同工具不改设置画出来的样子很好认。上面的 [tailors 那张](svg/speedup_log_bars_many_workloads__tailors2023.svg) 是 Matplotlib 的默认配色，[DFX 的两张](svg/gflops_log_bars__dfx2022.svg) 是 Excel；下面依次是 seaborn、Google 表格、MATLAB 和 pgfplots。

<p align="center"><a href="svg/speedup_seaborn_bars__salo2022.svg"><img src="svg/speedup_seaborn_bars__salo2022.svg" width="500" alt="相对 CPU / GPU 的加速比（seaborn 默认风格）"></a></p>

> **相对 CPU / GPU 的加速比（seaborn 默认风格）** — Guan Shen et al., *SALO: An Efficient Spatial Accelerator Enabling Hybrid Sparse Attention Mechanisms for Long Sequences*, **DAC 2022**，原图 Fig. 7a · [arXiv:2206.14550](https://arxiv.org/abs/2206.14550) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：SALO 相对 CPU（红）和 GPU（蓝）的加速比，三种注意力负载加一组平均值。灰色背景、白色网格线、不描边的柱子，是 seaborn 默认主题的样子。图例画在同一张图的另一个子图里，这个子图自己没有。  
> 图型：分组柱状图 · 用途：性能对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/speedup_seaborn_bars__salo2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/energy_efficiency_sheets_style_bars__streamtensor2025.svg"><img src="svg/energy_efficiency_sheets_style_bars__streamtensor2025.svg" width="500" alt="与 GPU 的能效对比（Google 表格默认风格）"></a></p>

> **与 GPU 的能效对比（Google 表格默认风格）** — Hanchen Ye, Deming Chen, *StreamTensor: Make Tensors Stream in Dataflow Accelerators for LLMs*, **MICRO 2025**，原图 Fig. 9a · [arXiv:2509.13694](https://arxiv.org/abs/2509.13694) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：StreamTensor 与 A100 GPU 在 Qwen 模型上的能效（tokens/J），横轴是 [输入长度:输出长度]。蓝、红两色的细柱，只有浅灰色的水平网格线、没有外框，是 Google 表格的默认图表样式。  
> 图型：分组柱状图 · 用途：能耗与能效, 与已有工作对比  
> 用色：<img src="palette/energy_efficiency_sheets_style_bars__streamtensor2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/latency_matlab_bars__vitprune2024.svg"><img src="svg/latency_matlab_bars__vitprune2024.svg" width="500" alt="CPU / GPU / FPGA 的延迟对比（MATLAB 默认配色）"></a></p>

> **CPU / GPU / FPGA 的延迟对比（MATLAB 默认配色）** — Dhruv Parikh et al., *Accelerating ViT Inference on FPGA through Static and Dynamic Pruning*, **FCCM 2024**，原图 Fig. 9 · [arXiv:2403.14047](https://arxiv.org/abs/2403.14047) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同一组剪枝后的 ViT 模型在 CPU、GPU 和本文 FPGA 加速器上的延迟。蓝、橙、黄是 MATLAB 默认的前三种颜色，黑色细描边，图例带黑框放在图内右上。横轴每个刻度是一组剪枝参数，用数学斜体写出并整体倾斜。  
> 图型：分组柱状图 · 用途：性能对比, 与已有工作对比 · 绘图工具：其他  
> 用色：<img src="palette/latency_matlab_bars__vitprune2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/packing_density_horizontal_bars__sommer2022.svg"><img src="svg/packing_density_horizontal_bars__sommer2022.svg" width="500" alt="各打包方案的打包密度（横向条形图）"></a></p>

> **各打包方案的打包密度（横向条形图）** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 9 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：几种 DSP 打包方案的打包密度 ρ。横向条形图，方案名直接写在纵轴上，所以不需要图例；条的末端用同色的字写出数值。全图只有一种颜色，是 pgfplots 默认的浅蓝紫色。注意横轴不是从 0 起的。  
> 图型：简单柱状图 · 用途：面积与资源, 与已有工作对比 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/packing_density_horizontal_bars__sommer2022.svg" height="28" alt="palette">


### 图：三维柱状图（对照）

<p align="center"><a href="svg/ablation_3d_bars__hida2024.svg"><img src="svg/ablation_3d_bars__hida2024.svg" width="420" alt="并行因子与分块大小的消融（三维柱状图）"></a></p>

> **并行因子与分块大小的消融（三维柱状图）** — Hanchen Ye, Hyegang Jun, Deming Chen, *HIDA: A Hierarchical Dataflow Compiler for High-Level Synthesis*, **ASPLOS 2024**，原图 Fig. 10 · [arXiv:2311.03379](https://arxiv.org/abs/2311.03379) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：并行因子和分块大小两个参数同时变化时的 DSP 用量、存储占用和吞吐，各画成一张三维柱状图。这 51 篇论文里只有这一篇用了三维柱：后排的柱子会被前排挡住，高度也不容易对准刻度读数。收录它是为了和 6.8 节的热力图对照。  
> 图型：三维柱状图 · 用途：消融, 敏感性分析 · 绘图工具：Google 文档 / 幻灯片  
> 用色：颜色在图里内嵌的位图上，没有提取


---

## 6.4 柱 + 线：一张图说两件事

### 知识要点

- **什么时候用**：两个量必须对照着看，单位又不一样。最常见的三种搭配：
  - 绝对值（柱）+ 倍数（线）：各花了多少时间，快了几倍。
  - 收益（柱）+ 代价（线）：加速比和精度，面积和精度。
  - 构成（堆叠柱）+ 总体效果（线）：能耗花在哪里，整体快了多少。
- **最大的风险是读者不知道哪组数据对哪根轴**。这些论文里见到的解决办法：
  - 把右轴的轴线、刻度和标题染成和对应系列一样的颜色。
  - 在图例文字里直接写 (Left axis)、(Right axis)。
  - 把两个图例分开，各自放在靠近对应纵轴的一侧。
- 双轴图里两根轴的刻度范围是各自定的，**两组数据的交点、谁在谁上面没有任何含义**，不要引导读者去比。
- 线上的点不多时，把数值直接标在点旁边，读者就不必去对右轴。

### 图：绝对值 + 倍数

<p align="center"><a href="svg/latency_bars_speedup_line__sparsetrain2020.svg"><img src="svg/latency_bars_speedup_line__sparsetrain2020.svg" width="500" alt="训练延迟与加速比（柱 + 线）"></a></p>

> **训练延迟与加速比（柱 + 线）** — Pengcheng Dai et al., *SparseTrain: Exploiting Dataflow Sparsity for Efficient Convolutional Neural Networks Training*, **DAC 2020**，原图 Fig. 8 · [arXiv:2007.13595](https://arxiv.org/abs/2007.13595) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：基线和 SparseTrain 的单样本训练延迟（橙、蓝柱，左轴）以及两者之比（黑色折线，右轴）。绝对值和倍数放在同一张图里：柱子告诉你各花了多少毫秒，折线告诉你快了几倍。图例横排在图上方，最后一组是几何平均。  
> 图型：柱线组合图 · 用途：性能对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/latency_bars_speedup_line__sparsetrain2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg"><img src="svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg" width="500" alt="位宽扫描：时间柱 + 周期数线（图例在图外）"></a></p>

> **位宽扫描：时间柱 + 周期数线（图例在图外）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 12 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：Reduction 基准的位宽从 4 位扫到 20 位：柱子是执行时间（右轴，微秒），折线是周期数（左轴）。系列有六个，图例在图里放不下，就整个挪到图外右侧，下面再放那条实用性色标。  
> 图型：柱线组合图 · 用途：敏感性分析, 性能对比 · 绘图工具：CorelDRAW  
> 用色：<img src="palette/precision_sweep_bars_lines_outside_legend__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/energy_bars_speedup_line_takeaway__s2ta2022.svg"><img src="svg/energy_bars_speedup_line_takeaway__s2ta2022.svg" width="500" alt="能耗与加速比随稀疏度的变化（结论写在图里）"></a></p>

> **能耗与加速比随稀疏度的变化（结论写在图里）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 9a · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：零值门控的脉动阵列在不同权重稀疏度下的能耗（深蓝、浅蓝柱分别是 50% 和 80% 激活稀疏度，左轴）和加速比（红色折线，右轴）。图里用红色粗体写出结论“能耗随稀疏度下降得很慢，没有加速”，黑箭头顺着柱顶的走势画。同一张大图的其他子图画其他方案，各换一种色相。  
> 图型：柱线组合图 · 用途：能耗与能效, 性能对比, 随参数的趋势 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/energy_bars_speedup_line_takeaway__s2ta2022.svg" height="28" alt="palette">


**画法要点**

- **把结论写在图里**：红色粗体的一句话加一个顺着趋势的箭头。读者扫一眼就知道这张图要说什么，不用自己归纳。
- 折线的每个点上标数值（都是 1），所以右轴基本不用看。
- 同一系列的两个条件（50% 和 80% 稀疏度）用同一色相的深浅两档。

<p align="center"><a href="svg/energy_stack_speedup_line__s2ta2022.svg"><img src="svg/energy_stack_speedup_line__s2ta2022.svg" width="500" alt="各方案的能耗构成与加速比（堆叠柱 + 线）"></a></p>

> **各方案的能耗构成与加速比（堆叠柱 + 线）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 10 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：六种脉动阵列变体处理同一层卷积时的能耗构成（五段堆叠柱，左轴）和加速比（红色菱形折线，右轴，每个点标数值），能耗归一化到 SA-ZVCG。柱子说明能耗花在哪里（缓冲占了大头），折线说明快了多少，合起来才看得出哪个方案既快又省。  
> 图型：柱线组合图, 堆叠柱状图 · 用途：构成分解, 能耗与能效, 性能对比 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/energy_stack_speedup_line__s2ta2022.svg" height="28" alt="palette">


### 图：收益 + 代价

<p align="center"><a href="svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg"><img src="svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg" width="500" alt="面积延迟积与精度对比（柱 + 线，本文方法着色）"></a></p>

> **面积延迟积与精度对比（柱 + 线，本文方法着色）** — Alireza Khataei, Kia Bazargan, *TreeLUT: An Efficient Alternative to Deep Neural Networks for Inference Acceleration Using Gradient Boosted Decision Trees*, **FPGA 2025**，原图 Fig. 8a · [arXiv:2501.01511](https://arxiv.org/abs/2501.01511) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：TreeLUT 与已有 LUT 网络方法在 MNIST 上的对比：柱子是面积 × 延迟（左轴，对数），折线是精度（右轴）。自己的两个设计用蓝色柱，横轴标签加粗，其他方法一律灰色，不用找就知道该看哪两根。两个图例分别放在左上和右上，各自靠近对应的纵轴。  
> 图型：柱线组合图 · 用途：精度与质量, 面积与资源, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/adp_bars_accuracy_line_highlight_ours__treelut2025.svg" height="28" alt="palette">


**画法要点**

- **只给自己的设计上色**：两根蓝柱，其余七根全是灰色；横轴上自己的名字加粗。这是“突出重点”最省事的做法。
- 柱和线各有一个图例，分别放在左上和右上，正好各自挨着对应的纵轴。
- 左轴是对数（标题里写明 Log Scale），右轴是线性的百分比。

<p align="center"><a href="svg/speedup_bars_accuracy_line_threshold__m4bram2023.svg"><img src="svg/speedup_bars_accuracy_line_threshold__m4bram2023.svg" width="760" alt="加速比与精度（纹理柱 + 精度线 + 门槛线）"></a></p>

> **加速比与精度（纹理柱 + 精度线 + 门槛线）** — Yuzong Chen, Jordan Dotzel, Mohamed S. Abdelfattah, *M4BRAM: Mixed-Precision Matrix-Matrix Multiplication in FPGA Block RAMs*, **FPT 2023**，原图 Fig. 9 · [arXiv:2311.02758](https://arxiv.org/abs/2311.02758) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：激活位宽从 8 位降到 4 位时，三种配置的加速比（纹理柱，左轴）和模型精度（绿色折线，右轴）。黑色点划线标出“精度损失不超过 0.5%”的门槛，并用粗体写出对应的精度值；折线掉到这条线以下的位宽就不能用了。三个模型各一个面板，共用顶部图例。  
> 图型：柱线组合图 · 用途：性能对比, 精度与质量 · 绘图工具：Inkscape  
> 用色：<img src="palette/speedup_bars_accuracy_line_threshold__m4bram2023.svg" height="28" alt="palette">


**画法要点**

- **门槛画成一条线**：黑色点划线表示可以接受的最低精度，并把这个精度值用粗体写在线上。精度折线一旦掉到线下，那一组柱子再高也不能用。
- 三个面板共用顶部一个横排的图例；柱的图例和线的图例合在同一行。
- 柱子用纹理、折线用实心圆点，两类图形不会混。

<p align="center"><a href="svg/speedup_bars_ops_line_colored_axis__nmsparse2022.svg"><img src="svg/speedup_bars_ops_line_colored_axis__nmsparse2022.svg" width="500" alt="加速比与运算量（柱 + 虚线，右轴染色）"></a></p>

> **加速比与运算量（柱 + 虚线，右轴染色）** — Chao Fang, Aojun Zhou, Zhongfeng Wang, *An Algorithm-Hardware Co-Optimized Framework for Accelerating N:M Sparse Transformers*, **IEEE TVLSI 2022**，原图 Fig. 16 · [arXiv:2208.06118](https://arxiv.org/abs/2208.06118) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：四种配置的归一化加速比（柱，左轴）和归一化乘加运算量（紫色虚线大圆点，右轴）。右轴的轴线、刻度和标题都染成和折线一样的紫色，一看就知道哪根轴对应哪组数据。加速比的数值写在柱子底部内侧，运算量的百分比写在点旁。  
> 图型：柱线组合图 · 用途：性能对比, 构成分解 · 绘图工具：Matplotlib  
> 用色：<img src="palette/speedup_bars_ops_line_colored_axis__nmsparse2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/area_bars_accuracy_boxplots__neuralutassemble2025.svg"><img src="svg/area_bars_accuracy_boxplots__neuralutassemble2025.svg" width="760" alt="面积与精度的消融（柱 + 箱线图，双轴染色）"></a></p>

> **面积与精度的消融（柱 + 箱线图，双轴染色）** — Marta Andronic, George A. Constantinides, *NeuraLUT-Assemble: Hardware-aware Assembling of Sub-Neural Networks for Efficient LUT Inference*, **arXiv 2025（正式发表处未核实）**，原图 Fig. 5 · [arXiv:2504.00592](https://arxiv.org/abs/2504.00592) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：三组消融（完整模型、去掉学习到的映射、去掉树级跳连）下三种结构的面积（绿柱，左轴）和多次训练的测试精度分布（红色箱线图，右轴）。左轴的刻度和标题是绿色，右轴是红色，各自与图形同色。三组之间用竖虚线分开，组名写在圆角框里。  
> 图型：柱线组合图, 箱线图 · 用途：消融, 面积与资源, 精度与质量 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/area_bars_accuracy_boxplots__neuralutassemble2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/accuracy_luts_dual_axis_points__reducedlut2025.svg"><img src="svg/accuracy_luts_dual_axis_points__reducedlut2025.svg" width="420" alt="精度与 LUT 数随压缩力度的变化（双轴点图 + 基线）"></a></p>

> **精度与 LUT 数随压缩力度的变化（双轴点图 + 基线）** — Oliver Cassidy et al., *ReducedLUT: Table Decomposition with "Don't Care" Conditions*, **FPGA 2025**，原图 Fig. 3 · [arXiv:2412.18579](https://arxiv.org/abs/2412.18579) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：压缩力度（exiguity）从小到大时，测试精度（蓝点，左轴）和物理 LUT 数（红色菱形，右轴）的变化，三个模型自上而下各一个面板。未压缩的基线画成两条点线，并用和数据点同色的字写明“基线精度”和“基线 LUT 数”的数值。  
> 图型：散点图 · 用途：权衡与设计空间, 精度与质量, 面积与资源 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/accuracy_luts_dual_axis_points__reducedlut2025.svg" height="28" alt="palette">


### 图：两根轴都染上颜色

<p align="center"><a href="svg/dual_axis_lines_colored_axes__ouroboros2026.svg"><img src="svg/dual_axis_lines_colored_axes__ouroboros2026.svg" width="500" alt="吞吐与能耗随阈值的变化（双轴折线，轴与线同色）"></a></p>

> **吞吐与能耗随阈值的变化（双轴折线，轴与线同色）** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 17 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：KV 缓存阈值对吞吐（蓝，左轴）和能耗（豆沙色，右轴）的影响，实线是 LLaMA，虚线是 T5。左、右两根纵轴连同刻度分别染成蓝色和豆沙色，和对应的折线同色。线很粗、标记很大，图缩得很小也能看清。  
> 图型：折线图 · 用途：敏感性分析 · 绘图工具：Inkscape  
> 用色：<img src="palette/dual_axis_lines_colored_axes__ouroboros2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/dual_axis_bars_colored_axes__mixedprec2022.svg"><img src="svg/dual_axis_bars_colored_axes__mixedprec2022.svg" width="500" alt="两种归一化能效（双轴柱状图，轴与柱同色）"></a></p>

> **两种归一化能效（双轴柱状图，轴与柱同色）** — Cecilia Latotzke, Tim Ciesielski, Tobias Gemmeke, *Design of High-Throughput Mixed-Precision CNN Accelerators on FPGA*, **FPL 2022**，原图 Fig. 7 · [arXiv:2208.04854](https://arxiv.org/abs/2208.04854) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：不同操作数切片宽度下的两种归一化能耗：蓝柱读左轴（每比特能耗），橙柱读右轴（每次运算能耗）。两根纵轴的刻度和标题分别染成蓝色和橙色，所以不需要图例。组名（DSP、8x8、8x4 等）写在图内的方框里，粗黑线把 DSP 和 LUT 两类实现隔开。蓝、橙是 MATLAB 的默认配色。  
> 图型：分组柱状图 · 用途：能耗与能效 · 绘图工具：其他  
> 用色：<img src="palette/dual_axis_bars_colored_axes__mixedprec2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/accuracy_speedup_dual_axis_lines__tasd2025.svg"><img src="svg/accuracy_speedup_dual_axis_lines__tasd2025.svg" width="500" alt="精度与性能提升（双轴折线，图例注明左右轴）"></a></p>

> **精度与性能提升（双轴折线，图例注明左右轴）** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 16 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：在 GPU 上对越来越多的层使用 TASD 时，精度（灰线，左轴）和性能提升（紫线，右轴）的变化。图例文字里直接注明 (Left axis) 和 (Right axis)，不靠颜色去对应纵轴。红色横线是“保持原精度 99%”的门槛，灰线降到红线以下就不可接受。  
> 图型：折线图 · 用途：权衡与设计空间, 精度与质量, 性能对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/accuracy_speedup_dual_axis_lines__tasd2025.svg" height="28" alt="palette">


### 图：其他组合

<p align="center"><a href="svg/transfer_time_bars_bandwidth_markers__terapool2026.svg"><img src="svg/transfer_time_bars_bandwidth_markers__terapool2026.svg" width="500" alt="数据传输时间与带宽利用率（柱 + 带误差线的标记）"></a></p>

> **数据传输时间与带宽利用率（柱 + 带误差线的标记）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 9 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：六种时钟频率与 HBM 速率组合下，读写 4 MiB 数据的传输时间（绿、蓝柱，左轴）和 HBM 带宽利用率（红色菱形，右轴）。菱形旁用红字写出对应的带宽（443 GB/s、896 GB/s 等）。横轴标签是三行的配置说明，竖排。字体是 LaTeX 的衬线体，和论文正文一致。  
> 图型：柱线组合图 · 用途：性能对比 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/transfer_time_bars_bandwidth_markers__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/instruction_energy_stack_edp_markers__terapool2026.svg"><img src="svg/instruction_energy_stack_edp_markers__terapool2026.svg" width="760" alt="逐指令能耗分解与 EDP（堆叠柱 + 菱形标记）"></a></p>

> **逐指令能耗分解与 EDP（堆叠柱 + 菱形标记）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 13 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：16 种指令在三种集群配置（A、B、C）下的每核能耗，按八类部件堆叠（左轴）；红色菱形是能量延迟积（右轴）。点划竖线把指令隔开，A、B、C 写在柱子底部，右侧另有一个小图例说明它们各是哪种配置。同一部件优化前后用同一色相的深浅两档。  
> 图型：柱线组合图, 堆叠柱状图 · 用途：构成分解, 能耗与能效 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/instruction_energy_stack_edp_markers__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/adder_delay_lines_area_power_bars__bramac2023.svg"><img src="svg/adder_delay_lines_area_power_bars__bramac2023.svg" width="500" alt="三种加法器的延迟、面积与功耗（折线 + 双轴纹理柱）"></a></p>

> **三种加法器的延迟、面积与功耗（折线 + 双轴纹理柱）** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 7 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：三种加法器（行波进位、进位旁路、超前进位）的对比。(a) 延迟随位宽变化的折线，三条线各用一种颜色和标记。(b) 32 位时的面积和功耗：两组柱子各用一根纵轴（左面积、右功耗），用绿色斜线和蓝色反斜线两种纹理区分。轴标题加粗，子图编号写在下方。  
> 图型：折线图, 分组柱状图 · 用途：面积与资源, 性能对比 · 绘图工具：Inkscape  
> 用色：<img src="palette/adder_delay_lines_area_power_bars__bramac2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/throughput_line_over_cost_bars__sparta2027.svg"><img src="svg/throughput_line_over_cost_bars__sparta2027.svg" width="500" alt="参数敏感性：吞吐折线 + 灰色代价柱"></a></p>

> **参数敏感性：吞吐折线 + 灰色代价柱** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 19 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：两个硬件参数的敏感性分析。主角是蓝色折线（吞吐），背景里的浅灰柱是这个参数取值对应的代价（寄存器容量、逻辑面积），数值直接写在柱上，不另设纵轴。(a) 里浅蓝色的带是第 5 到第 95 百分位的范围。面板标题写成“(a) Conflict-FIFO depth”，把子图编号和内容合在一起。  
> 图型：柱线组合图 · 用途：敏感性分析, 权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/throughput_line_over_cost_bars__sparta2027.svg" height="28" alt="palette">


**画法要点**

- **主次分明**：要读者看的吞吐是深蓝色粗线加大号空心标记；代价只是背景里的浅灰柱，数值用灰色小字写在柱上。
- **不设第二根轴**：灰柱的高度只表示相对大小，具体数值看柱上的数字，右上角一行灰字说明这些数字是什么。
- 范围用同色的浅色带表示，图例里写明是 P5–P95。

<p align="center"><a href="svg/energy_stack_lines_regime_marks__ouroboros2026.svg"><img src="svg/energy_stack_lines_regime_marks__ouroboros2026.svg" width="500" alt="能耗随模型规模的增长（堆叠柱 + 折线 + 区间标注）"></a></p>

> **能耗随模型规模的增长（堆叠柱 + 折线 + 区间标注）** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 1 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：模型从 70 亿参数涨到 1300 亿参数时的推理能耗。横轴按参数量的真实数值摆放，所以柱子不等距。黑线是总能耗、红线是其中的计算能耗，两条线之间越拉越开的部分就是存储和通信的开销；堆叠柱给出四种成分。竖虚线和竖排灰字标出需要 1、2、4、8 块 A100 的区间。  
> 图型：柱线组合图, 堆叠柱状图 · 用途：负载特征与动机, 能耗与能效, 构成分解 · 绘图工具：Matplotlib  
> 用色：<img src="palette/energy_stack_lines_regime_marks__ouroboros2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/storage_bars_traffic_share__sparta2027.svg"><img src="svg/storage_bars_traffic_share__sparta2027.svg" width="500" alt="模型存储量与访存占比（柱 + 标记；100% 堆叠柱）"></a></p>

> **模型存储量与访存占比（柱 + 标记；100% 堆叠柱）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 1 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 六个模型在 INT8、INT4 和三值三种量化下的权重存储量（灰、浅蓝、深蓝柱，左轴），棕色菱形是三值模型保留的能力水平（右轴），点线是 100%。(b) 每生成一个 token 的访存量里，权重和 KV 缓存各占多少（100% 堆叠柱），50% 处一条点线。灰色加两档蓝，用色很克制；面板标题直接写内容。  
> 图型：柱线组合图, 百分比堆叠柱 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/storage_bars_traffic_share__sparta2027.svg" height="28" alt="palette">


---

## 6.5 拆开看：构成与分解

### 知识要点

- **堆叠柱状图**：每根柱子的总高是总量，各段是组成部分。适合同时比较总量和构成。只有最下面一段和总高容易比，中间各段因为起点不齐，只能看个大概。
- **100% 堆叠柱**：每根柱子都拉到一样高，只比较占比。适合总量相差很大、或者总量本身不重要的时候。
- **饼图**：只有一组数据、想强调“加起来是一个整体”时用。这些论文里饼图只有 4 张，分解类的图绝大多数是堆叠柱。同样的数据，一根 100% 横条比饼图更容易比较各段长短，也更省地方。
- **段内直接写数值**，段太窄写不下就引到外面。
- **各根柱子里成分的顺序和颜色要一致**，图例的顺序也跟着走。
- **成分多于六七种**时，先分大类，再用第二种手段区分小类（如纹理）。
- **有层次的分解**（整体 → 模块 → 子模块）画成逐级展开的几条横条。

### 图：只看占比

<p align="center"><a href="svg/ops_vs_latency_share_linked_bars__dfx2022.svg"><img src="svg/ops_vs_latency_share_linked_bars__dfx2022.svg" width="500" alt="运算量占比与延迟占比（两条 100% 横条 + 连线）"></a></p>

> **运算量占比与延迟占比（两条 100% 横条 + 连线）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 4 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：GPT-2 在 GPU 上的两种占比：上面一条是各类运算的数量占比，下面一条是它们的延迟占比。同一类运算在两条里的边界用虚线连起来，中间染成同色：LayerNorm 只占 0.1% 的运算量，却占了 9.9% 的时间，这种错位一眼就能看到。百分比写在段内，太窄的段用箭头引到外面。  
> 图型：百分比堆叠柱 · 用途：构成分解, 负载特征与动机 · 绘图工具：Excel  
> 用色：<img src="palette/ops_vs_latency_share_linked_bars__dfx2022.svg" height="28" alt="palette">


**画法要点**

- **两条 100% 横条上下对齐，同一类别用连线接起来**。要说明的是“占比对不上”，连线之间的梯形越歪，对不上得越厉害。
- 百分比写在段内；只占 0.1% 的段画不出宽度，用一个小箭头引到条的上方标注。
- 四种浅色加黑色描边，图例横排带框放在下方。

<p align="center"><a href="svg/energy_breakdown_single_bar__s2ta2022.svg"><img src="svg/energy_breakdown_single_bar__s2ta2022.svg" width="500" alt="能耗分解（一根 100% 横条）"></a></p>

> **能耗分解（一根 100% 横条）** — Zhi-Gang Liu et al., *S2TA: Exploiting Structured Sparsity for Energy-Efficient Mobile CNN Acceleration*, **HPCA 2022**，原图 Fig. 1 · [arXiv:2107.07983](https://arxiv.org/abs/2107.07983) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：传统 INT8 脉动阵列加速器的能耗构成。只有一组数据时，一根 100% 横条就够了：四段各写百分比，缓冲占 49%，乘加数据通路本身只占 20%。和饼图相比，各段长短更容易比较，也更省地方。Office 主题色。  
> 图型：百分比堆叠柱 · 用途：构成分解, 负载特征与动机 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/energy_breakdown_single_bar__s2ta2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/runtime_breakdown_three_devices__vitality2023.svg"><img src="svg/runtime_breakdown_three_devices__vitality2023.svg" width="500" alt="三种设备上的运行时间分解（100% 横条）"></a></p>

> **三种设备上的运行时间分解（100% 横条）** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 1 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：多头注意力的三个步骤在手机、嵌入式板卡和桌面 GPU 上各占多少运行时间。三行 100% 横条上下对齐，行与行之间用灰色虚线把同一步骤的边界连起来，看得出设备越弱，第二步（softmax 注意力）占得越多。数值写在段内，要强调的那一段数字加粗。  
> 图型：百分比堆叠柱 · 用途：构成分解, 负载特征与动机 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/runtime_breakdown_three_devices__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/latency_breakdown_grayscale_stack__matcha2022.svg"><img src="svg/latency_breakdown_grayscale_stack__matcha2022.svg" width="500" alt="延迟分解（灰度 100% 堆叠柱）"></a></p>

> **延迟分解（灰度 100% 堆叠柱）** — Lei Jiang, Qian Lou, Nrushad Joshi, *MATCHA: A Fast and Energy-Efficient Accelerator for Fully Homomorphic Encryption over the Torus*, **DAC 2022**，原图 Fig. 1 · [arXiv:2202.08814](https://arxiv.org/abs/2202.08814) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：五种 TFHE 逻辑门在 CPU 上的延迟构成。纯灰度的 100% 堆叠柱：白、深灰、浅灰、黑四档，相邻两段的明暗差得很开。图例直接压在柱子中段，没有另占地方。FFT 和 IFFT 两段合起来占了大部分，这就是这篇论文要加速的对象。  
> 图型：百分比堆叠柱 · 用途：构成分解, 负载特征与动机  
> 用色：纯黑白灰


<p align="center"><a href="svg/energy_breakdown_static_dynamic_stack__regate2025.svg"><img src="svg/energy_breakdown_static_dynamic_stack__regate2025.svg" width="760" alt="能耗分解：静态与动态（100% 堆叠柱，13 种成分）"></a></p>

> **能耗分解：静态与动态（100% 堆叠柱，13 种成分）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 3 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：四代 NPU 在各类负载上的能耗构成，100% 堆叠柱，成分多达 13 种。分类靠两层编码：静态功耗一律带斜线纹理、用橙红色系，动态功耗实心、用青蓝色系，空闲是灰色。所以不用逐个对图例，也能看出带斜线的暖色部分和灰色的空闲部分加起来占了很大比例。  
> 图型：百分比堆叠柱 · 用途：构成分解, 能耗与能效, 负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/energy_breakdown_static_dynamic_stack__regate2025.svg" height="28" alt="palette">


**画法要点**

- **13 种成分分两层编码**：先用色系分大类（暖色 = 静态功耗，冷色 = 动态功耗，灰 = 空闲），再用纹理把静态功耗这一类标出来。读者先看到的是大类的占比。
- 同一大类里的小类用相邻的色相（橙红、橙、橙黄），不抢眼。
- 图例两行，放在所有面板上方并加框。

### 图：饼图

<p align="center"><a href="svg/latency_breakdown_pie__dfx2022.svg"><img src="svg/latency_breakdown_pie__dfx2022.svg" width="500" alt="延迟分解（饼图）"></a></p>

> **延迟分解（饼图）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 15 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：四块 FPGA 运行 15 亿参数模型时的延迟构成。扇区从 12 点方向起顺时针由大到小排列，百分比写在扇区里，最小的一块（0.8%）标在外面。图例带框放在右侧，顺序和扇区一致。Excel 的浅色填充加黑色描边。  
> 图型：饼图 · 用途：构成分解 · 绘图工具：Excel  
> 用色：<img src="palette/latency_breakdown_pie__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/area_delay_breakdown_grayscale_pies__bramac2023.svg"><img src="svg/area_delay_breakdown_grayscale_pies__bramac2023.svg" width="500" alt="面积与延迟分解（灰度饼图）"></a></p>

> **面积与延迟分解（灰度饼图）** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 8 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：BRAMAC 新增的 dummy 阵列的面积构成和延迟构成。两个饼图都只用由浅到深的六档灰，图例顺序与扇区顺序一致；深色扇区里的百分比改用白字。子图标题加粗写在下方，并把总量（975.6 μm²、958.5 ps）一起写出来，百分比才有参照。  
> 图型：饼图 · 用途：构成分解 · 绘图工具：Inkscape  
> 用色：纯黑白灰


<p align="center"><a href="svg/area_power_breakdown_labeled_pies__sparta2027.svg"><img src="svg/area_power_breakdown_labeled_pies__sparta2027.svg" width="500" alt="面积与功耗分解（扇区内直接标注的饼图）"></a></p>

> **面积与功耗分解（扇区内直接标注的饼图）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 18 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：芯片面积和片上功耗的构成。没有图例，部件名和百分比直接写在扇区里，放不下的小扇区用引线拉到外面。两个饼图里同一部件用同一种颜色，配色是低饱和的紫、棕、橄榄绿、青、蓝。标题里写出总量（13.9 mm²、1.40 W）。  
> 图型：饼图 · 用途：构成分解, 面积与资源 · 绘图工具：Matplotlib  
> 用色：<img src="palette/area_power_breakdown_labeled_pies__sparta2027.svg" height="28" alt="palette">


**画法要点**

- **不用图例，名称和百分比直接写进扇区**，读者不必在图和图例之间来回对。
- 小扇区放不下字，用细引线拉到外面。
- **总量写在标题里**（13.9 mm²、1.40 W）。只给百分比不给总量的饼图，读者算不出绝对值。
- 两个饼图里同一部件用同一种颜色。

### 图：有层次的分解和带数值的横条

<p align="center"><a href="svg/hierarchical_area_breakdown_bars__terapool2026.svg"><img src="svg/hierarchical_area_breakdown_bars__terapool2026.svg" width="500" alt="层次化面积分解（逐级展开的横条）"></a></p>

> **层次化面积分解（逐级展开的横条）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 12 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：集群面积的三级分解，自上而下逐级展开：整个集群，然后是 16 个子组加互连和存储链路，最后是子组内部的各个部件。上下两级之间的灰色底把“这一段展开成下面这一整条”的关系连起来。每段下方写面积和它占上一级的百分比，右侧写这一级的总量。  
> 图型：层次分解图 · 用途：构成分解, 面积与资源 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/hierarchical_area_breakdown_bars__terapool2026.svg" height="28" alt="palette">


**画法要点**

- **每一级一条横条，自上而下展开**；上一级里被展开的那一段和下一级整条等宽，中间用灰底连起来。
- 每段下面两行数字：上面粗体是绝对面积，下面小字是占上一级的百分比。
- 没有图例，部件名写在各段上方，太窄的用短斜线引出。

<p align="center"><a href="svg/instruction_energy_horizontal_stack__mempool2021.svg"><img src="svg/instruction_energy_horizontal_stack__mempool2021.svg" width="500" alt="逐指令能耗分解（横向堆叠条）"></a></p>

> **逐指令能耗分解（横向堆叠条）** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 10 · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：四类指令各消耗多少能量、花在哪里：核、互连还是存储。横向堆叠条，每段里直接写数值和单位（2.1 pJ、13.0 pJ），条的总长就是总能耗。访问远端存储的 load 指令，互连那一段接近本地访问的三倍。pgfplots 绘制，图例带框放在右上的空白处。  
> 图型：堆叠柱状图 · 用途：构成分解, 能耗与能效 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/instruction_energy_horizontal_stack__mempool2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/stall_fraction_table_bars__terapool2026.svg"><img src="svg/stall_fraction_table_bars__terapool2026.svg" width="420" alt="指令与停顿占比（表格 + 横条）"></a></p>

> **指令与停顿占比（表格 + 横条）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 14 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：把表格和条形图合成一张图。(a) 每个计算核一行，左边几列是数据规模、功耗、能效这些数字，最右一列是一根横条，显示指令执行和各类停顿各占多少周期。(b) 双缓冲运行时计算和数据传输的时间占比。数字和图形共用同一套行，省掉了一张单独的表。  
> 图型：百分比堆叠柱, 表格 · 用途：构成分解, 性能对比 · 绘图工具：macOS 导出（Quartz）  
> 用色：颜色在图里内嵌的位图上，没有提取


### 图：同时看总量和构成

<p align="center"><a href="svg/throughput_hatched_stack_panels__bramac2023.svg"><img src="svg/throughput_hatched_stack_panels__bramac2023.svg" width="760" alt="峰值吞吐按资源分解（纹理堆叠柱，三面板）"></a></p>

> **峰值吞吐按资源分解（纹理堆叠柱，三面板）** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 9 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：各种 FPGA 结构在 2、4、8 位精度下的峰值乘加吞吐，按贡献来源（逻辑块、DSP、BRAM）堆叠。柱子全部白底，只靠纹理线条的颜色和方向区分三种资源：红色反斜线、蓝色横线、绿色斜线。带存内计算的结构多出来的那一截绿色，就是 BRAM 贡献的吞吐。横轴标签加粗并倾斜。  
> 图型：堆叠柱状图 · 用途：性能对比, 构成分解, 与已有工作对比 · 绘图工具：Inkscape  
> 用色：<img src="palette/throughput_hatched_stack_panels__bramac2023.svg" height="28" alt="palette">


**画法要点**

- **白底 + 彩色纹理线**：三种资源只用线条的颜色和方向区分（红色反斜线、蓝色横线、绿色斜线），不填实色。打印成黑白也分得开，图面也很轻。
- 三个面板的纵轴范围各不相同（42、15、6），所以各画各的刻度；子图标题加粗写在下方。
- 横轴标签加粗并斜排，八个方案名才放得下。

<p align="center"><a href="svg/throughput_base_plus_increment_bars__comefa2022.svg"><img src="svg/throughput_base_plus_increment_bars__comefa2022.svg" width="500" alt="峰值吞吐：基础部分 + 各方案增量（叠放柱）"></a></p>

> **峰值吞吐：基础部分 + 各方案增量（叠放柱）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 8 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：各种精度下整块 FPGA 的峰值乘加吞吐。每组先画一根宽柱，是逻辑块和 DSP 提供的基础吞吐（两段堆叠，灰绿色）；上面再并排放三根窄柱，是三种存内计算 BRAM 各自多出来的部分。基础部分用不显眼的灰绿，新增部分用鲜明的棕、蓝、青，读者自然先看到“多出来多少”。  
> 图型：堆叠柱状图, 分组柱状图 · 用途：性能对比, 构成分解 · 绘图工具：CorelDRAW  
> 用色：<img src="palette/throughput_base_plus_increment_bars__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/eda_runtime_stack_total_labels__terapool2026.svg"><img src="svg/eda_runtime_stack_total_labels__terapool2026.svg" width="500" alt="EDA 运行时间分解（堆叠柱 + 总量倍数）"></a></p>

> **EDA 运行时间分解（堆叠柱 + 总量倍数）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 11 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：一个 Group 的物理实现各阶段（综合、布局优化、时钟树、布线、布线优化）所花的相对时间。柱顶写总量的倍数（3.5×、1.2×、1.0×）；横轴两级，上面是具体配置，下面是它所属的层次划分方案。最左边那个最终无法实现的配置，总时间是其余配置的三倍多。  
> 图型：堆叠柱状图 · 用途：构成分解, 物理实现与实测 · 绘图工具：macOS 导出（Quartz）  
> 用色：<img src="palette/eda_runtime_stack_total_labels__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/compile_time_stack_inside_labels__streamtensor2025.svg"><img src="svg/compile_time_stack_inside_labels__streamtensor2025.svg" width="420" alt="编译时间分解（堆叠柱，段内标数值）"></a></p>

> **编译时间分解（堆叠柱，段内标数值）** — Hanchen Ye, Deming Chen, *StreamTensor: Make Tensors Stream in Dataflow Accelerators for LLMs*, **MICRO 2025**，原图 Fig. 10c · [arXiv:2509.13694](https://arxiv.org/abs/2509.13694) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：四个模型的编译时间按八个编译阶段分解。每一段里写这一段的秒数，柱顶用灰字写总时间；很薄的段放不下字，就把数字挪到柱子旁边并染成和那一段同色。图例分三行放在图上方。Google 表格的默认配色和样式。  
> 图型：堆叠柱状图 · 用途：构成分解, 算法过程  
> 用色：<img src="palette/compile_time_stack_inside_labels__streamtensor2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/energy_savings_stack_total_labels__regate2025.svg"><img src="svg/energy_savings_stack_total_labels__regate2025.svg" width="760" alt="节能量按部件分解（堆叠柱 + 总量标注）"></a></p>

> **节能量按部件分解（堆叠柱 + 总量标注）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 17 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：电源门控省下的能耗来自哪些部件（脉动阵列、向量单元、SRAM、片间互连、HBM），按负载分成五个面板，各有自己的纵轴范围。每个模型四根柱子，从左到右是四种门控方案，每组上方写出节能比例。五种部件用一组暖色，再靠纹理区分一次。  
> 图型：堆叠柱状图 · 用途：能耗与能效, 构成分解 · 绘图工具：Matplotlib  
> 用色：<img src="palette/energy_savings_stack_total_labels__regate2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/traffic_ops_stack_ratio_labels__sparta2027.svg"><img src="svg/traffic_ops_stack_ratio_labels__sparta2027.svg" width="500" alt="访存量与运算量的削减（堆叠柱 + 倍数标注）"></a></p>

> **访存量与运算量的削减（堆叠柱 + 倍数标注）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 13 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：四种注意力方案的 KV 访存量 (a) 和运算量 (b)，归一化到稠密注意力，按数据类别堆叠。柱顶用粗体写出削减倍数（2.1×、3.2×、4.1×）。(b) 里带误差线的菱形读右轴，表示相应的模型质量变化，点线是没有损失的位置：省了多少和质量掉没掉，放在一张图里一起看。  
> 图型：堆叠柱状图 · 用途：构成分解, 性能对比, 与已有工作对比 · 绘图工具：Matplotlib  
> 用色：<img src="palette/traffic_ops_stack_ratio_labels__sparta2027.svg" height="28" alt="palette">


<p align="center"><a href="svg/latency_grayscale_stack_axis_arrow__dfx2022.svg"><img src="svg/latency_grayscale_stack_axis_arrow__dfx2022.svg" width="500" alt="延迟随输入 / 输出长度的变化（灰度堆叠柱）"></a></p>

> **延迟随输入 / 输出长度的变化（灰度堆叠柱）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 3 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：GPU 上文本生成的延迟随输入、输出长度的变化。横轴画成一条双向箭头，中间的圆点是分界：往左输入 token 增加，延迟几乎不变；往右每多生成一个 token，延迟就涨一截。深灰是摘要阶段，浅灰是生成阶段，全图没有彩色。  
> 图型：堆叠柱状图 · 用途：负载特征与动机, 性能对比 · 绘图工具：Excel  
> 用色：纯黑白灰


<p align="center"><a href="svg/carbon_vs_lifespan_highlight_optimum__regate2025.svg"><img src="svg/carbon_vs_lifespan_highlight_optimum__regate2025.svg" width="760" alt="碳排放随器件寿命的变化（堆叠柱，最优点标红）"></a></p>

> **碳排放随器件寿命的变化（堆叠柱，最优点标红）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 25 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：器件用多少年换代，十年里的总碳排放最低。每根柱子由隐含碳（带斜线）和运行碳（实心）叠成，白色三角是加了电源门控之后的总量。碳排放最低的那一年整根柱子染成红色并加一颗星，其余全是灰色，五个面板的最优寿命各在哪里一眼就能找到。  
> 图型：堆叠柱状图 · 用途：权衡与设计空间, 能耗与能效 · 绘图工具：Matplotlib  
> 用色：<img src="palette/carbon_vs_lifespan_highlight_optimum__regate2025.svg" height="28" alt="palette">


---

## 6.6 随参数怎么变：折线图

### 知识要点

- **横轴是有顺序的量才用线**：规模、位宽、稀疏度、负载、时间。连线的意思是“中间的值可以按趋势估计”，横轴是互不相干的类别时不要连线。
- **线多的时候用两个维度编码**：颜色表示一个因素，线型（实线 / 虚线）或标记形状表示另一个因素。六条线读起来像“三种颜色 × 两种线型”。
- **每条线同时用颜色和标记（或线型）区分**，印成黑白也认得出。纯黑白的图只靠标记形状也够用。
- **参照线**：基线、目标值、理论上限画成一条水平或斜的直线，通常是虚线。
- **断轴**：两组数据差得很远、中间是大片空白时，把轴断成两段，断口画上斜线。
- **直接标注代替图例**：线只有两三条时，把名字用同色的字写在线旁边。
- **越低越好还是越高越好**不明显时，在轴标题上加一个箭头（↓ 或 ↑）。
- **多次运行的结果**画成一条均值线加一条同色的半透明带，见 6.8。

### 图：用颜色和线型编码两个因素

<p align="center"><a href="svg/adp_vs_lut_size_lines__kratos2024.svg"><img src="svg/adp_vs_lut_size_lines__kratos2024.svg" width="500" alt="ADP 随 LUT 大小的变化（颜色 × 线型编码）"></a></p>

> **ADP 随 LUT 大小的变化（颜色 × 线型编码）** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 8 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：FPGA 的 LUT 输入数从 6 减到 3 时，三种电路的面积延迟积怎么变。六条线用两个维度编码：颜色表示稀疏度（绿 0%、蓝 50%、红 90%），实线三角和虚线圆点表示 8 位和 4 位。三个面板共用纵轴和顶部的图例，电路名加粗写在横轴标题下面。  
> 图型：折线图 · 用途：权衡与设计空间, 随参数的趋势 · 绘图工具：Inkscape  
> 用色：<img src="palette/adp_vs_lut_size_lines__kratos2024.svg" height="28" alt="palette">


**画法要点**

- **颜色 = 稀疏度，线型 + 标记 = 位宽**。图例排成两行三列，正好是一张“位宽 × 稀疏度”的小表格。
- 三个面板共用纵轴范围，可以直接跨面板比高低；面板名用粗体写在横轴标题下面。
- 横轴的 LUT 大小是从 6 到 3 倒着排的，顺着作者要讲的方向（LUT 变小）。

<p align="center"><a href="svg/efficiency_eight_lines_color_dash__accelcim2026.svg"><img src="svg/efficiency_eight_lines_color_dash__accelcim2026.svg" width="500" alt="能效随 bank 数的变化（八条线，颜色 + 虚实）"></a></p>

> **能效随 bank 数的变化（八条线，颜色 + 虚实）** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 12a · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：存内计算宏的 bank 数从 2 增加到 64 时，八种设计的能效。四种数据流各用一种颜色和标记，不支持重叠的画实线、支持重叠的画虚线，两两成对。图例分两列放在图内下方的空白处。横轴是 2 的幂，等距排列。  
> 图型：折线图 · 用途：敏感性分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/efficiency_eight_lines_color_dash__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/memory_vs_image_size_bw_lines__aocstream2023.svg"><img src="svg/memory_vs_image_size_bw_lines__aocstream2023.svg" width="420" alt="存储量随图像尺寸的变化（黑白折线）"></a></p>

> **存储量随图像尺寸的变化（黑白折线）** — Hyeong-Ju Kang, *AoCStream: All-on-Chip CNN Accelerator With Stream-Based Line-Buffer Architecture*, **FPGA 2023 (poster)**，原图 Fig. 1 · [arXiv:2212.11438](https://arxiv.org/abs/2212.11438) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：输入图像变大时，权重、剪枝后的权重、激活和行缓冲各需要多少存储。全图黑白，四条线只靠标记形状区分（方块、叉、三角、圆圈），虚线网格，LaTeX 字体，图例带框放在图上方。激活所需的存储随图像尺寸增长最快，行缓冲一直很小。  
> 图型：折线图 · 用途：负载特征与动机, 面积与资源 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：纯黑白灰


<p align="center"><a href="svg/cycles_loglog_lines_shared_legend__sam2023.svg"><img src="svg/cycles_loglog_lines_shared_legend__sam2023.svg" width="760" alt="各优化手段的周期数（双对数折线，共用图例）"></a></p>

> **各优化手段的周期数（双对数折线，共用图例）** — Olivia Hsu et al., *The Sparse Abstract Machine*, **ASPLOS 2023**，原图 Fig. 13 · [arXiv:2208.14610](https://arxiv.org/abs/2208.14610) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏向量逐元素相乘在六种优化手段下的周期数，三个面板分别改变非零元个数、连续段长度和块大小。横纵轴都是对数刻度。六条线各用一种“颜色 + 标记形状”，顶部一条带框的图例三个面板共用。Matplotlib 的默认配色。  
> 图型：折线图 · 用途：性能对比, 随参数的趋势 · 绘图工具：OmniGraffle  
> 用色：<img src="palette/cycles_loglog_lines_shared_legend__sam2023.svg" height="28" alt="palette">


### 图：小多图

<p align="center"><a href="svg/perplexity_grid_small_multiples__sparta2027.svg"><img src="svg/perplexity_grid_small_multiples__sparta2027.svg" width="500" alt="困惑度随 Top-k / Top-p 的变化（2×3 小多图）"></a></p>

> **困惑度随 Top-k / Top-p 的变化（2×3 小多图）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 11 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：六个模型的困惑度随 Top-p 的变化，每个模型一个面板，各有自己的纵轴范围。四条线由深蓝到橄榄绿表示 Top-k 比例由小到大，灰色粗虚线是不做稀疏的基线。纵轴标题写成“Perplexity ↓”，用一个箭头告诉读者越低越好。面板标题带编号和模型名。  
> 图型：折线图 · 用途：精度与质量, 敏感性分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/perplexity_grid_small_multiples__sparta2027.svg" height="28" alt="palette">


<p align="center"><a href="svg/accuracy_metric_dataset_grid__topkspmv2021.svg"><img src="svg/accuracy_metric_dataset_grid__topkspmv2021.svg" width="500" alt="三种精度指标 × 四个数据集（3×4 网格）"></a></p>

> **三种精度指标 × 四个数据集（3×4 网格）** — Alberto Parravicini et al., *Scaling up HBM Efficiency of Top-K SpMV for Approximate Embedding Similarity on FPGAs*, **DAC 2021**，原图 Fig. 7 · [arXiv:2103.04808](https://arxiv.org/abs/2103.04808) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：降低数值精度后 Top-K 结果的准确度。3×4 的网格：每一行是一种指标（行名竖排写在最左边），每一列是一个数据集（列名写在最上面），横轴是 K。四条线对应四种数值格式，绿色系是 FPGA，橙色是 GPU。图例横排带框放在最下方。  
> 图型：折线图 · 用途：精度与质量 · 绘图工具：Matplotlib  
> 用色：<img src="palette/accuracy_metric_dataset_grid__topkspmv2021.svg" height="28" alt="palette">


**画法要点**

- **行和列各表示一个维度**：行名竖排写在最左，列名写在最上，中间的小图不再重复标题。
- 所有小图用同样的横轴；同一行的小图纵轴范围相同，可以横着比。
- 图例只有一个，横排放在整张图的最下面。

### 图：断轴

<p align="center"><a href="svg/frequency_broken_axis_lines__sst2025.svg"><img src="svg/frequency_broken_axis_lines__sst2025.svg" width="500" alt="频率随阵列规模的变化（断轴折线图）"></a></p>

> **频率随阵列规模的变化（断轴折线图）** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 6a · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏 GEMM 映射到三种实现时的最高频率。两种硬核方案在 600 MHz 上下，纯逻辑加 DSP 的方案只有 100 到 200 MHz，中间隔着一大段空白，所以把纵轴断成上下两段，断口处画两道斜线。图例正好放在断口的空白里。三条线各用一种颜色和标记。  
> 图型：折线图 · 用途：性能对比, 随参数的趋势 · 绘图工具：Matplotlib  
> 用色：<img src="palette/frequency_broken_axis_lines__sst2025.svg" height="28" alt="palette">


**画法要点**

- **上下两段各有自己的刻度范围**（580–640 和 100–380），断口两侧各画一道短斜线。
- 断开之后，上面两条挨得很近的线之间的差别也看得出来；不断轴的话它们会重成一条。
- 图例放在断口附近的空白处。

<p align="center"><a href="svg/memory_access_broken_axis_band__trim2025.svg"><img src="svg/memory_access_broken_axis_band__trim2025.svg" width="500" alt="访存次数对比（断轴 + 范围带 + 差距箭头）"></a></p>

> **访存次数对比（断轴 + 范围带 + 差距箭头）** — Cristian Sestito, Shady Agwa, Themis Prodromakis, *TrIM, Triangular Input Movement Systolic Array for Convolutional Neural Networks: Dataflow and Analytical Modelling*, **IEEE TCAS-AI 2025**，原图 Fig. 7 · [arXiv:2408.01254](https://arxiv.org/abs/2408.01254) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：TrIM 和行驻留（RS）数据流的访存次数对比，归一化到输入特征图的激活数。黑点是 TrIM，贴着 1.0；对比方案不是一个点而是一个范围，画成灰色的带并把名字写在带里。纵轴断开，两条竖直的双向虚线箭头标出差距（11× 到 16.3×）。  
> 图型：折线图 · 用途：性能对比, 与已有工作对比 · 绘图工具：Inkscape  
> 用色：<img src="palette/memory_access_broken_axis_band__trim2025.svg" height="28" alt="palette">


### 图：曲线上加说明

<p align="center"><a href="svg/network_throughput_latency_curves__mempool2021.svg"><img src="svg/network_throughput_latency_curves__mempool2021.svg" width="500" alt="互连网络的吞吐与延迟曲线"></a></p>

> **互连网络的吞吐与延迟曲线** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 5 · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：三种互连拓扑在不同注入负载下的吞吐 (a) 和平均往返延迟 (b)，是片上网络论文的标准画法：吞吐先线性上升、到饱和点后变平，延迟在饱和点附近陡然上升。延迟的纵轴截在 20 个周期，曲线从顶上穿出去。pgfplots 绘制，子图标题在图下方。  
> 图型：折线图 · 用途：性能对比, 随参数的趋势 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/network_throughput_latency_curves__mempool2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/accuracy_vs_layers_annotated_lines__polylut2023.svg"><img src="svg/accuracy_vs_layers_annotated_lines__polylut2023.svg" width="500" alt="精度随层数的变化（带说明框的折线图）"></a></p>

> **精度随层数的变化（带说明框的折线图）** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 6 · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：不同多项式次数的网络，测试精度随层数的变化。说明文字写在灰色圆角框里，用粗黑箭头指向对应的曲线：次数为 1 的是传统网络，其余是本文的网络。一条黑色横虚线加一条虚线箭头说明“用不到一半的层数就能达到同样的精度”。图例带标题 Degree，横排在图上方。  
> 图型：折线图 · 用途：精度与质量, 随参数的趋势 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/accuracy_vs_layers_annotated_lines__polylut2023.svg" height="28" alt="palette">


**画法要点**

- **说明文字放在灰色圆角框里**，和图里的刻度数字区分开；粗黑箭头指向它说的那条线。
- 要比较的两个点之间画一条横虚线，再用一句话说明比出了什么。
- 图例带一个标题（Degree），横排在图上方，不占绘图区。

<p align="center"><a href="svg/frequency_vs_pipeline_depth_bands__rapidlayout2020.svg"><img src="svg/frequency_vs_pipeline_depth_bands__rapidlayout2020.svg" width="500" alt="频率随流水深度的变化（折线 + 范围带 + 目标线）"></a></p>

> **频率随流水深度的变化（折线 + 范围带 + 目标线）** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 9 · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：布局之后再插入 0 到 4 级流水，时钟频率能到多少，六种布局方法对比。每种方法布了多次，带标记的线是代表值，同色的半透明带是多次结果的范围。红色横虚线是 650 MHz 的目标频率。图例分三列放在图上方，无边框。  
> 图型：折线图 · 用途：性能对比, 敏感性分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/frequency_vs_pipeline_depth_bands__rapidlayout2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/occupancy_distribution_zoom_inset__tailors2023.svg"><img src="svg/occupancy_distribution_zoom_inset__tailors2023.svg" width="760" alt="块占用率的分布与累积分布（局部放大）"></a></p>

> **块占用率的分布与累积分布（局部放大）** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 13 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用 Swiftiles 预测分块大小的效果。左：块占用率的分布；中：累积分布，红线是“90% 的块不溢出”的目标；右：把中图右上角黑色圆角框里的部分放大，一条细线把框和放大图连起来。放大后才看得出预测曲线（橙）和实测曲线（黑）在目标处是否重合。  
> 图型：折线图, 累积分布图 · 用途：模型与工具验证, 负载特征与动机 · 绘图工具：cairo  
> 用色：<img src="palette/occupancy_distribution_zoom_inset__tailors2023.svg" height="28" alt="palette">


**画法要点**

- **局部放大**：在原图上用粗的圆角框圈出要放大的区域，放大图用同样的圆角框，两者之间连一条细线。
- 放大图的坐标范围只取 80% 到 100%，目标线（红色）在两张图里都画出来，方便对上。

### 图：只有几个点时用柱子，并把话写在图上

<p align="center"><a href="svg/scalability_bars_step_ratios__dfx2022.svg"><img src="svg/scalability_bars_step_ratios__dfx2022.svg" width="500" alt="多 FPGA 可扩展性（柱 + 逐步倍数）"></a></p>

> **多 FPGA 可扩展性（柱 + 逐步倍数）** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 18 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：FPGA 从 1 块加到 2 块、4 块时的吞吐。柱顶标数值，柱与柱之间用虚线箭头相连，箭头上用红色粗体写这一步的倍数（1.57×、1.42×）。数量翻倍而吞吐没有翻倍，这个“不到 2 倍”正是作者要读者看到的数字。  
> 图型：简单柱状图 · 用途：随参数的趋势 · 绘图工具：Excel  
> 用色：<img src="palette/scalability_bars_step_ratios__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/throughput_bars_cause_annotations__ouroboros2026.svg"><img src="svg/throughput_bars_cause_annotations__ouroboros2026.svg" width="500" alt="吞吐随行激活比例的变化（图内标注原因）"></a></p>

> **吞吐随行激活比例的变化（图内标注原因）** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 11 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：行激活比例取不同值时的归一化吞吐，中间高、两头低。两头为什么低，作者用红色弯箭头和红字直接写在图上：比例太高时受 SRAM 容量限制，太低时受计算能力限制。读者不用回到正文找解释。  
> 图型：简单柱状图 · 用途：敏感性分析 · 绘图工具：Inkscape  
> 用色：<img src="palette/throughput_bars_cause_annotations__ouroboros2026.svg" height="28" alt="palette">


### 图：函数与误差曲线

<p align="center"><a href="svg/lut_error_curves_direct_labels__hgpipe2024.svg"><img src="svg/lut_error_curves_direct_labels__hgpipe2024.svg" width="500" alt="查找表误差曲线（同色文字代替图例）"></a></p>

> **查找表误差曲线（同色文字代替图例）** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 10d · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：用查找表实现倒数函数时的绝对误差：橙线是普通查找表，蓝线是分段查找表。没有图例，图里用和曲线同色的粗体字写出名称和均方误差（0.0320 对 0.0034）。分段的位置用一个蓝色圆点标出并写上 Pivot。右上角几行黑字交代实验设置。  
> 图型：折线图 · 用途：误差分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/lut_error_curves_direct_labels__hgpipe2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/tanh_step_approximation__finngl2025.svg"><img src="svg/tanh_step_approximation__finngl2025.svg" width="500" alt="多阈值阶梯函数逼近 tanh"></a></p>

> **多阈值阶梯函数逼近 tanh** — Shashwat Khandelwal et al., *FINN-GL: Generalized Mixed-Precision Extensions for FPGA-Accelerated LSTMs*, **FPL 2025**，原图 Fig. 3 · [arXiv:2506.20810](https://arxiv.org/abs/2506.20810) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用多阈值算子逼近 tanh：黑色虚线是原函数，红、蓝、绿三条阶梯线分别是 2 位、4 位、6 位量化（4、16、64 级台阶）。位数越多，台阶越密，越贴近原曲线。Matplotlib 默认样式，带网格，图例在图内左上。  
> 图型：折线图 · 用途：算法过程, 误差分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/tanh_step_approximation__finngl2025.svg" height="28" alt="palette">


---

## 6.7 权衡与设计空间：散点、Pareto 前沿、Roofline

### 知识要点

- **散点图**：横纵轴是两个指标，每个点是一个设计。用来看两个指标之间的关系，或者一大批候选设计的分布。
- **Pareto 前沿**：在两个指标都是越小越好（或越大越好）时，没有被任何其他点同时在两个指标上胜过的那些点。
  - 画法一：把前沿上的点连成折线。
  - 画法二：连成**阶梯线**。阶梯的意思更准确：在这个代价以内，能达到的最好结果就是这么多。
  - 要说明“我的方法更好”，就画两条前沿：自己的整体更靠近理想的那个角。
- **在前沿之间标出差距**：在同一个纵坐标上画一条水平箭头，写出横坐标差了多少倍。
- **第三个量**可以用点的颜色（配色条）、标记形状或点旁的文字表示。
- **Roofline 图**：横轴是运算强度（每访问一个字节的数据做多少运算），纵轴是性能，一般是双对数坐标。斜线是存储带宽决定的上限，水平线是算力决定的上限。设计点在斜线下面说明受带宽限制，在水平线下面说明受算力限制。
- **验证模型或模拟器**：横轴实测值、纵轴预测值，画一条 y = x 的线，点越贴线越准。

### 图：设计空间和 Pareto 前沿

<p align="center"><a href="svg/design_space_pareto_infeasible_region__hida2024.svg"><img src="svg/design_space_pareto_infeasible_region__hida2024.svg" width="760" alt="设计空间穷举：散点 + Pareto 前沿 + 不可行区"></a></p>

> **设计空间穷举：散点 + Pareto 前沿 + 不可行区** — Hanchen Ye, Hyegang Jun, Deming Chen, *HIDA: A Hierarchical Dataflow Compiler for High-Level Synthesis*, **ASPLOS 2024**，原图 Fig. 1 · [arXiv:2311.03379](https://arxiv.org/abs/2311.03379) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：LeNet 加速器设计空间的穷举结果，横轴是资源利用率，纵轴是吞吐。所有设计点画成半透明的小圆点（蓝色开启数据流，橙色不开），两条带三角标记的折线是各自的 Pareto 前沿，两颗五角星是专家手工设计和本文自动生成的设计。资源超过 100% 的不可行区域铺一层灰底；竖直的双向箭头标出两条前沿相差 3 倍多。  
> 图型：Pareto 前沿图, 散点图 · 用途：权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/design_space_pareto_infeasible_region__hida2024.svg" height="28" alt="palette">


**画法要点**

- **三层信息叠在一起**：底层是几千个半透明的小点（全部设计），中层是两条带标记的前沿线，顶层是两颗大号五角星（要强调的两个设计）。越重要的东西越大、越不透明。
- **不可行的区域铺灰底**（资源利用率超过 100%），不用另外解释。
- 竖直的双向箭头加倍数，标出两条前沿在同一资源下的差距。

<p align="center"><a href="svg/pareto_fronts_segmented_loglog__accelcim2026.svg"><img src="svg/pareto_fronts_segmented_loglog__accelcim2026.svg" width="500" alt="各数据流的 Pareto 前沿（双对数，横轴分段）"></a></p>

> **各数据流的 Pareto 前沿（双对数，横轴分段）** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 8a · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：八种存内计算数据流设计的性能-功耗 Pareto 前沿，双对数坐标。延迟范围跨了四个数量级，所以横轴切成四段，各占一个面板并各用自己的纵轴范围，前沿线才不会挤成一团。每条前沿线背后是同色的淡散点（所有候选设计）。绿色弯箭头标出已有工作 CIM-MXU 的几个设计点。  
> 图型：Pareto 前沿图 · 用途：权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/pareto_fronts_segmented_loglog__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/error_vs_luts_pareto_steps__polylut2023.svg"><img src="svg/error_vs_luts_pareto_steps__polylut2023.svg" width="500" alt="错误率与资源的 Pareto 前沿（阶梯线）"></a></p>

> **错误率与资源的 Pareto 前沿（阶梯线）** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 8 · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：测试错误率对 LUT 数量。散点按多项式次数着色；两条阶梯线是 Pareto 前沿，黑色是基线（次数为 1），红色是本文。阶梯画法的意思是“在这么多资源以内能达到的最低错误率”。虚线箭头连接两条前沿上错误率相同的点，并写出资源相差的倍数（1.6×、2.69×、1.3×）。  
> 图型：Pareto 前沿图 · 用途：权衡与设计空间 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/error_vs_luts_pareto_steps__polylut2023.svg" height="28" alt="palette">


**画法要点**

- **两条阶梯线，黑色是基线，红色是自己的**；各用一个带灰底的文字框和粗箭头点明。
- 虚线箭头从基线前沿上的点水平指向自己的前沿，上面写倍数：同样的错误率，资源少了多少。
- 散点另外按一个参数着色，图例只解释散点的颜色，两条线的含义靠文字框。

<p align="center"><a href="svg/error_vs_latency_pareto_labeled__neuralut2024.svg"><img src="svg/error_vs_latency_pareto_labeled__neuralut2024.svg" width="500" alt="错误率与延迟的 Pareto 前沿（逐点标注）"></a></p>

> **错误率与延迟的 Pareto 前沿（逐点标注）** — Marta Andronic, George A. Constantinides, *NeuraLUT: Hiding Neural Network Density in Boolean Synthesizable Functions*, **FPL 2024**，原图 Fig. 6 · [arXiv:2403.00849](https://arxiv.org/abs/2403.00849) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：测试错误率对延迟，蓝灰色是 LogicNets，紫色是 NeuraLUT，各画一条阶梯状的 Pareto 前沿。每个点旁边写出对应的网络结构（各层的 LUT 个数），读者能直接查到是哪个模型。虚线箭头标出相同错误率下延迟相差 1.3× 到 1.5×。  
> 图型：Pareto 前沿图 · 用途：权衡与设计空间, 与已有工作对比 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/error_vs_latency_pareto_labeled__neuralut2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/area_delay_pareto_small_multiples__rlmul2025.svg"><img src="svg/area_delay_pareto_small_multiples__rlmul2025.svg" width="500" alt="乘法器面积-延迟 Pareto 前沿（四面板）"></a></p>

> **乘法器面积-延迟 Pareto 前沿（四面板）** — Dongsheng Zuo et al., *RL-MUL 2.0: Multiplier Design Optimization with Parallel Deep Reinforcement Learning and Space Reduction*, **ACM TODAES 2025**，原图 Fig. 8 · [arXiv:2404.00639](https://arxiv.org/abs/2404.00639) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：五种方法生成的乘法器在面积-延迟平面上的 Pareto 前沿，四个面板是四种位宽和编码方式的组合。越靠左下越好，本文方法（绿色）在四个面板里都在最左下。图例横排在顶部，方法名后面带参考文献编号。pgfplots 绘制，字体与正文一致。  
> 图型：Pareto 前沿图 · 用途：权衡与设计空间, 与已有工作对比 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/area_delay_pareto_small_multiples__rlmul2025.svg" height="28" alt="palette">


### 图：散点

<p align="center"><a href="svg/efficiency_scatter_colorbar__accelcim2026.svg"><img src="svg/efficiency_scatter_colorbar__accelcim2026.svg" width="500" alt="候选设计的能效与面积效率（散点 + 色条）"></a></p>

> **候选设计的能效与面积效率（散点 + 色条）** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 11a · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：同一规模（512K 个位乘法器）下，所有候选设计的能效（横轴）和面积效率（纵轴）。点的颜色表示第三个量：每个宏里的乘法器个数，从蓝（2^8）到红（2^19），右侧色条的刻度写成 2 的幂。看得出宏越大（越红）能效越高，面积效率却是中等规模时最好。  
> 图型：散点图 · 用途：权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/efficiency_scatter_colorbar__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/placement_methods_scatter__rapidlayout2020.svg"><img src="svg/placement_methods_scatter__rapidlayout2020.svg" width="500" alt="各布局算法的质量、时间与频率（散点）"></a></p>

> **各布局算法的质量、时间与频率（散点）** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 7a · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：七种布局方法多次运行的结果。左：运行时间对布局质量（线长平方乘包围盒），越靠左下越好；右：同一批结果的时钟频率，红色竖虚线是 650 MHz 的目标。每种方法一种“颜色 + 标记形状”，点半透明，重叠的地方颜色更深。图例分四列放在图上方，无边框。  
> 图型：散点图 · 用途：算法过程, 权衡与设计空间 · 绘图工具：Matplotlib  
> 用色：<img src="palette/placement_methods_scatter__rapidlayout2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/quality_efficiency_errorbar_points__sparta2027.svg"><img src="svg/quality_efficiency_errorbar_points__sparta2027.svg" width="500" alt="质量与效率的权衡（带误差线的点 + 上下两条横轴）"></a></p>

> **质量与效率的权衡（带误差线的点 + 上下两条横轴）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 12 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏注意力的两个参数怎样在质量和效率之间取舍。四个面板对应四种 Top-k 比例，各用一种颜色（由橄榄绿到深蓝）；面板里四个点是四种 Top-p，用标记形状区分，竖线是误差范围。每个面板有上下两条横轴：下面是访存削减倍数，上面是运算削减倍数。灰色点线是质量无损的位置。  
> 图型：范围与误差线图 · 用途：权衡与设计空间, 敏感性分析 · 绘图工具：Matplotlib  
> 用色：<img src="palette/quality_efficiency_errorbar_points__sparta2027.svg" height="28" alt="palette">


<p align="center"><a href="svg/runtime_scatter_trendline__koios2021.svg"><img src="svg/runtime_scatter_trendline__koios2021.svg" width="500" alt="CAD 运行时间与电路规模（散点 + 趋势线）"></a></p>

> **CAD 运行时间与电路规模（散点 + 趋势线）** — Aman Arora et al., *Koios: A Deep Learning Benchmark Suite for FPGA Architecture and CAD Research*, **FPL 2021**，原图 Fig. 1 · [arXiv:2106.07087](https://arxiv.org/abs/2106.07087) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：每个基准电路的 VTR 运行时间对电路规模。一个电路一个点（粉色实心、黑色描边），黑色虚线是拟合的趋势线，图例里把“点”和“趋势线”都列出来。横轴刻度写成 0.2M、0.4M，比一长串零好读。衬线字体，和论文正文一致。  
> 图型：散点图 · 用途：算法过程, 随参数的趋势 · 绘图工具：cairo  
> 用色：<img src="palette/runtime_scatter_trendline__koios2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/prediction_scatter_labeled_outliers__tailors2023.svg"><img src="svg/prediction_scatter_labeled_outliers__tailors2023.svg" width="500" alt="预测效果散点图（标出离群负载）"></a></p>

> **预测效果散点图（标出离群负载）** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 11 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：每个蓝点是一个负载：横轴是用初始估计分块时的溢出率，纵轴是改用 Swiftiles 预测的分块大小之后的溢出率。红色横虚线是 10% 的目标，大多数点落在线附近。偏离目标的几个点旁边用斜体写出负载名（mc2depi、cant、amazon0312），方便正文逐个解释。  
> 图型：散点图 · 用途：模型与工具验证 · 绘图工具：Matplotlib  
> 用色：<img src="palette/prediction_scatter_labeled_outliers__tailors2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/simulator_validation_scatter__regate2025.svg"><img src="svg/simulator_validation_scatter__regate2025.svg" width="500" alt="模拟器验证（模拟值对实测值的散点）"></a></p>

> **模拟器验证（模拟值对实测值的散点）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 16 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：模拟器的验证：横轴是在真实 TPU 上测得的执行时间，纵轴是模拟器给出的时间，双对数坐标。上排是整个模型，下排是单个算子。每个面板画一条红色虚线 y = x，点越贴近这条线说明模拟越准，左上角再写出 R²。这是证明“我的模型可信”的标准画法。  
> 图型：散点图 · 用途：模型与工具验证 · 绘图工具：Matplotlib  
> 用色：<img src="palette/simulator_validation_scatter__regate2025.svg" height="28" alt="palette">


**画法要点**

- **每个面板一条红色虚线 y = x**，这是这类图唯一需要的参照。
- **双对数坐标**：执行时间从微秒到秒跨了好几个数量级，线性坐标下小的那些点会全部挤在原点。
- 左上角写 R²，面板标题写被验证的对象；所有面板共用横纵轴标题，只写一次。

### 图：Roofline

<p align="center"><a href="svg/roofline_bandwidth_lines__topkspmv2021.svg"><img src="svg/roofline_bandwidth_lines__topkspmv2021.svg" width="500" alt="Roofline 模型（按数据绘制，带宽线沿线标注）"></a></p>

> **Roofline 模型（按数据绘制，带宽线沿线标注）** — Alberto Parravicini et al., *Scaling up HBM Efficiency of Top-K SpMV for Approximate Embedding Similarity on FPGAs*, **DAC 2021**，原图 Fig. 6 · [arXiv:2103.04808](https://arxiv.org/abs/2103.04808) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：Roofline 模型：横轴是运算强度（每字节处理多少个非零元），纵轴是性能。斜线是存储带宽决定的上限，沿着线的方向写出核数和带宽（32 cores, 422.4 GB/s）；水平线是计算上限。(a) 是 1 到 32 核的 FPGA 设计，用同一色相的深浅表示核数；(b) 把 CPU、GPU、FPGA 放在一起。虚线把每个设计点投到两根轴上。  
> 图型：Roofline 图 · 用途：性能对比, 负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/roofline_bandwidth_lines__topkspmv2021.svg" height="28" alt="palette">


**画法要点**

- **带宽上限的斜线上沿着线的方向写字**（核数和带宽），不用图例也知道每条线是什么。
- 设计点用不同形状的标记，从点向两根轴各引一条虚线，读得出它的横纵坐标。
- 同一个系列（不同核数的 FPGA 设计）用同一色相的深浅。

<p align="center"><a href="svg/roofline_hand_drawn__hgpipe2024.svg"><img src="svg/roofline_hand_drawn__hgpipe2024.svg" width="500" alt="Roofline 模型（手绘示意）"></a></p>

> **Roofline 模型（手绘示意）** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 1 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：同样是 Roofline 模型，但这张是用 draw.io 手画的示意，不是按数据绘制的：坐标轴是两根箭头，没有刻度；带宽上限是一条斜线，LUT 和 DSP 两种资源的上限是两条水平虚线。四种设计画成四根彩色竖条并写出吞吐，圆圈数字 1、2、3 和弯箭头说明每一步改进把设计点推到了哪里。  
> 图型：Roofline 图 · 用途：负载特征与动机, 性能对比 · 绘图工具：draw.io  
> 用色：<img src="palette/roofline_hand_drawn__hgpipe2024.svg" height="28" alt="palette">


---

## 6.8 分布与波动

### 知识要点

- **直方图**：把数值分成若干区间，柱高是落在每个区间里的个数或占比。相邻的柱子紧挨着，表示横轴是连续的。
- **累积分布图（CDF）**：横轴是数值，纵轴是“小于等于这个值的占多少”。适合回答“90% 的情况不超过多少”。
- **箱线图**：箱体是中间一半数据的范围（第 25 到第 75 百分位），箱内的线是中位数，两端的须线伸到最大最小值或某个倍数的范围，更远的点单独画出来。适合并排比较好几组数据的分布。
- **小提琴图**：在箱线图的位置画出分布的形状，宽的地方数据多。
- **范围图 / 误差线**：一个点表示平均或中位数，一根竖线表示范围。数据组数多、每组只关心范围时，比箱线图省地方。
- **范围带**：折线图上每个横坐标都有一个范围时，画成线两侧的半透明带。
- **图上要说明范围指的是什么**：最大最小值、标准差、还是某两个百分位。这些论文有的写在图例里，有的写在图题里。

### 图：直方图

<p align="center"><a href="svg/efficiency_drop_histogram__accelcim2026.svg"><img src="svg/efficiency_drop_histogram__accelcim2026.svg" width="500" alt="能效下降幅度的分布（直方图）"></a></p>

> **能效下降幅度的分布（直方图）** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 3a · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：开启“计算与读写重叠”之后，各个存内计算宏的能效下降了多少。直方图的纵轴是占比而不是个数，横轴是相对变化的百分比。浅蓝填充加深蓝描边，相邻的柱子紧挨着。0% 处一条竖虚线作参照：所有柱子都在它左边，说明没有一个宏不吃亏。  
> 图型：直方图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/efficiency_drop_histogram__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/delay_histogram_density_curve__ufomac2024.svg"><img src="svg/delay_histogram_density_curve__ufomac2024.svg" width="500" alt="关键路径延迟的分布（直方图 + 密度曲线）"></a></p>

> **关键路径延迟的分布（直方图 + 密度曲线）** — Dongsheng Zuo et al., *UFO-MAC: A Unified Framework for Optimization of High-Performance Multipliers and Multiply-Accumulators*, **ICCAD 2024**，原图 Fig. 4 · [arXiv:2408.06935](https://arxiv.org/abs/2408.06935) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：同一个压缩树结构配上 10000 种随机的连线顺序，综合后的关键路径延迟分布。蓝色直方柱上叠一条橙色的平滑密度曲线。横轴只跨 0.45 到 0.50 ns，却已经有 10% 的差别，这正是作者要说明的：连线顺序值得优化。衬线字体，虚线网格。  
> 图型：直方图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/delay_histogram_density_curve__ufomac2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/occupancy_long_tail_histogram__tailors2023.svg"><img src="svg/occupancy_long_tail_histogram__tailors2023.svg" width="500" alt="块占用率的长尾分布（断轴 + 百分位标注）"></a></p>

> **块占用率的长尾分布（断轴 + 百分位标注）** — Zi Yu Xue et al., *Tailors: Accelerating Sparse Tensor Algebra by Overbooking Buffer Capacity*, **MICRO 2023**，原图 Fig. 1 · [arXiv:2310.00192](https://arxiv.org/abs/2310.00192) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：稀疏张量按固定形状分块后，每块里有多少非零元。分布极端偏左，尾巴很长。作者在横轴上标出四个关键位置：第 99 百分位、第 90 百分位、最大值、未压缩的块大小，各用黑色粗体写名称、红色写数值，再用箭头指到轴上。横轴在 30K 和 50M 之间断开。  
> 图型：直方图 · 用途：负载特征与动机 · 绘图工具：cairo  
> 用色：<img src="palette/occupancy_long_tail_histogram__tailors2023.svg" height="28" alt="palette">


**画法要点**

- **在分布上标出关键位置**：第 90、第 99 百分位和最大值，各用一个箭头指到横轴上。名称用黑色粗体，数值用红色。
- **横轴断开**：最右边要标的那个值（51.4M）比其他值大了三个数量级，断轴之后才放得进同一张图。
- 没有图例，因为只有一组数据。

<p align="center"><a href="svg/channel_utilization_histogram_pair__doubleduty2025.svg"><img src="svg/channel_utilization_histogram_pair__doubleduty2025.svg" width="500" alt="布线通道利用率分布对比（并排直方柱 + 断轴）"></a></p>

> **布线通道利用率分布对比（并排直方柱 + 断轴）** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 8 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：基线结构和 DD5 结构的布线通道利用率分布，两组直方柱并排。第一个区间的柱子比其他高出很多，所以纵轴在中间断开，断口处画两道斜线，柱子上也留一道白缝。红色的柱子整体向右移，说明新结构让布线更拥挤了一些。  
> 图型：直方图 · 用途：物理实现与实测, 负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/channel_utilization_histogram_pair__doubleduty2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/attention_distribution_by_layer__vitality2023.svg"><img src="svg/attention_distribution_by_layer__vitality2023.svg" width="500" alt="各层注意力值的分布（同色深浅表示层号）"></a></p>

> **各层注意力值的分布（同色深浅表示层号）** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 3 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：ViT 12 层注意力值的分布，(a) 是原始的，(b) 是做了行均值中心化之后的。12 层的直方柱和平滑曲线叠在同一张图里，用同一色相由浅到深表示第 0 到 11 层。半透明的色带标出 [-1, 1) 这个区间：中心化之后，分布集中到了色带里。图例竖排在右侧。  
> 图型：直方图 · 用途：负载特征与动机, 算法过程 · 绘图工具：Chromium 导出（draw.io 桌面版等）  
> 用色：颜色在图里内嵌的位图上，没有提取


### 图：累积分布

<p align="center"><a href="svg/sram_demand_cdf_panels__regate2025.svg"><img src="svg/sram_demand_cdf_panels__regate2025.svg" width="760" alt="SRAM 需求的累积分布（阶梯 CDF）"></a></p>

> **SRAM 需求的累积分布（阶梯 CDF）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 7 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：各类负载的算子需要多大的 SRAM，按执行时间加权的累积分布。阶梯状的 CDF 每跳一级，表示有一批算子的需求落在这个大小上。五个面板共用纵轴；每条线同时用颜色和线型区分（点线、点划线、虚线、实线），印成黑白也认得出。图例各自放在面板里的空白处。  
> 图型：累积分布图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/sram_demand_cdf_panels__regate2025.svg" height="28" alt="palette">


**画法要点**

- **阶梯线而不是平滑曲线**：数据是离散的，每一级台阶对应一批取值相同的样本。
- 每条线同时有颜色和线型两种区分；线比较粗，重叠的地方也分得开。
- 五个面板的横轴范围各不相同（从几 MB 到 1500 MB），纵轴共用。

### 图：箱线图和小提琴图

<p align="center"><a href="svg/efficiency_boxplots_by_capacity__accelcim2026.svg"><img src="svg/efficiency_boxplots_by_capacity__accelcim2026.svg" width="500" alt="不同容量下能效的分布（箱线图）"></a></p>

> **不同容量下能效的分布（箱线图）** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 2a · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：存内计算宏的容量从 2^7 到 2^19 个乘法器时，能效的分布。每个容量一个箱线图：箱体是四分位范围，橙线是中位数，须线伸向两端，灰色叉是离群点。浅蓝箱体配深蓝描边。容量越大，能效的中位数和离散程度都越大。  
> 图型：箱线图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/efficiency_boxplots_by_capacity__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/layer_sparsity_boxplots_line__tasd2025.svg"><img src="svg/layer_sparsity_boxplots_line__tasd2025.svg" width="500" alt="逐层稀疏度（箱线图 + 折线）"></a></p>

> **逐层稀疏度（箱线图 + 折线）** — Geonhwa Jeong et al., *Enabling Unstructured Sparse Acceleration on Structured Sparse Accelerators*, **MLSys 2025**，原图 Fig. 6 · [arXiv:2403.07953](https://arxiv.org/abs/2403.07953) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：剪枝后的 ResNet50 每一层的稀疏度。红色折线是权重的稀疏度（每层一个确定的值），绿色箱线图是激活的稀疏度（随输入变化，所以是一个分布）。确定的量画线、有波动的量画箱，两种数据的性质由图形本身区分开。每层一条竖虚线帮助对齐。  
> 图型：箱线图, 折线图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/layer_sparsity_boxplots_line__tasd2025.svg" height="28" alt="palette">


**画法要点**

- **确定的量画折线，有波动的量画箱线图**，同一张图里两种图形各司其职。
- 五十多层排在一根轴上，箱子很窄，但中位数和范围的走势仍然清楚；每层一条竖虚线帮助对齐。
- 图例在图内右下的空白处，只有两项。

<p align="center"><a href="svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg"><img src="svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg" width="420" alt="ALM 用量随稀疏度的变化（箱线图 + 理想趋势线）"></a></p>

> **ALM 用量随稀疏度的变化（箱线图 + 理想趋势线）** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 5 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：ALM 用量随稀疏度的变化，三个面板对应三类电路。每个稀疏度上并排几个彩色箱子，表示不同位宽下的取值范围。黑色斜线是理想情况：稀疏度提高多少，面积就按比例少多少。箱子落在线的上方，说明实际省下的面积不如理想。图例在面板内左下角。  
> 图型：箱线图 · 用途：面积与资源, 随参数的趋势 · 绘图工具：Inkscape  
> 用色：<img src="palette/alm_vs_sparsity_boxplots_trend__kratos2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/accuracy_boxplots_ablation__neuralut2024.svg"><img src="svg/accuracy_boxplots_ablation__neuralut2024.svg" width="420" alt="有无跳连的精度分布（箱线图）"></a></p>

> **有无跳连的精度分布（箱线图）** — Marta Andronic, George A. Constantinides, *NeuraLUT: Hiding Neural Network Density in Boolean Synthesizable Functions*, **FPL 2024**，原图 Fig. 5 · [arXiv:2403.00849](https://arxiv.org/abs/2403.00849) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：MNIST 上 10 个随机种子的测试精度分布，三组对比：蓝色是 LogicNets 基线，灰色是不带跳连的 NeuraLUT，紫色是带跳连的。三组之间用竖虚线分开，组名写在同色的圆角标签里，取代了图例。带跳连之后箱体位置更高，即精度更高。pgfplots 绘制。  
> 图型：箱线图 · 用途：消融, 精度与质量 · 绘图工具：LaTeX（TikZ / pgfplots）  
> 用色：<img src="palette/accuracy_boxplots_ablation__neuralut2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/sparsity_violins_attention_heatmap__sparta2027.svg"><img src="svg/sparsity_violins_attention_heatmap__sparta2027.svg" width="500" alt="权重稀疏度（小提琴图）与注意力集中度（热力图）"></a></p>

> **权重稀疏度（小提琴图）与注意力集中度（热力图）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 3 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 六个三值模型的权重稀疏度：小提琴的宽窄是各个分块上稀疏度的分布，深色菱形是均值，图里用两行蓝字直接写出均值和单块的范围。(b) 每个注意力头需要多少个 token 才能覆盖 90% 的注意力：横轴是头的编号，三行是三个层，颜色越深越多，色条是对数刻度。  
> 图型：小提琴图, 热力图 · 用途：负载特征与动机 · 绘图工具：Matplotlib  
> 用色：<img src="palette/sparsity_violins_attention_heatmap__sparta2027.svg" height="28" alt="palette">


### 图：范围图

<p align="center"><a href="svg/fmax_range_plot__kratos2024.svg"><img src="svg/fmax_range_plot__kratos2024.svg" width="500" alt="最高频率的范围（范围图）"></a></p>

> **最高频率的范围（范围图）** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 7 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：各种电路在不同稀疏度和位宽下能达到的最高频率范围。每个电路一根竖线表示范围，空心圆是平均值。颜色表示展开方式（红色逐像素、蓝色行并行、绿色全展开），从左到右频率逐级升高。(a) 是小电路，(b) 是大电路，共用顶部的图例。  
> 图型：范围与误差线图 · 用途：性能对比 · 绘图工具：Inkscape  
> 用色：<img src="palette/fmax_range_plot__kratos2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/benchmark_metric_ranges__koios2021.svg"><img src="svg/benchmark_metric_ranges__koios2021.svg" width="500" alt="两套基准的指标范围与平均值（六个窄面板）"></a></p>

> **两套基准的指标范围与平均值（六个窄面板）** — Aman Arora et al., *Koios: A Deep Learning Benchmark Suite for FPGA Architecture and CAD Research*, **FPL 2021**，原图 Fig. 3 · [arXiv:2106.07087](https://arxiv.org/abs/2106.07087) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：Koios（红）和 VTR（蓝）两套基准电路在六项指标上的取值范围和平均值。六项指标的单位各不相同，所以排成六个很窄的面板，各有自己的纵轴，指标名竖排写在轴旁。竖线是最小值到最大值，菱形和圆点是平均值。六张小图合起来只占一栏的宽度。  
> 图型：范围与误差线图 · 用途：负载特征与动机 · 绘图工具：cairo  
> 用色：<img src="palette/benchmark_metric_ranges__koios2021.svg" height="28" alt="palette">


### 图：均值线加范围带

<p align="center"><a href="svg/optimization_trajectories_mean_band__rlmul2025.svg"><img src="svg/optimization_trajectories_mean_band__rlmul2025.svg" width="500" alt="优化轨迹（均值线 + 标准差带）"></a></p>

> **优化轨迹（均值线 + 标准差带）** — Dongsheng Zuo et al., *RL-MUL 2.0: Multiplier Design Optimization with Parallel Deep Reinforcement Learning and Space Reduction*, **ACM TODAES 2025**，原图 Fig. 13 · [arXiv:2404.00639](https://arxiv.org/abs/2404.00639) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：三种优化方法的搜索过程：横轴是时间，纵轴是到目前为止找到的最好结果。每种方法跑多次，实线是均值，同色的半透明带是标准差。2×3 个面板对应六种设计，共用顶部一行图例。带子窄说明方法稳定，线降得快说明收敛快。  
> 图型：折线图 · 用途：算法过程 · 绘图工具：Matplotlib  
> 用色：<img src="palette/optimization_trajectories_mean_band__rlmul2025.svg" height="28" alt="palette">


**画法要点**

- **带子和线同色、带子半透明**，几条带子重叠的地方仍然看得出各自的边界。
- 六个面板各有自己的纵轴范围，标题写在面板上方；图例只有一行，放在最上面。
- 图题里写明带子是标准差，线是均值。

<p align="center"><a href="svg/convergence_curves_bands__rapidlayout2020.svg"><img src="svg/convergence_curves_bands__rapidlayout2020.svg" width="500" alt="收敛曲线（线型区分算法 + 范围带）"></a></p>

> **收敛曲线（线型区分算法 + 范围带）** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 7b · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：五种布局算法的收敛曲线，左图是包围盒大小，右图是综合目标，纵轴为对数刻度。每种算法除了颜色不同，线型也不同（点线、点划线、虚线、实线），同色的半透明带是多次运行的范围。图例一行排在两个面板上方。  
> 图型：折线图 · 用途：算法过程 · 绘图工具：Matplotlib  
> 用色：<img src="palette/convergence_curves_bands__rapidlayout2020.svg" height="28" alt="palette">


---

## 6.9 两个参数同时变：热力图和其他二维图

### 知识要点

- **热力图**：横纵轴各是一个参数，格子的颜色是结果。两个参数都有四五个以上取值时，比画十几条折线清楚。
- **色条必须有**，并且写明它表示什么量、什么单位。
- **色图的选择**：
  - 数值只有大小之分，用**顺序色图**：一种色相由浅到深，或者由浅黄经绿到深蓝。本层两张按数据绘制的热力图用的是 Matplotlib 的 `YlGnBu` 和 `Blues`。
  - 数值有正负或者围绕一个中心，用**发散色图**：两端两种色相，中间是白或浅灰。
  - 彩虹色图（蓝 → 绿 → 黄 → 红）：本层里 EDA 工具导出的拥塞图、片上网络的流量图和一张散点图用的是它。它的明暗变化不均匀，印成黑白后顺序会乱，自己画图时不建议用。
- **类别型的二维数据**（每个位置是几种类别之一）不需要色条，用几种区分度高的颜色加图例即可。

### 图

<p align="center"><a href="svg/speedup_heatmap_grid__bramac2023.svg"><img src="svg/speedup_heatmap_grid__bramac2023.svg" width="420" alt="加速比随矩阵尺寸的变化（2×3 热力图）"></a></p>

> **加速比随矩阵尺寸的变化（2×3 热力图）** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 11 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：BRAMAC 相对两种已有方案的加速比，随矩阵的行数、列数变化。两行三列共六张热力图：三列是 2、4、8 位精度，两行是两种计算方式。全部共用底部一条横向色条（由浅黄经绿到深蓝），色条下面写明这个量是什么。两个参数同时扫描时，热力图比一堆折线清楚。  
> 图型：热力图 · 用途：性能对比, 随参数的趋势 · 绘图工具：Inkscape  
> 用色：颜色在图里内嵌的位图上，没有提取


**画法要点**

- **六张热力图共用一条色条**，所以六张图的颜色可以直接互相比较；色条横放在最下面，下方写明这个量的含义。
- 每张小图下面有自己的小标题；行、列两个参数的刻度在每张图上都写。
- 色图由浅黄到深蓝，数值越大颜色越深，印成黑白后顺序仍然对。

<p align="center"><a href="svg/network_traffic_heat_on_topology__gemini2024.svg"><img src="svg/network_traffic_heat_on_topology__gemini2024.svg" width="500" alt="片上网络流量热图（画在拓扑上）"></a></p>

> **片上网络流量热图（画在拓扑上）** — Jingwei Cai et al., *Gemini: Mapping and Architecture Co-exploration for Large-scale DNN Chiplet Accelerators*, **HPCA 2024**，原图 Fig. 9 · [arXiv:2312.16436](https://arxiv.org/abs/2312.16436) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：把流量热力图直接画在片上网络的拓扑上：方块是计算核，里面的数字是它执行的层；核与核之间连线的颜色是这条链路上的流量，色条在左上角。左边是 Tangram 的映射方案，右边是 Gemini 的，左图里几条红色的链路在右图里不见了。左下角的小图是三层之间的数据依赖和数据量。  
> 图型：热力图 · 用途：负载特征与动机, 性能对比 · 绘图工具：PowerPoint  
> 用色：颜色在图里内嵌的位图上，没有提取


<p align="center"><a href="svg/best_dataflow_per_layer_dots__flexagon2023.svg"><img src="svg/best_dataflow_per_layer_dots__flexagon2023.svg" width="500" alt="每一层最优的数据流（点阵图）"></a></p>

> **每一层最优的数据流（点阵图）** — Francisco Muñoz-Martínez et al., *Flexagon: A Multi-Dataflow Sparse-Sparse Matrix Multiplication Accelerator for Efficient DNN Processing*, **ASPLOS 2023**，原图 Fig. 1 · [arXiv:2301.10852](https://arxiv.org/abs/2301.10852) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：八个 DNN 模型的每一层用哪种数据流最快。每个模型一行，每层一个空心圆点，颜色表示内积（蓝）、外积（橙）还是 Gustavson（绿）。同一行里几种颜色交替出现，说明没有哪一种数据流在所有层上都最好，这就是论文的出发点。行的长短就是模型的层数。  
> 图型：点阵图 · 用途：负载特征与动机 · 绘图工具：cairo  
> 用色：<img src="palette/best_dataflow_per_layer_dots__flexagon2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/decision_surface_contours__polylut2023.svg"><img src="svg/decision_surface_contours__polylut2023.svg" width="500" alt="神经元输出的等高线图（分段多项式）"></a></p>

> **神经元输出的等高线图（分段多项式）** — Marta Andronic, George A. Constantinides, *PolyLUT: Learning Piecewise Polynomials for Ultra-Low Latency FPGA LUT-based Inference*, **FPT 2023**，原图 Fig. 3b · [arXiv:2309.02334](https://arxiv.org/abs/2309.02334) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：用分段多项式神经元给双螺旋数据分类。每张小图是一个神经元输出的等高线填色图，叠上黑、红两类训练样本；小图之间用箭头连成网络的结构：前两层各两个神经元，最后一个输出。红、白、灰的发散色图把输出值分成两边。  
> 图型：等高线图 · 用途：算法过程 · 绘图工具：Chromium 导出（draw.io 桌面版等）  
> 用色：颜色在图里内嵌的位图上，没有提取


---

## 6.10 消融：一步一步加上去

### 知识要点

- **消融要回答的是每一项优化各贡献了多少**。画法的关键是让“顺序”和“每一步的增量”看得见。
- 常见的三种画法：
  - **阶梯式**：每组里从基线开始，每加一项优化多一根柱子，按叠加的顺序从左到右排，颜色由深到浅。
  - **逐步式**：每一步占一行（或一根柱子），用箭头把相邻两步连起来，箭头上写这一步的增量。
  - **双指标**：一步优化同时影响两个指标（如资源和精度）时，一个画柱、一个画线，或者左右对称地各画一排横条。
- 中间某一步让指标变差（之后又被别的步骤补回来）是正常的，照实画出来。

### 图

<p align="center"><a href="svg/ablation_ladder_sequential_blues__sparta2027.svg"><img src="svg/ablation_ladder_sequential_blues__sparta2027.svg" width="500" alt="累加式延迟消融（同色由深到浅）"></a></p>

> **累加式延迟消融（同色由深到浅）** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 21 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：累加式消融：从基线开始，依次加上零值跳过、Top-k 页选择器、直方图 Top-p 引擎，端到端延迟逐步下降。四根柱子用同一种蓝色由深到浅，顺序就是优化叠加的顺序。12 组数据（四个模型各三个数据集）的台阶形状几乎一样。注意纵轴从 0.4 起。  
> 图型：分组柱状图 · 用途：消融 · 绘图工具：Matplotlib  
> 用色：<img src="palette/ablation_ladder_sequential_blues__sparta2027.svg" height="28" alt="palette">


**画法要点**

- **同一种蓝色由深到浅**表示优化逐项叠加，图例里除了基线，每一项前面都加一个“+”号。
- 12 组数据每组都是同样的四级台阶，读者看第一组就明白，剩下的只需要扫一眼确认规律一致。
- 模型之间用竖虚线隔开，横轴两级标签。

<p align="center"><a href="svg/ablation_bars_gain_arrows__vitality2023.svg"><img src="svg/ablation_bars_gain_arrows__vitality2023.svg" width="500" alt="训练方案消融（柱 + 增益箭头）"></a></p>

> **训练方案消融（柱 + 增益箭头）** — Jyotikrishna Dass et al., *ViTALiTy: Unifying Low-rank and Sparse Approximation for Vision Transformer Acceleration with a Linear Taylor Attention*, **HPCA 2023**，原图 Fig. 13 · [arXiv:2211.05109](https://arxiv.org/abs/2211.05109) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：七种训练方案在 DeiT-Tiny 上的精度。每根柱子一种颜色，柱顶写数值。绿色箭头从一根柱子指向另一根，旁边用绿色粗体写这一步涨了多少（+43.7%、+1.2%、+1.3%）；紫色虚线箭头把两个精度相同的方案连起来。每一步贡献多少，不用读者自己做减法。注意纵轴从 20 起。  
> 图型：简单柱状图 · 用途：消融, 精度与质量 · 绘图工具：Chromium 导出（draw.io 桌面版等）  
> 用色：<img src="palette/ablation_bars_gain_arrows__vitality2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/ablation_dsp_bars_accuracy_lines__hgpipe2024.svg"><img src="svg/ablation_dsp_bars_accuracy_lines__hgpipe2024.svg" width="500" alt="逐步优化的 DSP 用量与精度（横向柱 + 折线）"></a></p>

> **逐步优化的 DSP 用量与精度（横向柱 + 折线）** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 11 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：逐步加上各项查找表优化之后，DSP 用量和精度怎么变。从上到下每行是一步优化；紫色横条是 DSP 个数（读上方的横轴），蓝、红两条折线是 4 位和 3 位量化的精度（读下方的横轴），条的末端和每个点旁都写出数值。DSP 从一万多个降到 312 个，精度在中间掉下去，又被后面几步找回来。  
> 图型：柱线组合图 · 用途：消融, 精度与质量, 面积与资源 · 绘图工具：Matplotlib  
> 用色：<img src="palette/ablation_dsp_bars_accuracy_lines__hgpipe2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/ablation_mirrored_bars__ouroboros2026.svg"><img src="svg/ablation_mirrored_bars__ouroboros2026.svg" width="760" alt="逐项消融：能耗与吞吐（对称横向柱）"></a></p>

> **逐项消融：能耗与吞吐（对称横向柱）** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 15 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：逐项消融，一次看两个指标：每个小面板中间一列写步骤（基线、加晶圆级集成、加存内计算等），左边的横条是归一化能耗（越短越好），右边的横条是归一化吞吐（越长越好），像一对翅膀。虚线阶梯把相邻两步连起来并写出倍数。八个面板是两个模型乘四种负载设置。  
> 图型：简单柱状图 · 用途：消融 · 绘图工具：Inkscape  
> 用色：<img src="palette/ablation_mirrored_bars__ouroboros2026.svg" height="28" alt="palette">


柱 + 箱线图的消融见 6.4 的 [面积与精度的消融](svg/area_bars_accuracy_boxplots__neuralutassemble2025.svg)，只用箱线图的见 6.8 的 [有无跳连的精度分布](svg/accuracy_boxplots_ablation__neuralut2024.svg)。

---

## 6.11 时间与过程

### 知识要点

- **时间线**：横轴是时间（周期数），每行一个部件或一个任务，色块的左右边界是起止时间。用来说明先后顺序、并行和重叠。
- 和第 1 层里的波形图、流水时序表的区别：那些是示意，这里的时间是仿真或实测出来的，横轴有刻度或者标了周期数。
- **堆叠面积图**：横轴是时间或序号，纵轴的总高是总量，各层是组成部分。只有横轴是有顺序的量时才用。

### 图

<p align="center"><a href="svg/pipeline_timing_trace__hgpipe2024.svg"><img src="svg/pipeline_timing_trace__hgpipe2024.svg" width="500" alt="流水线各模块的实测时序"></a></p>

> **流水线各模块的实测时序** — Qingyu Guo et al., *HG-PIPE: Vision Transformer Acceleration with Hybrid-Grained Pipeline*, **ICCAD 2024**，原图 Fig. 12 · [arXiv:2407.17879](https://arxiv.org/abs/2407.17879) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：流水线各模块处理连续几张图像的时序，根据仿真结果画成。每行一个模块，橙、绿、蓝三种底色分别是第 1、2、3 张图像；虚线双向箭头上写周期数。最上面的花括号给出稳定后相邻两张图像的间隔，最下面的花括号给出一张图像从进到出的总延迟。draw.io 绘制。  
> 图型：时间线 · 用途：运行时行为 · 绘图工具：draw.io  
> 用色：<img src="palette/pipeline_timing_trace__hgpipe2024.svg" height="28" alt="palette">


**画法要点**

- **颜色表示数据，行表示模块**：同一张图像在各个模块里用同一种底色，顺着颜色就能追出一张图像从进到出的路径。
- 每一段的周期数写在虚线双向箭头中间；最关键的两个数（稳定后的间隔、总延迟）用花括号单独标在图的上下两侧，数值加粗。
- 中间省略的模块用一行省略号表示。

<p align="center"><a href="svg/speedup_bars_stage_timeline__sparta2027.svg"><img src="svg/speedup_bars_stage_timeline__sparta2027.svg" width="500" alt="注意力加速比与阶段时间线"></a></p>

> **注意力加速比与阶段时间线** — Yanzhen Zhou et al., *SPARTA: A Sparse Ternary LLM Accelerator with Adaptive Attention and Unified Datapath for Long-Context Edge Inference*, **HPCA 2027**，原图 Fig. 16 · [arXiv:2610.34824](https://arxiv.org/abs/2610.34824) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：(a) 稠密注意力和本文设计的归一化周期数，浅蓝、深蓝两根柱，深色柱旁用粗体写出加速倍数。(b) 一次解码里各阶段的时间线：横轴是周期数，每行一个部件，色块的起止就是这个阶段的起止时间，块里写阶段名。上下两行的色块在时间上有重叠，说明两个部件在并行工作。  
> 图型：分组柱状图, 时间线 · 用途：性能对比, 运行时行为 · 绘图工具：Matplotlib  
> 用色：<img src="palette/speedup_bars_stage_timeline__sparta2027.svg" height="28" alt="palette">


<p align="center"><a href="svg/latency_telemetry_stacked_area__radsim2022.svg"><img src="svg/latency_telemetry_stacked_area__radsim2022.svg" width="500" alt="片上网络延迟遥测（柱线图 + 堆叠面积图）"></a></p>

> **片上网络延迟遥测（柱线图 + 堆叠面积图）** — Andrew Boutros, Eriko Nurvitadhi, Vaughn Betz, *RAD-Sim: Rapid Architecture Exploration for Novel Reconfigurable Acceleration Devices*, **FPL 2022**，原图 Fig. 4 · [arXiv:2301.04767](https://arxiv.org/abs/2301.04767) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：仿真器 RAD-Sim 输出的两种可视化，横轴都是事务编号。(a) 蓝柱是经过的路由器跳数（左轴），红线是通信延迟（右轴），两者同步起伏。(b) 堆叠面积图把延迟拆成三部分：注入适配器、片上网络、弹出适配器，哪一部分占大头一目了然。衬线字体。  
> 图型：柱线组合图, 堆叠面积图 · 用途：运行时行为, 构成分解 · 绘图工具：Inkscape  
> 用色：<img src="palette/latency_telemetry_stacked_area__radsim2022.svg" height="28" alt="palette">


---

## 6.12 物理实现与实测

### 知识要点

- **版图 / 布局图**：证明设计真的布得下、跑得通。光放一张截图读者看不出什么，要在上面圈出模块、写上名字、标出尺寸。
- **版图配表格**：FPGA 论文常把布局截图和资源占用表放在一起，表格里的色块充当图例。
- **芯片显微照片配规格表**：芯片论文的标准配图。照片上用框和文字标出各模块，旁边的表列出工艺、面积、电压、频率、功耗和能效。
- **Shmoo 图**：横轴电压、纵轴频率，每个格子表示这个工作点能不能正常工作（通过 / 不通过两种颜色）。用来说明芯片的工作范围。
- **拥塞图**：EDA 工具导出的热图，颜色表示布线资源的紧张程度。
- 这一类图的主体往往是位图（截图、照片），标注是矢量。本层收的几张都在出处里标了“含位图”。

### 图

<p align="center"><a href="svg/fpga_layout_resource_table__dfx2022.svg"><img src="svg/fpga_layout_resource_table__dfx2022.svg" width="500" alt="FPGA 布局图与资源占用表"></a></p>

> **FPGA 布局图与资源占用表** — Seongmin Hong et al., *DFX: A Low-latency Multi-FPGA Appliance for Accelerating Transformer-based Text Generation*, **MICRO 2022**，原图 Fig. 13 · [arXiv:2209.10797](https://arxiv.org/abs/2209.10797) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：一块 Alveo U280 布局布线之后的版图截图，旁边是各模块的资源占用表。表格第一列每个模块名前有一个小色块，颜色和版图里一致，所以表格同时充当了图例。版图上标出三个 SLR 区域和底部的 HBM。版图部分是位图。  
> 图型：版图与照片, 表格 · 用途：物理实现与实测 · 绘图工具：Excel  
> 用色：<img src="palette/fpga_layout_resource_table__dfx2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/floorplan_visualization__rapidlayout2020.svg"><img src="svg/floorplan_visualization__rapidlayout2020.svg" width="500" alt="重复区域的布局可视化"></a></p>

> **重复区域的布局可视化** — Niansong Zhang, Xiang Chen, Nachiket Kapre, *RapidLayout: Fast Hard Block Placement of FPGA-optimized Systolic Arrays using Evolutionary Algorithms*, **FPL 2020**，原图 Fig. 5 · [arXiv:2002.06998](https://arxiv.org/abs/2002.06998) · [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0)  
> **讲解**：一个重复区域里 80 个卷积块的布局，是用绘图库按坐标画出来的，不是截图：竖条是器件上的硬核列（不同颜色是不同种类的硬核），半透明的灰色多边形是各个卷积块占的范围。左下角黑线圈出的是单个卷积块的范围，用来对比尺度。横纵轴是器件坐标。  
> 图型：版图与照片 · 用途：物理实现与实测 · 绘图工具：Matplotlib  
> 用色：<img src="palette/floorplan_visualization__rapidlayout2020.svg" height="28" alt="palette">


<p align="center"><a href="svg/hierarchical_layout_zoom__terapool2026.svg"><img src="svg/hierarchical_layout_zoom__terapool2026.svg" width="760" alt="逐级放大的布局布线版图"></a></p>

> **逐级放大的布局布线版图** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 10 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：布局布线后的版图，由小到大三级：一个 Tile、一个子组（8 个 Tile）、整个集群。相邻两级之间用粗虚线连接被放大的区域。版图上用彩色曲线圈出各模块并写上名字（核、浮点单元、交叉开关、存储），用双向箭头标出实际尺寸。版图本身是位图，标注是矢量。  
> 图型：版图与照片 · 用途：物理实现与实测 · 绘图工具：macOS 导出（Quartz）  
> 用色：颜色在图里内嵌的位图上，没有提取


**画法要点**

- **三级版图从左到右逐级放大**，相邻两级之间用粗虚线把被放大的区域和放大后的图连起来。和第 4 层里分层放大的框图是同一个思路。
- 模块用彩色曲线沿着实际轮廓圈出来，名字直接写在版图上，字要够大、够粗，压在深色的版图上才看得清。
- 尺寸用带端点的双向箭头标在版图外侧。

<p align="center"><a href="svg/routing_congestion_maps__terapool2026.svg"><img src="svg/routing_congestion_maps__terapool2026.svg" width="500" alt="不同规模下的布线拥塞图"></a></p>

> **不同规模下的布线拥塞图** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 3 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：对数级交叉开关互连的规模从 256 增大到 4096 时的布线拥塞图，八张从 EDA 工具导出的热图排成两行。顶部一条色条说明颜色的含义：越红表示溢出的布线轨道越多。规模到 3072 以后整片变红，也就是布不通了。每张图左上角直接写规模。图是位图。  
> 图型：版图与照片, 热力图 · 用途：物理实现与实测 · 绘图工具：draw.io  
> 用色：颜色在图里内嵌的位图上，没有提取


<p align="center"><a href="svg/chip_micrograph_spec_table__gemmchip2026.svg"><img src="svg/chip_micrograph_spec_table__gemmchip2026.svg" width="500" alt="芯片显微照片与规格表"></a></p>

> **芯片显微照片与规格表** — Xiaoling Yi et al., *A 16 nm 1.60TOPS/W High Utilization DNN Accelerator with 3D Spatial Data Reuse and Efficient Shared Memory Access*, **ISCAS 2026**，原图 Fig. 5 · [arXiv:2602.11357](https://arxiv.org/abs/2602.11357) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：芯片论文的标准配图：左边是芯片显微照片，上面叠加线框和文字标出各模块的位置（共享数据存储、数据流控制器、RISC-V 核、GEMM 核等）；右边是规格表，列出工艺、核心面积、电压、频率、片上存储、功耗、能效和面积效率。照片是位图。  
> 图型：版图与照片, 表格 · 用途：物理实现与实测 · 绘图工具：draw.io  
> 用色：<img src="palette/chip_micrograph_spec_table__gemmchip2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/shmoo_and_measured_efficiency__gemmchip2026.svg"><img src="svg/shmoo_and_measured_efficiency__gemmchip2026.svg" width="500" alt="Shmoo 图与实测能效"></a></p>

> **Shmoo 图与实测能效** — Xiaoling Yi et al., *A 16 nm 1.60TOPS/W High Utilization DNN Accelerator with 3D Spatial Data Reuse and Efficient Shared Memory Access*, **ISCAS 2026**，原图 Fig. 7 · [arXiv:2602.11357](https://arxiv.org/abs/2602.11357) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：芯片实测的四张小图。(a) Shmoo 图：横轴电压、纵轴频率，绿色格子表示这个工作点能正常运行，红色表示不能。(b) 能效和面积效率随电压的变化，双轴折线，左轴红、右轴蓝，轴标题与线同色。(c) 不同稀疏度和翻转率下的能效。(d) 不同矩阵尺寸下的能效。子图编号写在各自左下角。  
> 图型：Shmoo 图, 折线图, 简单柱状图 · 用途：物理实现与实测, 能耗与能效 · 绘图工具：Inkscape  
> 用色：<img src="palette/shmoo_and_measured_efficiency__gemmchip2026.svg" height="28" alt="palette">


---

## 6.13 配色

### 数据

把每张图矢量部分用到的颜色，和常见绘图工具的默认色板逐一比对（方法同 [PALETTES.md](../PALETTES.md)，结果图另外多比对了一组数据绘图工具的色板）：

| 配色体系 | 作为主色板的图（命中一半以上的彩色） | 至少用到其中一种颜色的图 |
|---|---:|---:|
| 自己调的颜色 / 未识别 | 61 | — |
| CSS / X11 颜色名 | 26 | 43 |
| Matplotlib tab10/tab20 | 10 | 15 |
| 颜色在内嵌的位图里（提取不到） | 9 | — |
| Office 2013+ 主题色 | 5 | 14 |
| 纯黑白灰 | 5 | — |
| Google Docs/Slides 调色板 | 2 | 8 |
| MATLAB 默认色 | 2 | 2 |
| Office 2007-2010 主题色 | 2 | 2 |
| ColorBrewer 定性色 | 1 | 15 |
| draw.io 默认色 | 1 | 4 |
| 纯色（TikZ/xcolor/HTML 基本色） | 0 | 36 |
| Office 标准色 | 0 | 29 |
| Matplotlib tab20b/tab20c | 0 | 2 |


| 一张图里的彩色数 | 图数 |
|---|---:|
| 1–2 种 | 26 |
| 3–4 种 | 42 |
| 5–6 种 | 20 |
| 7–10 种 | 13 |
| 10 种以上 | 9 |
| 没有彩色（纯黑白灰） | 5 |
| 颜色在内嵌的位图里（提取不到） | 9 |


- **一半的图用的是作者自己调的颜色**，认不出属于哪套色板。结构图里能认出色板的主要是 draw.io 和 Office 的默认色，结果图里换成了另外两类：
  - **直接写颜色名**：在绘图代码里写 `red`、`blue`、`orange`、`forestgreen`、`lightcoral` 这样的名字。“CSS / X11 颜色名”那一行就是这种情况。
  - **Matplotlib 的默认十色**（`tab10`）：不指定颜色时自动轮换的那一组。
- **一张图里的颜色很少**：一半以上的图只用了不超过 4 种彩色。
- 下面是在三篇以上论文里都出现过的颜色（每张图只计它用得最多的 12 种）：

| 颜色 | 是什么 | 用到它的论文 | 用到它的图 |
|---|---|---:|---:|
| `#FF0000` | 纯红 | 15 | 24 |
| `#0000FF` | 纯蓝 | 11 | 12 |
| `#1F77B4` | Matplotlib 默认色 1（蓝） | 8 | 13 |
| `#FF7F0E` | Matplotlib 默认色 2（橙） | 7 | 9 |
| `#D62728` | Matplotlib 默认色 4（红） | 6 | 8 |
| `#2CA02C` | Matplotlib 默认色 3（绿） | 5 | 7 |
| `#9467BD` | Matplotlib 默认色 5（紫） | 5 | 6 |
| `#008000` | CSS 的 green | 5 | 5 |
| `#228B22` | CSS 的 forestgreen | 3 | 4 |
| `#B22222` | CSS 的 firebrick | 3 | 3 |
| `#F08080` | CSS 的 lightcoral | 3 | 3 |


排在前面的是纯红、纯蓝和 Matplotlib 默认色的前几个。纯红多半用在参照线、门槛线和强调文字上，而不是用来画数据。除此之外，不同论文之间很少有共用的颜色，各用各的。

### 几套可以直接用的配色

都取自本层的原图，色值是从 SVG 里读出来的。

**A. 两到三个系列：Matplotlib 默认色的前几个**

| 顺序 | 色值 | 例图 |
|---|---|---|
| 1 蓝 | `#1F77B4` | [22 个负载上的加速比](svg/speedup_log_bars_many_workloads__tailors2023.svg) |
| 2 橙 | `#FF7F0E` | 同上 |
| 3 绿 | `#2CA02C` | [各优化手段的周期数](svg/cycles_loglog_lines_shared_legend__sam2023.svg) |
| 4 红 | `#D62728` | 同上 |
| 5 紫 | `#9467BD` | 同上 |

不用改任何设置就是这一套，读者也最熟悉。缺点是每篇论文都长一个样。

**B. 低饱和的浅色加黑色描边**

| 用途 | 色值 | 例图 |
|---|---|---|
| 三个系列 | `#96BBF5` `#F5A19C` `#8CCD8C` | [ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg) |
| 五个系列 | `#ABC6E4` `#C39398` `#FCDABA` `#A7D2BA` `#D0CADE` | [五个系统的归一化吞吐](svg/throughput_bars_five_systems__ouroboros2026.svg) |
| 六个部件（饼图） | `#B7A6C7` `#E8C38C` `#B9C18E` `#85B293` `#8EBCBB` `#A3BDD8` | [面积与功耗分解](svg/area_power_breakdown_labeled_pies__sparta2027.svg) |

大面积的柱子和扇区用浅色不刺眼，柱顶的黑字也压得住。

**C. 同一色相的深浅：有顺序的系列**

| 用途 | 色值（由深到浅） | 例图 |
|---|---|---|
| 累加式消融 | `#5B8FBE` `#86A5C4` `#C1D7EF` `#E0EDF8` | [累加式延迟消融](svg/ablation_ladder_sequential_blues__sparta2027.svg) |
| 同一家族的四个方案 | `#294358` `#2F677F` `#57B6DF` `#B2DEEF` | [加法器综合算法的验证](svg/cad_validation_sequential_bars__doubleduty2025.svg) |
| 三档有序的类别 | `#004A6B` `#517FA1` `#94BAD9` | [硬核列密度对频率和线长的影响](svg/arch_density_sequential_bars__koios2021.svg) |

**D. 配对色：同一设计的两个配置**

| 用途 | 色值 | 例图 |
|---|---|---|
| 两对加两个基线 | 浅红 `#FECDC9` / 红 `#EC2B2B`，浅蓝 `#A2D5F2` / 蓝 `#1F46FD`，两个基线用黑和灰 | [归一化能量延迟积对比](svg/edp_paired_color_bars__tasd2025.svg) |
| 四对 | 蓝 `#6699FF` / `#1E57CC`，青 `#45CCB0` / `#37A38D`，紫 `#9775CA` / `#795EA2`，红 `#C83737` / `#A02C2C` | [各互连拓扑的相对性能](svg/relative_performance_paired_shades__mempool2021.svg) |

**E. 颜色 + 纹理：印成黑白也分得开**

| 系列 | 颜色 | 纹理 | 例图 |
|---|---|---|---|
| A | 灰 `#A0B1BA` | 实心 | [各代 NPU 的能效](svg/energy_efficiency_color_hatch_log_panels__regate2025.svg) |
| B | 蓝 `#3C93C2` | 横线 | 同上 |
| C | 浅青 `#9EC9C2` | 斜线 | 同上 |
| D | 深蓝 `#0000AA` | 反斜线 | 同上 |

四种颜色的明暗本身就不一样，再加上纹理，是这批图里对黑白打印和色觉障碍最稳妥的一套。只画纹理线、不填底色的做法见 [峰值吞吐按资源分解](svg/throughput_hatched_stack_panels__bramac2023.svg)：`#F08080`、`#00BFFF`、`#90EE90`。

**F. 纯灰度**

黑 `#000000`、深灰 `#404040`、中灰 `#7F7F7F`、浅灰 `#BFBFBF`、白 `#FFFFFF`，最多五档，相邻两根柱子的明暗要错开。例图：[延迟对比](svg/latency_grayscale_log_bars__matcha2022.svg)、[面积与延迟分解](svg/area_delay_breakdown_grayscale_pies__bramac2023.svg)。

### 用色规则

1. **一种设计在全文所有图里用同一种颜色**（和同一种纹理、同一种标记）。读者在第一张图里记住“深蓝斜线是 D”，后面十几张图都不用再看图例。[各代 NPU 的能效](svg/energy_efficiency_color_hatch_log_panels__regate2025.svg) 和 [脉动阵列的时间利用率](svg/utilization_bars_value_labels__regate2025.svg) 出自同一篇论文，可以对照。
2. **只给要强调的对象上色，其余用灰色。** 自己的设计用蓝色、别人的全灰：[面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg)；最优的那一根柱子染红：[碳排放随器件寿命的变化](svg/carbon_vs_lifespan_highlight_optimum__regate2025.svg)。
3. **有顺序的系列用同一色相的深浅，没有顺序的类别才用不同色相。** 见上面的 C 组。
4. **成对的系列用配对色。** 见上面的 D 组。
5. **基线和外部参照用黑、灰。** 稠密基线用黑色：[归一化能量延迟积对比](svg/edp_paired_color_bars__tasd2025.svg)；商用工具的结果用灰色：[加法器综合算法的验证](svg/cad_validation_sequential_bars__doubleduty2025.svg)。
6. **红色留给参照线、门槛和结论。** 基线、目标值画成红色虚线，要读者记住的数字和一句话的结论用红色粗体。数据本身尽量不用纯红。
7. **次要的量用浅灰。** 作背景的代价柱：[参数敏感性](svg/throughput_line_over_cost_bars__sparta2027.svg)；全部候选设计的散点：[各数据流的 Pareto 前沿](svg/pareto_fronts_segmented_loglog__accelcim2026.svg)。
8. **类别多于六七种时不要再加颜色**，改用“色系分大类 + 纹理分小类”：[能耗分解：静态与动态](svg/energy_breakdown_static_dynamic_stack__regate2025.svg)。
9. **双轴图里，轴的颜色跟着数据走。** [吞吐与能耗随阈值的变化](svg/dual_axis_lines_colored_axes__ouroboros2026.svg)。
10. **连续的量用顺序色图，并配色条。** 见 6.9。

---

## 6.14 样式约定

下面两张表只统计本层收录的图，每张图都是逐张看过之后标注的（标注写在 `catalog/charts.txt` 里）。

| 做法 | 是什么 | 用到的图（共 124 张） | 占比 | 例图 |
|---|---|---:|---:|---|
| 小多图 | 几个面板并排，每个面板一组条件 | 46 | 37% | [ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg)、[ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg) |
| 标数值 | 在柱顶、点旁或段内直接写数值或倍数 | 39 | 31% | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[错误率与资源的 Pareto 前沿](svg/error_vs_luts_pareto_steps__polylut2023.svg) |
| 图内标注 | 图里有文字、箭头或色带说明 | 34 | 27% | [精度随层数的变化](svg/accuracy_vs_layers_annotated_lines__polylut2023.svg)、[错误率与资源的 Pareto 前沿](svg/error_vs_luts_pareto_steps__polylut2023.svg) |
| 不从零起 | 数值轴的起点不是 0 | 23 | 19% | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[最高频率的范围](svg/fmax_range_plot__kratos2024.svg) |
| 归一化 | 数值除以基线，基线为 1 | 21 | 17% | [ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg)、[ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg) |
| 参照线 | 画一条线表示基线、目标或门槛 | 20 | 16% | [ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg)、[精度随层数的变化](svg/accuracy_vs_layers_annotated_lines__polylut2023.svg) |
| 双轴 | 左右两根数值轴 | 20 | 16% | [面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg)、[位宽扫描：时间柱 + 周期数线](svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg) |
| 双重编码 | 同一系列用两种手段区分（颜色 + 纹理 / 标记 / 线型） | 20 | 16% | [ADP 随 LUT 大小的变化](svg/adp_vs_lut_size_lines__kratos2024.svg)、[频率随阵列规模的变化](svg/frequency_broken_axis_lines__sst2025.svg) |
| 共用图例 | 几个面板共用一个图例 | 17 | 14% | [ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg)、[最高频率的范围](svg/fmax_range_plot__kratos2024.svg) |
| 对数轴 | 数值轴用对数刻度 | 14 | 11% | [面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg)、[与 GPU 的延迟对比](svg/latency_log_bars_value_labels__dfx2022.svg) |
| 两级横轴 | 横轴标签分两级 | 13 | 10% | [与 GPU 的延迟对比](svg/latency_log_bars_value_labels__dfx2022.svg)、[各模型各位宽的加速比](svg/speedup_hatched_bars_two_level_axis__m4bram2023.svg) |
| 同色深浅 | 有顺序的系列用同一色相的深浅 | 12 | 10% | [硬核列密度对频率和线长的影响](svg/arch_density_sequential_bars__koios2021.svg)、[加法器综合算法的验证](svg/cad_validation_sequential_bars__doubleduty2025.svg) |
| 纹理 | 柱子用斜线、网格等纹理填充 | 10 | 8% | [三种加法器的延迟、面积与功耗](svg/adder_delay_lines_area_power_bars__bramac2023.svg)、[峰值吞吐按资源分解](svg/throughput_hatched_stack_panels__bramac2023.svg) |
| 平均值组 | 最后一组是平均值或几何平均 | 9 | 7% | [各基准上的加速比](svg/speedup_bars_baseline_geomean__comefa2022.svg)、[与 GPU 的延迟对比](svg/latency_log_bars_value_labels__dfx2022.svg) |
| 横向 | 柱子横着画 | 9 | 7% | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[运算量占比与延迟占比](svg/ops_vs_latency_share_linked_bars__dfx2022.svg) |
| 灰度 | 全图没有彩色 | 5 | 4% | [延迟随输入 / 输出长度的变化](svg/latency_grayscale_stack_axis_arrow__dfx2022.svg)、[面积与延迟分解](svg/area_delay_breakdown_grayscale_pies__bramac2023.svg) |
| 色条 | 用色条表示第三个量 | 5 | 4% | [加速比随矩阵尺寸的变化](svg/speedup_heatmap_grid__bramac2023.svg)、[不同规模下的布线拥塞图](svg/routing_congestion_maps__terapool2026.svg) |
| 范围带 | 用半透明带表示波动范围 | 5 | 4% | [优化轨迹](svg/optimization_trajectories_mean_band__rlmul2025.svg)、[收敛曲线](svg/convergence_curves_bands__rapidlayout2020.svg) |
| 误差线 | 用竖线表示波动范围 | 5 | 4% | [最高频率的范围](svg/fmax_range_plot__kratos2024.svg)、[两套基准的指标范围与平均值](svg/benchmark_metric_ranges__koios2021.svg) |
| 轴线染色 | 轴的刻度和标题染成对应系列的颜色 | 5 | 4% | [吞吐与能耗随阈值的变化](svg/dual_axis_lines_colored_axes__ouroboros2026.svg)、[两种归一化能效](svg/dual_axis_bars_colored_axes__mixedprec2022.svg) |
| 断轴 | 轴中间断开 | 4 | 3% | [布线通道利用率分布对比](svg/channel_utilization_histogram_pair__doubleduty2025.svg)、[频率随阵列规模的变化](svg/frequency_broken_axis_lines__sst2025.svg) |
| 突出重点 | 只给要强调的对象上色，其余用灰色 | 4 | 3% | [错误率与资源的 Pareto 前沿](svg/error_vs_luts_pareto_steps__polylut2023.svg)、[面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg) |
| 配对色 | 成对的系列用同一色相的深浅两档 | 3 | 2% | [各互连拓扑的相对性能](svg/relative_performance_paired_shades__mempool2021.svg)、[逐指令能耗分解与 EDP](svg/instruction_energy_stack_edp_markers__terapool2026.svg) |
| 截断柱 | 超出上限的柱子截断并另写数值 | 2 | 2% | [四种构建方案的能耗、延迟与成本](svg/clipped_bars_brace_groups__gemini2024.svg)、[归一化能量延迟积对比](svg/edp_paired_color_bars__tasd2025.svg) |
| 局部放大 | 有局部放大的小图 | 1 | 1% | [块占用率的分布与累积分布](svg/occupancy_distribution_zoom_inset__tailors2023.svg) |
| 非线性轴 | 平方根等其他非线性刻度 | 1 | 1% | [八个模型上的加速比](svg/speedup_facet_bars__flexagon2023.svg) |


### 坐标轴

- **轴标题写清量和单位**：`Latency (ms)`、`Energy Efficiency (TOPS/W)`。归一化的量写明 Normalized，最好在图题里说明归一化到谁。
- **对数轴**用在跨两个数量级以上的数据上，刻度写成 10 的幂；按 2 的幂取值的参数（位宽、规模）在线性轴上等距排列，刻度写 2^7、2^8 或 16、32、64。
- **大数的写法**：`0.2M`、`10 k`、`1e6`，或者把量级写进轴标题（`Cycles (10^3)`）。
- **柱状图的数值轴从 0 起**；不从 0 起时画出参照线并标数值。折线图和散点图没有这个要求，轴的范围取数据的范围即可。
- **网格线**：只画水平的、浅灰或虚线，帮读者对刻度。很多图不画竖直网格线。
- **横轴标签太长**时斜排 30 到 45 度，或者竖排；再长就改成横向的条形图，让标签横着写。

### 图例

| 图例放在哪里 | 图数（共 124 张） | 占比 | 例图 |
|---|---:|---:|---|
| 绘图区上方（横排） | 40 | 32% | [ALM 用量随位宽和稀疏度的变化](svg/alm_vs_precision_small_multiples__kratos2024.svg)、[最高频率的范围](svg/fmax_range_plot__kratos2024.svg) |
| 绘图区里面的空白处 | 39 | 31% | [ALM 用量随稀疏度的变化](svg/alm_vs_sparsity_boxplots_trend__kratos2024.svg)、[面积延迟积与精度对比](svg/adp_bars_accuracy_line_highlight_ours__treelut2025.svg) |
| 没有图例（直接标在图形或坐标轴上） | 34 | 27% | [各打包方案的打包密度](svg/packing_density_horizontal_bars__sommer2022.svg)、[神经元输出的等高线图](svg/decision_surface_contours__polylut2023.svg) |
| 绘图区右侧 | 6 | 5% | [位宽扫描：时间柱 + 周期数线](svg/precision_sweep_bars_lines_outside_legend__comefa2022.svg)、[两套基准的指标范围与平均值](svg/benchmark_metric_ranges__koios2021.svg) |
| 绘图区下方 | 5 | 4% | [运算量占比与延迟占比](svg/ops_vs_latency_share_linked_bars__dfx2022.svg)、[各互连拓扑的相对性能](svg/relative_performance_paired_shades__mempool2021.svg) |


- **放在绘图区上方横排**和**放在绘图区里的空白处**各占三分之一，另有四分之一多的图根本没有图例。
- **多个面板共用一个图例**，放在所有面板的上方或下方，不要每个面板重复一遍。
- **能不用图例就不用**：把名字直接写在柱子下面、线旁边、扇区里。
- 图例里各项的顺序和图上的顺序一致（柱子从左到右、堆叠从下到上）。

### 标注

- **把要读者记住的数字写在图上**：倍数（2.1×）、百分比（+43.7%）、门槛值。用粗体，必要时用红色。
- **把结论写在图上**：一句话加一个箭头。本层收的图里有四分之一以上带这类说明性的标注。
- **差距用双向箭头标出来**：两根柱子之间、两条线之间、两条前沿之间。
- **参照线**：基线 1.0、目标频率、精度门槛、y = x。一般是虚线或点划线，颜色用红或黑。

### 多面板

- **小多图是用得最多的一种做法**：超过三分之一的图有两个以上的面板。
- 面板之间能共用纵轴就共用，只在最左边画刻度；范围差得太多时各画各的，并在标题或轴上写清楚。
- 子图编号 (a)、(b)、(c) 写在面板下方或左下角；也可以把编号和内容合成面板标题：`(a) KV traffic`。
- 通栏图一般横排三到五个面板，单栏图横排两个或上下排两三个。

### 尺寸

- **单栏图的宽高比多在 1.7:1 到 2.5:1 之间**，中间值约 2:1；通栏图多在 2.4:1 到 4.6:1 之间，中间值约 3.4:1。结果图通常比结构图扁。
- 结果图里通栏排版的只有一成多。通栏主要留给两种情况：几十组柱子排在一根横轴上，或者四五个面板横排。
- 画图时就按最终的栏宽（双栏排版的单栏约 8.5 到 9 cm，通栏约 18 cm）设定图的尺寸，字号才不会在缩放后变得太小。

### 字体

| 字体 | 用到它的图（共 99 张带内嵌字体信息） |
|---|---:|
| DejaVu Sans（Matplotlib 默认） | 31 |
| Arial / Helvetica 系 | 30 |
| Calibri | 18 |
| Computer Modern / Latin Modern 等 LaTeX 字体 | 10 |
| Times 系 | 7 |
| Cambria / Cambria Math | 1 |
| 其他 | 11 |

内嵌了 **Type 3 字体**的有 30 张（30%），按导出软件分：Matplotlib 30。


- **DejaVu Sans 是 Matplotlib 自带的默认字体**，不改设置画出来就是它。想和正文一致，可以改成 Arial / Helvetica（无衬线）或 Times（衬线），或者让 Matplotlib 用 LaTeX 排字。
- **Type 3 字体的问题**：Matplotlib 默认把字体以 Type 3 的形式嵌进 PDF。本层带字体信息的图里有三成是这样，全部出自 Matplotlib。不少会议和期刊的定稿检查不接受 Type 3 字体。在画图脚本开头加一行 `plt.rcParams['pdf.fonttype'] = 42`，就会改成嵌入 TrueType 字体。
- 用 pgfplots 画的图不存在字体不一致的问题，字体、字号和正文是同一套。
- 轴标题、图例、刻度的字号最好只有两三档；要强调的面板标题和数字加粗。

---

## 6.15 画结果图之前的检查清单

1. **这张图回答的是哪一个问题？** 说不出来就先别画。说得出来，就把这句话写进图题，最好也写在图上。
2. **图型选对了吗？** 对照 6.2 的表：类别用柱，有顺序的量用线，两个指标用散点。
3. **基线在哪里？** 归一化的图画出 1.0 的参照线；和别人比的图把基线排在最左或者用黑、灰色。
4. **平均值有吗？** 多个基准的对比图最后加一组几何平均。
5. **数值轴从 0 起吗？** 柱状图不从 0 起就要标数值、画参照线。
6. **要不要对数轴？** 数据跨两个数量级以上就用，并在柱顶标数值。
7. **最重要的数字标出来了吗？** 倍数、百分比、门槛，用粗体写在图上。
8. **颜色不超过四到六种吗？** 多了就按 6.13 的办法：配对色、同色深浅、或者加纹理。
9. **自己的设计一眼找得到吗？** 排在最右、用最醒目的颜色，或者把别人的全部画成灰色。
10. **印成黑白还分得开吗？** 系列之间除了颜色还有没有别的区别：纹理、标记形状、线型、明暗。
11. **全文的图用的是同一套颜色和顺序吗？** 同一个设计在每张图里的颜色、纹理、位置都一样。
12. **图例放对地方了吗？** 优先放在绘图区上方横排，多个面板共用一个；能直接标注就不用图例。
13. **轴标题有单位吗？** 越高越好还是越低越好不明显时，加一个箭头。
14. **字够大吗？** 按最终栏宽出图，缩到栏宽后最小的字仍然看得清。
15. **导出的是矢量 PDF 吗？字体嵌进去了吗？** 用 Matplotlib 时记得把 `pdf.fonttype` 设成 42。

---

## 本层还缺什么

- **没收进来的结果图**：260 张里收了 124 张，其余 136 张的图号、图型和用途都记在 `catalog/result_figures.tsv` 里。没收的原因见 6.1。
- **这 51 篇论文里没有出现的图型**：雷达图、桑基图、瀑布图。它们在硬件论文里本来就少见。
- **只有位图的结果图**：有 9 个图文件是 PNG / JPG，按本库“只收矢量原图”的原则没有收。
- **图号**：本层的图号用 arXiv 上编译好的 PDF 核对过，和正式出版的版本仍可能有出入。
- 许可的限制和前五层一样：只有 CC 许可的论文能收，所以很多经典论文的结果图不在这里。
