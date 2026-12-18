# 第4层 · 神经网络加速器结构

神经网络加速器里反复出现的结构：三类基本架构、脉动阵列与各种“驻留”数据流、流式（dataflow）加速器、指令驱动的 overlay / NPU、Transformer 加速器。
本页的图来自 MICRO、HPCA、ASPLOS、DAC、ICCAD、FPGA、FCCM、FPL 等论文的作者原图。

**目录**：[4.1 三类架构](#41-三类基本架构) · [4.2 脉动阵列](#42-脉动阵列与谁驻留) · [4.3 流式加速器](#43-流式数据流加速器) · [4.4 Overlay / NPU](#44-overlay--npu指令驱动) · [4.5 Transformer](#45-transformer-加速器) · [4.6 芯片实例](#46-芯片实例)

---

## 4.1 三类基本架构

### 知识要点

- 按**运算单元怎么组织**分：
  - **点积式（dot-product）**：一排乘法器 + 一棵加法树，操作数从缓冲广播到每个乘法器。
  - **脉动阵列（systolic array）**：PE 排成网格，操作数每拍在相邻 PE 之间传一格，一份数据被沿途所有 PE 复用，对存储带宽的需求最低。
  - **空间阵列（spatial array）**：每个 PE 自带较大的本地存储和控制，更灵活，互连也更贵。
- 按**控制方式**分：
  - **指令驱动（overlay / NPU）**：固定的数据通路，由指令流配置每一步做什么，换模型不用重新综合。
  - **流式 / 数据流（dataflow）**：每一层（甚至每个算子）有自己的专用硬件，层间用流接口和 FIFO 相连，数据来了就算，没有全局控制器。
  - **单计算引擎分时复用**：一个大的卷积 / 矩阵乘引擎，各层轮流使用。

### 图

{{fig:accel_arch_operand_reuse__s2ta2022|720}}

{{fig:dataflow_accel_pattern__streamtensor2025|680}}

---

## 4.2 脉动阵列与“谁驻留”

### 知识要点

- **PE 的基本构成**：一个乘法器、一个加法器、几个寄存器（暂存输入、权重、部分和）。
- **“驻留”（stationary）分类法**：看哪一种数据留在 PE 里不动，哪一种在流动。
  - **权重驻留（WS）**：权重留在 PE，输入滑过阵列，部分和向下逐级累加。
  - **输出驻留（OS）**：部分和留在 PE 内累加，输入和权重流动。
  - **输入驻留（IS）**：输入留在 PE，权重流动。
  - **行驻留（RS）**：以“行”为单位处理，权重行沿水平方向广播，输入行沿对角线方向广播，部分和沿竖直方向累加。
- 用脉动阵列做矩阵乘 `C = A × B` 的经典排法：`A` 的元素向右传，`B` 的元素向下传，每个 PE 内累加 `C[i][j]`。
- 选哪种数据流取决于哪种数据最大、最值得复用；它直接决定存储访问次数和寄存器数量。

### 图：权重驻留脉动阵列（卷积）

{{fig:systolic_weight_stationary__trim2025|640}}

**画法要点**

- **上半部分是结构，下半部分是数据**：(a) 画 PE 阵列和一个 PE 的放大细节，(b) 用编号方格说明输入特征图和卷积核在这种数据流下要怎样重排。
- PE 用**带下标的小方块**（`PE₀,₀`）排成网格，省略号表示规模可变；阵列左侧、下方的 FIFO 画成**分格的长条**。
- **虚线放大引线**把一个 PE 连到右侧的细节图：细节图里寄存器是浅蓝小方块，乘法、加法是圆内 `×`、`+`。
- **红色只用来标数据通路上的关键信号**（input、psum），其余连线全黑。
- 下方的方格里，重排后**冗余（重复出现）的数据用红色粗体**数字标出；输入特征图浅绿、卷积核浅粉。

{{fig:conv_layer_example__trim2025|520}}

{{fig:systolic_row_stationary__trim2025|600}}

{{fig:systolic_triangular_input_movement__trim2025|640}}

### 图：输入驻留 / 输出驻留，及其在注意力计算里的应用

{{fig:dataflow_input_vs_output_stationary__vitality2023|680}}

{{fig:systolic_g_stationary_dataflow__vitality2023|680}}

{{fig:attention_input_stationary__swat2022|600}}

### 图：脉动阵列做 GEMM，及阵列的稀疏 / 低功耗变体

{{fig:systolic_gemm_2d__sst2025|680}}

{{fig:pg_systolic_dataflow__regate2025|480}}

---

## 4.3 流式（数据流）加速器

### 知识要点

- **行缓冲（line buffer）**：像素按行流入时，K×K 卷积需要同时看到 K 行。只缓存 (K−1) 行加当前的 K 个像素，就能每拍给出一个完整窗口，不需要整幅图的存储。
- **层流水**：每层一个专用模块，模块之间用流接口直连，整个网络是一条长流水线，吞吐高、延迟低，代价是资源随网络深度增长。
- **路径平衡**：有跳连（残差）时，两条路径的延迟不同，短的那条必须插 FIFO，否则会死锁或卡顿。FIFO 深度是流式设计里最容易出错的参数。
- **流水粒度**：
  - **粗粒度**：以层为单位，层间用乒乓缓冲（PIPO）整块交接，缓冲大。
  - **细粒度**：以算子为单位，算子间用小 FIFO 逐元素传递，缓冲小但控制分散。
  - **混合粒度**：两者结合。

### 图：行缓冲结构

{{fig:stream_line_buffer_arch__aocstream2023|560}}

**画法要点**

- **“一行方框 + 气泡放大”**：底部一排 `Layer 0 block → Layer 1 block → …` 表示层流水；用一个对话气泡形的大框从其中一层“拉出”内部结构。
- 行缓冲画成一条**细格子带**，当前卷积窗口用**粗黑框**圈出来。
- PE 画成**多层叠放的卡片**，表示“有很多个一样的”；数据总线用**空心粗箭头**，单根信号用细箭头。
- 全图黑白，是最朴素、也最不容易出错的框图风格。

### 图：分层放大的总览图

{{fig:vit_accel_overview__hgpipe2024|640}}

**画法要点**

- **三级放大**：FPGA 级 → 块间（Inter-Block）级 → 块内（Intra-Block）级，从左到右，每一级底部写级别名称；相邻两级之间用**虚线梯形**连接“被放大的小框”和“放大后的大框”。
- 放大后的面板底色与被放大的小框同色（灰蓝 → 灰蓝，浅蓝 → 浅蓝），读者不会连错。
- FIFO 画成“中间一道横线的小矩形”，加法画成圆内十字；跳连画成绕到左侧的回线。
- 配色是 draw.io 默认色板里的浅蓝、浅红、浅灰，线条为深蓝灰色。

{{fig:pipeline_coarse_vs_fine__hgpipe2024|640}}

{{fig:hybrid_grained_hw_view__hgpipe2024|680}}

{{fig:mha_dataflow__hgpipe2024|720}}

### 图：路径平衡、循环结构、整体数据流

{{fig:dataflow_path_balancing__hida2024|520}}

{{fig:lstm_scan_operator__finngl2025|640}}

{{fig:lutmul_accel_arch__lutmul2025|420}}

{{fig:mixed_precision_dataflow__mixedprec2022|560}}

---

## 4.4 Overlay / NPU（指令驱动）

### 知识要点

- **结构**：指令译码与分发 → 若干**矩阵 / 向量处理单元** → 寄存器堆和片上存储 → 与片外存储之间的 DMA。
- **矩阵处理单元**：一排点积引擎（乘法器 + 加法树），矩阵按**分块（tile）**从存储里流出，与寄存器堆里的向量相乘。
- **向量处理单元**：逐元素运算（加、乘、激活函数、归一化）。
- **多 FPGA 扩展**：把模型的层切分到多块 FPGA 上，FPGA 之间用轻量路由器同步数据。

### 图

{{fig:npu_overlay_arch__radsim2022|640}}

{{fig:dfx_appliance_arch__dfx2022|720}}

{{fig:dfx_core_microarch__dfx2022|640}}

{{fig:dfx_processing_units__dfx2022|640}}

{{fig:dfx_mvm_tiling__dfx2022|600}}

{{fig:dla_bramac_arch__bramac2023|640}}

---

## 4.5 Transformer 加速器

### 知识要点

- **两类模块**：多头注意力（MHA）以矩阵乘和 softmax 为主，前馈网络（MLP / FFN）以大矩阵乘为主；两者都夹着 LayerNorm 和残差。
- **存储层次**：片外 DRAM → 片上 SRAM → PE 间的网络 → PE 内寄存器，越靠近运算单元越小越快。
- **层内流水**：把一层注意力里的前处理、主运算、后处理安排到不同阵列上并行，减少串行等待。
- **稀疏注意力**：只计算注意力图里保留下来的位置（窗口注意力、剪枝后的 token），PE 阵列的连接方式要跟着稀疏模式走。

### 图

{{fig:vit_accel_memory_hierarchy__vitality2023|680}}

{{fig:intra_layer_pipeline__vitality2023|600}}

{{fig:spatial_accel_pe__salo2022|680}}

{{fig:pe_5stage_datapath__salo2022|680}}

{{fig:swin_accel_microarch__swat2022|680}}

{{fig:vit_sparse_hw_overview__vitprune2024|680}}

{{fig:pipeline_stage_partition__ouroboros2026|680}}

---

## 4.6 芯片实例

{{fig:s2ta_accelerator_overview__s2ta2022|720}}

{{fig:gemm_chip_arch__gemmchip2026|560}}

{{fig:spatial_array_2d_vs_3d__gemmchip2026|600}}

---

## 本层还缺什么

- 最经典的一批加速器（DianNao、Eyeriss、EIE、SCNN、FINN、hls4ml、Gemmini、Brainwave 等）的结构图**不是 CC 许可**，不能放进仓库。它们的出处和图号整理在 [仅索引清单](../INDEX_ONLY.md#第4层--神经网络加速器结构)，建议对照原文看。
