# 顶刊顶会结构图的画法与配色总结

这份总结只基于本仓库第 1–5 层收录的 157 张**结构图**（51 篇论文，FPGA / FCCM / FPL / FPT / DAC / ICCAD / ISCA / MICRO / HPCA / ASPLOS / IEEE TC / TVLSI / ACM TRETS 等）。
每条结论后面都给了例图，配色和字体的数字来自 [PALETTES.md](PALETTES.md) 和原始 PDF 的内嵌字体统计，不是凭印象写的。

**结果图**（柱状图、折线图、散点图这些画实验数据的图）是另一套画法和配色，单独放在 [第 6 层](6_result_figures/README.md)，那里有它自己的图型统计、配色和样式约定。

**目录**：[1 配色数据](#1-配色先看数据) · [2 三套可直接套用的色板](#2-三套可以直接套用的色板) · [3 用色规则](#3-用色规则) · [4 符号约定](#4-符号约定) · [5 版式约定](#5-版式约定) · [6 字体](#6-字体) · [7 给 Visio 库的落地建议](#7-给-visio-库的落地建议)

---

## 1. 配色：先看数据

### 1.1 这些图是用什么色板画的

把每张图里出现的颜色和常见绘图工具的默认色板逐一比对（方法见 PALETTES.md 开头）：

| 配色体系 | 作为主色板的图数 | 至少用到一种颜色的图数 |
|---|---:|---:|
| draw.io 默认色 | 27 | 53 |
| Office 2013+ 主题色（PowerPoint / Visio 默认） | 22 | 48 |
| Office 标准色（色板最下面那一排） | 11 | 36 |
| Google Slides / Docs 色板 | 5 | 26 |
| Office 2007–2010 主题色 | 3 | 13 |
| 自己调的颜色 / 未识别 | 76 | — |
| 纯黑白灰（没有彩色） | 9 | — |
| 颜色在内嵌的位图里，提取不到 | 1 | — |

**结论**：

- 能识别出色板的图里，**draw.io 和 PowerPoint / Visio 的默认色板占了绝大多数**。顶会的图并不靠独特的配色取胜。
- 157 张里有 9 张完全没有彩色，照样发在 FPL、ASP-DAC、FPGA 上。
- 所以“好看”主要来自后面第 3 节的**用色规则**：颜色少、每种颜色有固定含义、强调色只给重点。

### 1.2 出现最多的颜色

| 颜色 | 用到它的图数 | 出处 | 在图里通常拿来做什么 |
|---|---:|---|---|
| `#FFF2CC` | 29 | draw.io 黄色填充，也是 Office 金色的 80% 浅色 | 存储 / 缓冲、需要轻微强调的底色 |
| `#FF0000` | 27 | 纯红 | 强调线、标注文字、“这里有问题 / 有开销” |
| `#DAE8FC` / `#6C8EBF` | 26 / 22 | draw.io 蓝色：填充 / 描边 | 通用模块、数据 |
| `#D5E8D4` / `#82B366` | 16 / 15 | draw.io 绿色：填充 / 描边 | 第二类模块、“有效 / 正常” |
| `#F8CECC` / `#B85450` | 15 / 13 | draw.io 红色：填充 / 描边 | 第三类模块、计算单元、强调 |
| `#00B050` | 12 | Office 标准绿 | “好”的标注、有效数据 |
| `#FFE6CC` / `#D79B00` | 10 / 6 | draw.io 橙色：填充 / 描边 | 第四类模块、新增部分 |
| `#D6B656` | 10 | draw.io 黄色描边 | 与 `#FFF2CC` 配对 |
| `#4472C4` | 8 | Office 蓝（主题色 1） | 实心色块、标题栏 |
| `#FFC000` | 7 | Office 金 | 高亮 |
| `#E1D5E7` / `#9673A6` | 6 / 6 | draw.io 紫色：填充 / 描边 | 第五类模块 |
| `#C00000` | 6 | Office 深红 | 比纯红更稳重的强调色 |
| `#E2F0D9` `#BDD7EE` `#FBE5D6` `#B4C7E7` | 5–6 | Office 主题色的浅色档 | 容器底色 |

中性色：`#000000`（151 张，线条和文字）、`#FFFFFF`（114 张，模块填充）、`#666666`（35 张，draw.io 的灰色描边）、`#F5F5F5`（21 张，draw.io 的灰色填充）、`#F2F2F2`（19 张，Office 的浅灰）、`#333333`（19 张）、`#7F7F7F`、`#BFBFBF`、`#D9D9D9`。

---

## 2. 三套可以直接套用的色板

### A. draw.io 式：浅填充 + 同色系深描边（最常见）

| 用途 | 填充 | 描边 |
|---|---|---|
| 蓝 | `#DAE8FC` | `#6C8EBF` |
| 绿 | `#D5E8D4` | `#82B366` |
| 橙 | `#FFE6CC` | `#D79B00` |
| 黄 | `#FFF2CC` | `#D6B656` |
| 红 | `#F8CECC` | `#B85450` |
| 紫 | `#E1D5E7` | `#9673A6` |
| 灰（容器） | `#F5F5F5` | `#666666` |

例图：[HG-PIPE 总览](4_nn_accelerators/svg/vit_accel_overview__hgpipe2024.svg)、[三种 L-LUT](5_sparse_unrolled/svg/llut_polylut__polylut2023.svg)、[Flexagon 合并网络](5_sparse_unrolled/svg/merger_reduction_network__flexagon2023.svg)、[ReGate NPU](2_asic_components/svg/npu_chip_arch__regate2025.svg)。

### B. Office 式：主题色 + 它的浅色档

| 用途 | 主色 | 80% 浅 | 60% 浅 |
|---|---|---|---|
| 蓝 | `#4472C4` | `#DAE3F3` | `#B4C7E7` |
| 橙 | `#ED7D31` | `#FBE5D6` | `#F8CBAD` |
| 金 | `#FFC000` | `#FFF2CC` | `#FFE699` |
| 浅蓝 | `#5B9BD5` | `#DEEBF7` | `#BDD7EE` |
| 绿 | `#70AD47` | `#E2F0D9` | `#C5E0B4` |
| 灰 | `#A5A5A5` | `#EDEDED` | `#DBDBDB` |

加上标准色里的 `#C00000`（深红）、`#FF0000`（红）、`#00B050`（绿）、`#0070C0`（蓝）做强调。

例图：[DSP 位宽打包](3_fpga_arithmetic/svg/dsp_int4_packing__sommer2022.svg)、[SST 硬核](1_fpga_components/svg/sst_slice_arch__sst2025.svg)、[N:M 稀疏加速器](5_sparse_unrolled/svg/nm_sparse_accel_arch__nmsparse2022.svg)、[TrIM 脉动阵列](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg)、[UFO-MAC 乘法器](3_fpga_arithmetic/svg/multiplier_arch_ppg_ct_cpa__ufomac2024.svg)。

### C. 极简式：黑白灰，或“一种颜色 + 灰”

- 纯黑白灰：[DSP48E2 数据通路](3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg)、[行缓冲结构](4_nn_accelerators/svg/stream_line_buffer_arch__aocstream2023.svg)、[LUT 乘法](3_fpga_arithmetic/svg/lut_multiplication__lutmul2025.svg)。
- 单色 + 灰：[TreeLUT 结构](5_sparse_unrolled/svg/treelut_binary_arch__treelut2025.svg)（只有一种蓝）、[ReGate 电源门控 PE](2_asic_components/svg/power_gated_pe__regate2025.svg)（只有一种绿）。

电路级、门级的图几乎都用 C；系统级框图多用 A 或 B。

---

## 3. 用色规则

1. **一种颜色只表示一个含义，并且从头跟到尾。**
   - 端口 A 红、端口 B 蓝，线、框、位宽标注全部跟着走：[BRAMAC 顶层](1_fpga_components/svg/bram_m20k_cim_top__bramac2023.svg)。
   - 数值橙、坐标绿：[合并-归约网络](5_sparse_unrolled/svg/merger_reduction_network__flexagon2023.svg)。
   - 数据蓝、权重运算橙：[乘加树 vs 脉动阵列](5_sparse_unrolled/svg/gemm_adder_tree_vs_systolic__kratos2024.svg)。
   - 权重红、激活绿：[稀疏数据通路对比](5_sparse_unrolled/svg/sparse_datapaths_unrolled__s2ta2022.svg)。
   - 计算红、存储蓝、互连绿：[众核 tile](2_asic_components/svg/tile_block_diagram__terapool2026.svg)。
2. **“我的贡献”用一种强调色，其余保持黑、白、灰。**
   - 红线 + 浅红底：[Double Duty ALM](1_fpga_components/svg/alm_double_duty_dd5__doubleduty2025.svg)。
   - 橙色填充：[BRAMAC](1_fpga_components/svg/bram_m20k_cim_top__bramac2023.svg)、[M4BRAM](1_fpga_components/svg/bram_m20k_m4bram_top__m4bram2023.svg)。
   - 红色粗边框：[CoMeFa](1_fpga_components/svg/bram_top_level_cim__comefa2022.svg)。
   - 绿色（连信号名一起）：[电源门控 PE](2_asic_components/svg/power_gated_pe__regate2025.svg)。
   - 并且在图题里写一句“新增模块为橙色”，不让读者猜。
3. **只给主角上色。** 逻辑块图里 LUT 和加法器上色，MUX 和 FF 留灰：[基线逻辑块](1_fpga_components/svg/fpga_baseline_logic_block__kratos2024.svg)。
4. **浅填充 + 深描边 + 黑字**是默认搭配；想让色块本身成为重点时才用**实心色块 + 白色粗体字**（[众核 tile](2_asic_components/svg/tile_block_diagram__terapool2026.svg)、[TreeLUT](5_sparse_unrolled/svg/treelut_binary_arch__treelut2025.svg) 的标题栏）。
5. **没在工作的硬件画成浅灰，不要删掉。** 被时钟门控的乘法器仍然占面积，画出来才能说明问题：[并行稀疏 MAC](5_sparse_unrolled/svg/parallel_sparse_mac__s2ta2022.svg)。
6. **红 = 差，绿 = 好。** 直接把结论用红字、绿字写在方案下面：[稀疏数据通路对比](5_sparse_unrolled/svg/sparse_datapaths_unrolled__s2ta2022.svg)。
7. **容器用最浅的灰**（`#F5F5F5` / `#F2F2F2`）或虚线框，把颜色留给容器里面的东西：[基线逻辑块](1_fpga_components/svg/fpga_baseline_logic_block__kratos2024.svg)、[脉动卷积单元](3_fpga_arithmetic/svg/systolic_conv_block_cascade__rapidlayout2020.svg)。
8. **放大面板的底色 = 被放大的小框的颜色**：[HG-PIPE 总览](4_nn_accelerators/svg/vit_accel_overview__hgpipe2024.svg)。
9. **有正负的量用冷暖两色，大小用深浅**：[加法器图](3_fpga_arithmetic/svg/cmvm_adder_graph__da4ml2025.svg)（浅红 ×1、深红 ×2、浅蓝 ×−1、深蓝 ×−2）。
10. **同一个对象在多张子图里用同一种颜色**：[fibertree 四连图](5_sparse_unrolled/README.md#图fibertree--同一个稀疏矩阵的四种看法)。

---

## 4. 符号约定

| 要画的东西 | 通行画法 | 例图 |
|---|---|---|
| 寄存器 / 触发器 | 小矩形，边上一个时钟三角；可在框内写一个字母 | [DSP48E2](3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg)、[电源门控 PE](2_asic_components/svg/power_gated_pe__regate2025.svg) |
| 选择器（MUX） | 梯形，窄边是输出；宽的可在里面写 `4:1 MUX` | [基线逻辑块](1_fpga_components/svg/fpga_baseline_logic_block__kratos2024.svg)、[BRAMAC](1_fpga_components/svg/bram_m20k_cim_top__bramac2023.svg) |
| LUT | 矩形内写 `K-LUT`；由小 LUT 合成的大 LUT 画成窄梯形 | [Double Duty ALM](1_fpga_components/svg/alm_double_duty_dd5__doubleduty2025.svg) |
| 器件原语 | 外框写原语名 + 编号，框内画内部结构，框底写配置值 | [LUT6_2 乘法](3_fpga_arithmetic/svg/lut_multiplication__lutmul2025.svg) |
| 加法器 / 乘法器 | 圆内 `+` / `×` | [DSP48E2](3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg)、[TrIM](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg) |
| 进位链 | 与数据流正交的竖直箭头，标 `Cin` / `Cout` | [基线逻辑块](1_fpga_components/svg/fpga_baseline_logic_block__kratos2024.svg) |
| 位宽 | 连线上一道短斜线 + 数字 | [DSP48E2](3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg)、[BRAMAC](1_fpga_components/svg/bram_m20k_cim_top__bramac2023.svg) |
| 总线 vs 单线 | 粗线或空心粗箭头 vs 细线 | [行缓冲](4_nn_accelerators/svg/stream_line_buffer_arch__aocstream2023.svg) |
| 专用级联线 | 粗黑箭头，或虚线 | [脉动卷积单元](3_fpga_arithmetic/svg/systolic_conv_block_cascade__rapidlayout2020.svg)、[SST 硬核](1_fpga_components/svg/sst_slice_arch__sst2025.svg) |
| 控制 / 配置信号 | 虚线（常配红色），数据用实线 | [合并-归约网络](5_sparse_unrolled/svg/merger_reduction_network__flexagon2023.svg) |
| 寄存器边界 | 贯穿的虚线，并在图题里说明 | MemPool（DATE 2021）Fig. 3 的图题约定 |
| “还有很多个” | `…` / `⋮`；叠放的卡片；一条扁框写 `⋮ N BLEs` | [乘加树](5_sparse_unrolled/svg/gemm_adder_tree_vs_systolic__kratos2024.svg)、[行缓冲](4_nn_accelerators/svg/stream_line_buffer_arch__aocstream2023.svg) |
| 存储阵列 | 方格阵居中，译码器在左右，读写电路在上下 | [CoMeFa BRAM](1_fpga_components/svg/bram_top_level_cim__comefa2022.svg) |
| FIFO | 分格的长条，或中间一道横线的小矩形 | [TrIM](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg)、[HG-PIPE](4_nn_accelerators/svg/vit_accel_overview__hgpipe2024.svg) |
| PE 阵列 | 带下标的小方块网格 + 虚线引到一个 PE 的放大细节 | [TrIM](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg) |
| 压缩树 | 点图：一点一位，一列一个权重，圈住被同一个压缩器吃掉的点 | [Cascade / Wallace / Dadda](3_fpga_arithmetic/svg/multiplier_cascade_wallace_dadda__doubleduty2025.svg) |
| 前缀加法网络 | 小方块节点，颜色区分节点类型，旁边配门级图例 | [UFO-MAC](3_fpga_arithmetic/svg/multiplier_arch_ppg_ct_cpa__ufomac2024.svg) |
| 加法器图 | 圆 = 输入输出，方块 = 加 / 减，边的颜色 = 系数 | [da4ml](3_fpga_arithmetic/svg/cmvm_adder_graph__da4ml2025.svg) |
| 位域排布 | 一格一位的长条，同一操作数同色，花括号标出字段 | [INT4 打包](3_fpga_arithmetic/svg/dsp_int4_packing__sommer2022.svg) |
| 稀疏矩阵 | 方格阵，非零涂色，零留白 | [结构化稀疏](5_sparse_unrolled/svg/sparsity_structured_2_4__sst2025.svg)、[fibertree](5_sparse_unrolled/svg/fibertree_matrix__sam2023.svg) |
| 循环顺序 / 遍历方向 | 矩阵上画箭头，标循环层次和维度，旁边写伪代码 | [SpMSpM 三种数据流](5_sparse_unrolled/svg/spmspm_dataflows__flexagon2023.svg) |
| 数据流图节点 | 白底、彩色粗边框圆角矩形，粗体写原语名 | [SAM 数据流图](5_sparse_unrolled/svg/sam_spmm_dataflow_graph__sam2023.svg) |
| 睡眠晶体管 | 标准 MOS 符号接地，画在被门控单元下方 | [电源门控 PE](2_asic_components/svg/power_gated_pe__regate2025.svg) |
| 灵敏放大器 / 写驱动 | 三角形，内写 `SA` / `WD` | [CoMeFa 处理单元](1_fpga_components/svg/bram_cim_pe_dual_port__comefa2022.svg) |
| 时序 | 波形图；或“横轴周期、每行一个操作”的流水时序表 | [读写周期](1_fpga_components/svg/bram_cim_rw_cycle__comefa2022.svg)、[MAC 流水](1_fpga_components/svg/bram_mac_pipeline__bramac2023.svg) |
| 列式器件排布 | 一行字母方块（B / L / D），三种浅色 | [Koios 版图](1_fpga_components/svg/fpga_column_layouts__koios2021.svg) |

---

## 5. 版式约定

1. **主数据流从左到右（或从上到下），进位 / 级联画在正交方向。** 读者默认按这个方向读。
2. **容器 + 角标**：模块用一个浅色或虚线的框圈住，名字用粗体写在框的左上、右上或左下角，不要压在连线上。
3. **分层放大**：从系统级一路放大到单元级，相邻两级用虚线梯形或虚线引线相连，每一级底部写级别名。[HG-PIPE](4_nn_accelerators/svg/vit_accel_overview__hgpipe2024.svg)、[行缓冲](4_nn_accelerators/svg/stream_line_buffer_arch__aocstream2023.svg)（气泡式）、[TrIM](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg)（PE 放大）。
4. **方案对比**：几个方案等宽横排、上下对齐、用同一套符号，结论直接写在每个方案下面。[稀疏数据通路对比](5_sparse_unrolled/svg/sparse_datapaths_unrolled__s2ta2022.svg)、[三种压缩策略](3_fpga_arithmetic/svg/multiplier_cascade_wallace_dadda__doubleduty2025.svg)。
5. **“改进前 / 改进后”用完全相同的版式**，只叠加改动，让读者找不同。[ALM 三连图](1_fpga_components/README.md#图intel-alm-及其改进同一张图的三个版本)、[加法器图优化前后](3_fpga_arithmetic/svg/cmvm_adder_graph__da4ml2025.svg)。
6. **结构配数据**：上半张画硬件结构，下半张用编号方格画数据怎么排、怎么流。[TrIM](4_nn_accelerators/svg/systolic_weight_stationary__trim2025.svg)、[INT4 打包](3_fpga_arithmetic/svg/dsp_int4_packing__sommer2022.svg)（左数据、右结构）。
7. **图表式排布**：行是方案、列是对象，形成一张“图做的表”。[SpMSpM 三种数据流](5_sparse_unrolled/svg/spmspm_dataflows__flexagon2023.svg)。
8. **图例放角落，注释放框外**，用虚线箭头指向所说明的部件，不遮挡电路。[SST 硬核](1_fpga_components/svg/sst_slice_arch__sst2025.svg)。
9. **框图和版图并排**，让逻辑结构和物理位置对上号。[TeraPool 集群](2_asic_components/svg/cluster_top_with_layout__terapool2026.svg)。

---

## 6. 字体

统计了 151 张带内嵌字体的原图（一张图可能同时用几种字体）：

| 字体 | 用到它的图数 |
|---|---:|
| Arial / Helvetica 系（无衬线） | 80 |
| Times 系（衬线） | 43 |
| Calibri | 25 |
| 等宽字体（Courier / Consolas 等） | 19 |
| Cambria / Cambria Math | 10 |
| Computer Modern 等 LaTeX 字体 | 8 |
| Gill Sans | 7 |

**结论**：

- **模块名和标注用无衬线字体**（Arial / Helvetica 最稳妥，Calibri 是 Office 默认）。
- **Times 系**出现在想让图和论文正文字体一致的图里，以及数学符号里。
- **信号名、寄存器名、原语名用等宽字体**，和 RTL 里的写法保持一致（`PE_on[i][j]`、`A[3:0]`）。
- **参数用斜体**（*K*、*N*、*W*），模块名用正体，重点模块名加粗。
- 数学变量（x、w、y 及其下标）用衬线斜体，和正文公式一致。

---

## 7. 给 Visio 库的落地建议

下一步把这些做成 Visio 模具（`.vssx`）时，建议这样组织：

1. **基础形状（每个都按第 4 节的通行画法）**：寄存器、MUX（2:1 / N:1）、LUT、加法器、乘法器、比较器、FIFO、存储阵列、译码器、灵敏放大器、位宽标记、时钟标记、省略号、容器框（实线 / 虚线）、叠放卡片。
2. **组合形状**：BLE、可分裂 LUT 逻辑块、ALM、DSP48E2 数据通路、BRAM 顶层、MAC PE、脉动阵列 PE、乘加树、压缩器（3:2 / 2:2）、前缀节点、加法器图节点、稀疏矩阵方格、位域条。
3. **两套主题色**：把第 2 节的 A（draw.io 式）和 B（Office 式）各做成一个 Visio 主题，形状的填充和描边都绑定主题色，换主题就能整体换色。
4. **线型**：数据线（细实线）、总线（粗实线）、级联线（粗黑箭头）、控制线（虚线）、寄存器边界（长虚线）五种预设连接线。
5. **字体**：默认 Arial，信号名样式用 Consolas，参数样式用斜体。

注意许可：带 **ND** 的原图（CoMeFa、BRAMAC、M4BRAM、Koios、DFX、RAD-Sim、IMAGine 等）不能拆成形状再发布，只能作为参照；Visio 形状应当按第 4 节的通行画法重新制作，而不是从这些图里抠。带 **SA** 的原图如果被直接改成形状，成品要沿用同样的许可。各图的许可见 [SOURCES.md](SOURCES.md)。
