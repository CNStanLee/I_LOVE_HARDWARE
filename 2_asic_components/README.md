<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第2层 · ASIC 组件与结构

流片芯片里常见的结构：处理器核与众核 tile、片上互连、SRAM 宏与存内计算宏、电源门控、chiplet / 晶圆级集成。
本页的图来自 IEEE TC、DATE、DAC、MICRO、ASPLOS、HPCA 等顶刊顶会论文的作者原图。

**目录**：[2.1 核与 tile](#21-处理器核与众核-tile) · [2.2 片上互连](#22-片上互连) · [2.3 SRAM 与存内计算宏](#23-sram-宏与存内计算cim宏) · [2.4 电源门控](#24-电源门控) · [2.5 Chiplet 与晶圆级](#25-chiplet-与晶圆级集成) · [本层还缺什么](#本层还缺什么)

---

## 2.1 处理器核与众核 tile

### 知识要点

- **Core Complex（CC）**：一个小核 + 它的整数 / 浮点协处理单元。图中的 Snitch 是一个极小的 RISC-V 核，把 FPU、乘除法等放到核外的子系统里。
- **LSU（Load-Store Unit）**：负责访存请求；带一张**事务表**记录已发出、尚未返回的 load / store，这样核可以连续发请求而不必等响应。
- **Tile**：物理实现时的最小重复单元。典型组成：若干个 CC + 共享的慢速单元（如 DIV-SQRT）+ 本地交叉开关 + **TCDM**（紧耦合数据存储，一组 SRAM bank，核单周期可访问）+ 指令缓存（L0 每核私有，L1 tile 内共享）。
- **远程访问**：访问别的 tile 的存储要经过 tile 边界的仲裁器和寄存器（切断长路径，利于时序收敛），所以本地访问 1 拍、远程访问多拍。

### 图

<p align="center"><a href="svg/tile_block_diagram__terapool2026.svg"><img src="svg/tile_block_diagram__terapool2026.svg" width="640" alt="Tile 框图：8 核 + 共享 FP 单元 + 本地 SRAM"></a></p>

> **Tile 框图：8 核 + 共享 FP 单元 + 本地 SRAM** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 5 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：一个 tile 的内部：8 个核复合体、2 个共享的浮点除法 / 开方单元、单周期可达的本地交叉开关和紧耦合存储（TCDM），以及 7 组通往上层的远程请求 / 响应口。  
> 用色：<img src="palette/tile_block_diagram__terapool2026.svg" height="28" alt="palette">


**画法要点**

- **按资源类型上色**：存储（Bank、指令缓存）蓝色，互连（X-BAR、仲裁器）绿色，计算（CC、DIV-SQRT）红色。
- 实心圆角色块 + **白色粗体字**，而不是“浅色填充 + 黑字”，色块本身就是视觉重点。同一研究组更早的 MemPool 图（见下）用的是同一套“红 = 核、蓝 = 存储、绿 = 互连”的配色逻辑。
- 重复单元用 `…` 省略；总线宽度 / 条数用 `x7` 这样的倍数标注；寄存器画成带时钟三角的小方框，放在 tile 边界上。
- 整个 tile 用一个圆角细框圈住，右上角用**大号斜体粗体**写 `TILE`。

<p align="center"><a href="svg/core_lsu_block__terapool2026.svg"><img src="svg/core_lsu_block__terapool2026.svg" width="560" alt="Snitch 核框图（突出 LSU 与事务表）"></a></p>

> **Snitch 核框图（突出 LSU 与事务表）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 4 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：Snitch 核的框图，重点画了访存单元（LSU）和它的事务表：表里记着已经发出、还没返回的读写请求，所以核可以连续发请求。  
> 用色：<img src="palette/core_lsu_block__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/manycore_tile__mempool2021.svg"><img src="svg/manycore_tile__mempool2021.svg" width="560" alt="众核 tile 结构（核 + SRAM + 本地互连）"></a></p>

> **众核 tile 结构（核 + SRAM + 本地互连）** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 2 · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：众核处理器的一个 tile：若干个核、本地的 SRAM bank、请求和响应两套互连，以及通往其他 tile 的远程请求口和响应口。  
> 用色：<img src="palette/manycore_tile__mempool2021.svg" height="28" alt="palette">


---

## 2.2 片上互连

### 知识要点

- **全交叉开关（crossbar）**：任意主端口到任意从端口一级组合逻辑直达，延迟小但面积随端口数平方增长，只适合 tile 内部。
- **对数级网络（logarithmic / butterfly）**：用小的基本路由单元（如 4×4）搭 log 级，面积 O(N log N)。图中的 16×16 radix-4 蝶形网络只有两层。
- **层次化**：tile → group → cluster，每一级内部用交叉开关或蝶形网络，级间加寄存器。规模越大，层次越多。
- **AXI 系统总线与 DMA**：核间的紧耦合存储走上面的专用互连；与片外大容量存储之间的批量数据搬运走 AXI 总线树 + DMA（前端接配置、中端拆分 / 分发请求、后端产生 AXI 突发）。

### 图

<p align="center"><a href="svg/butterfly_interconnect__mempool2021.svg"><img src="svg/butterfly_interconnect__mempool2021.svg" width="520" alt="16x16 radix-4 蝶形互连拓扑"></a></p>

> **16x16 radix-4 蝶形互连拓扑** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 1 · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：16×16 的 radix-4 蝶形网络。每个方块是一个 4×4 的基本交换单元，两层就能把任意输入连到任意输出。  
> 用色：<img src="palette/butterfly_interconnect__mempool2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/manycore_cluster_hier__mempool2021.svg"><img src="svg/manycore_cluster_hier__mempool2021.svg" width="360" alt="层次化集群互连结构"></a></p>

> **层次化集群互连结构** — Matheus Cavalcante et al., *MemPool: A Shared-L1 Memory Many-Core Cluster with a Low-Latency Interconnect*, **DATE 2021**，原图 Fig. 3b · [arXiv:2012.02973](https://arxiv.org/abs/2012.02973) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：层次化的集群拓扑：64 个 tile 分成 4 组，每组 16 个，组内和组间各有一级互连。  
> 用色：<img src="palette/manycore_cluster_hier__mempool2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/tile_log_crossbar_interconnect__terapool2026.svg"><img src="svg/tile_log_crossbar_interconnect__terapool2026.svg" width="640" alt="层次化 Tile 与对数级交叉开关互连"></a></p>

> **层次化 Tile 与对数级交叉开关互连** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 2 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：层次化 tile 设计的总览：从核到 tile 内的存储，再到更高层次，每一级用分级的对数交叉开关连接。  
> 用色：<img src="palette/tile_log_crossbar_interconnect__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/cluster_top_with_layout__terapool2026.svg"><img src="svg/cluster_top_with_layout__terapool2026.svg" width="640" alt="集群级框图与版图视图"></a></p>

> **集群级框图与版图视图** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 6 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：集群级的框图配上版图视图，标出了每一级交叉开关的规模和访问 L1 存储需要几拍。  
> 用色：<img src="palette/cluster_top_with_layout__terapool2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/axi_hbml_system__terapool2026.svg"><img src="svg/axi_hbml_system__terapool2026.svg" width="600" alt="系统级高带宽存储链路（层次化 AXI + DMA）"></a></p>

> **系统级高带宽存储链路（层次化 AXI + DMA）** — Yichao Zhang et al., *TeraPool: A Physical Design Aware, 1024 RISC-V Cores Shared-L1-Memory Scaled-up Cluster Design with High Bandwidth Main Memory Link*, **IEEE TC 2026**，原图 Fig. 7 · [arXiv:2603.01629](https://arxiv.org/abs/2603.01629) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0)  
> **讲解**：系统级的高带宽存储链路：层次化的 AXI 互连加模块化的 DMA 引擎，负责集群和片外大容量存储之间的批量数据搬运。  
> 用色：<img src="palette/axi_hbml_system__terapool2026.svg" height="28" alt="palette">


**画法要点**

- **拓扑图**（蝶形网络）只画节点和连线：每层一排小方块，层间画交叉连线，左侧标 `Layer 0 / Layer 1`。
- **层次结构**用“相同的色块重复 + 中间一个交换节点”表示（四个 Group 围着中心）；每块里写编号范围（`Tiles 0–15`）。
- **框图与版图并排**：TeraPool 把集群框图和版图视图放在同一张图里，读者能把逻辑结构和物理位置对上号。
- **寄存器边界**用虚线表示，并在图题里说明（MemPool 原图题：“Dashed lines indicate a register boundary”）。

---

## 2.3 SRAM 宏与存内计算（CIM）宏

### 知识要点

- **SRAM 宏的组成**：位单元阵列（6T / 8T）+ 字线驱动与行译码 + 列选择 + 预充电 + 灵敏放大器 + 写驱动 + 时序控制。和第 1 层的 BRAM 是同一套东西，只是 ASIC 里由存储编译器生成。
- **数字 SRAM 存内计算**：权重存在位单元里，输入按位送入，与存储位就地做按位与（即 1 位乘法），各列结果经**加法树**求和，再由移位累加器按位权合并。优点是省去了把权重搬出存储器的功耗。
- **设计层次**：位单元 → CIM 宏 → 宏阵列 → 计算核 → 加速器。SRAM CIM 的容量有限，所以“数据怎么在宏之间流动”（dataflow）和宏本身一样重要。

### 图

<p align="center"><a href="svg/cim_design_hierarchy__accelcim2026.svg"><img src="svg/cim_design_hierarchy__accelcim2026.svg" width="640" alt="SRAM 存内计算加速器的设计层次"></a></p>

> **SRAM 存内计算加速器的设计层次** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 1 · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：典型存内计算加速器的设计层次。SRAM 存内计算宏的容量有限，所以数据在各层之间怎样流动是设计的重点。  
> 用色：<img src="palette/cim_design_hierarchy__accelcim2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/cim_crossbar_microarch__ouroboros2026.svg"><img src="svg/cim_crossbar_microarch__ouroboros2026.svg" width="640" alt="CIM crossbar 微结构"></a></p>

> **CIM crossbar 微结构** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 10 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：存内计算阵列（原文称 crossbar）的微结构：位单元阵列、外围读写电路，以及对各列结果求和的加法树。  
> 用色：<img src="palette/cim_crossbar_microarch__ouroboros2026.svg" height="28" alt="palette">


<p align="center"><a href="svg/cim_macro_array_layouts__accelcim2026.svg"><img src="svg/cim_macro_array_layouts__accelcim2026.svg" width="560" alt="宏阵列生成器产生的版图示例"></a></p>

> **宏阵列生成器产生的版图示例** — Chenhao Xue et al., *AccelCIM: Systematic Dataflow Exploration for SRAM Compute-in-Memory Accelerator*, **DAC 2026**，原图 Fig. 7 · [arXiv:2604.17692](https://arxiv.org/abs/2604.17692) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：宏阵列生成器产出的版图示例：(a) 单个存内计算宏，(b) 多个宏拼成的阵列。  
> 用色：<img src="palette/cim_macro_array_layouts__accelcim2026.svg" height="28" alt="palette">


**画法要点**

- **层次展开图**：从左到右（或从外到内）逐级放大，每一级是一个带标题的容器框，用虚线 / 放大引线连到下一级的细节。
- 版图截图是位图，论文里通常和示意图并排，用引线标出各区域是什么（Wordline Driver、Bank 等）。

---

## 2.4 电源门控

### 知识要点

- **原理**：在逻辑块与电源（或地）之间串一个**睡眠晶体管**。关断后该块的漏电几乎为零。接在地一侧的 NMOS 叫 footer（即 Gated-Vdd 的一种实现），接在电源一侧的 PMOS 叫 header。
- **配套电路**：隔离单元（被关断模块的输出钳位，防止浮空值传给下游）、保持寄存器（需要保状态时）、上电时序控制。
- **代价**：唤醒需要时间和能量，所以只有空闲时间超过“盈亏平衡时间”才值得关。
- **阵列里的细粒度门控**：脉动阵列可以按行 / 按列关断没用到的 PE；控制信号由行、列使能相与 / 相或得到，并沿阵列传递。

### 图

<p align="center"><a href="svg/power_gated_pe__regate2025.svg"><img src="svg/power_gated_pe__regate2025.svg" width="560" alt="带电源门控的 PE 结构（NMOS Gated-Vdd）"></a></p>

> **带电源门控的 PE 结构（NMOS Gated-Vdd）** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 11 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：支持电源门控的 PE（假设用 NMOS 做睡眠晶体管）。i、j 是 PE 的行列号；输入画在左边和上边，输出画在右边和下边；绿色部分全是为门控新增的逻辑。  
> 用色：<img src="palette/power_gated_pe__regate2025.svg" height="28" alt="palette">


**画法要点**

- **功能电路用黑色，新增的电源门控电路全部用绿色**（信号名、连线、逻辑门、睡眠晶体管、接地符号）。一张图里只用一种强调色，新增内容和原有内容完全不会混淆。
- 睡眠晶体管用标准 MOS 符号画在每个寄存器 / 运算单元下方，接到地符号上，直观表达“把这个单元的地断开”。
- 信号名用**等宽字体**并带数组下标（`PE_on[i][j]`、`row_on[i]`），和 RTL 里的名字一致。
- 寄存器是带时钟三角的方框，框内写一个字母（`I`、`W`、`S`）；乘法器、加法器是圆内 `×`、`+`。

<p align="center"><a href="svg/power_gating_row_col_ctrl__regate2025.svg"><img src="svg/power_gating_row_col_ctrl__regate2025.svg" width="600" alt="脉动阵列按行/列的电源门控控制逻辑"></a></p>

> **脉动阵列按行/列的电源门控控制逻辑** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 12 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：脉动阵列按行、按列的电源门控控制逻辑：通过检测零权重，把某一维上没用到的 PE 整行或整列关掉。  
> 用色：<img src="palette/power_gating_row_col_ctrl__regate2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/npu_chip_arch__regate2025.svg"><img src="svg/npu_chip_arch__regate2025.svg" width="520" alt="NPU 芯片结构"></a></p>

> **NPU 芯片结构** — Yuqi Xue, Jian Huang, *ReGate: Enabling Power Gating in Neural Processing Units*, **MICRO 2025**，原图 Fig. 1 · [arXiv:2508.02536](https://arxiv.org/abs/2508.02536) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：一颗 NPU 芯片的组成：脉动阵列、向量单元、片上 SRAM、DMA 引擎，以及连接 HBM 和其他芯片的控制器与 PHY。  
> 用色：<img src="palette/npu_chip_arch__regate2025.svg" height="28" alt="palette">


---

## 2.5 Chiplet 与晶圆级集成

### 知识要点

- **Chiplet**：把大芯片拆成多个小裸片，用先进封装互连。小裸片良率高、可复用；代价是裸片间接口（die-to-die PHY）的面积、功耗和延迟。架构上要决定：每个 chiplet 放多少核、chiplet 之间用什么拓扑、任务怎么映射以减少跨片通信。
- **晶圆级集成**：不切割，整片晶圆作为一个系统。要解决的结构问题是**容错**（坏的单元要能绕开或重映射）和**层次化互连**。

### 图

<p align="center"><a href="svg/chiplet_hardware_template__gemini2024.svg"><img src="svg/chiplet_hardware_template__gemini2024.svg" width="520" alt="可扩展 chiplet 加速器硬件模板"></a></p>

> **可扩展 chiplet 加速器硬件模板** — Jingwei Cai et al., *Gemini: Mapping and Architecture Co-exploration for Large-scale DNN Chiplet Accelerators*, **HPCA 2024**，原图 Fig. 2 · [arXiv:2312.16436](https://arxiv.org/abs/2312.16436) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：可扩展的 chiplet 加速器硬件模板：(a) 单个计算核的内部结构，(b) 多个 chiplet 拼成的整体。  
> 用色：<img src="palette/chiplet_hardware_template__gemini2024.svg" height="28" alt="palette">


<p align="center"><a href="svg/wafer_scale_cim_hierarchy__ouroboros2026.svg"><img src="svg/wafer_scale_cim_hierarchy__ouroboros2026.svg" width="680" alt="晶圆级 SRAM CIM 的层次化结构"></a></p>

> **晶圆级 SRAM CIM 的层次化结构** — Yiqi Liu et al., *Ouroboros: Wafer-Scale SRAM CIM with Token-Grained Pipelining for Large Language Model Inference*, **ASPLOS 2026**，原图 Fig. 2 · [arXiv:2603.02737](https://arxiv.org/abs/2603.02737) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：晶圆级系统的层次结构，从整片晶圆逐级放大到内部的计算单元。  
> 用色：<img src="palette/wafer_scale_cim_hierarchy__ouroboros2026.svg" height="28" alt="palette">


---

## 本层还缺什么

这一层目前偏“系统级结构”。下面这些更底层的内容，这一轮没有找到“顶刊顶会 + CC 许可 + 矢量原图”的来源：

- **标准单元级电路**：反相器 / 与非门的晶体管级结构、主从触发器、集成时钟门控单元（ICG）、电平转换器。
- **SRAM 位单元**（6T / 8T / 10T）的晶体管级电路与版图。电路类顶刊（JSSC、ISSCC）的论文很少上 arXiv，上了的也多为位图。
- **时钟树 / 时钟网格、扫描链、I/O pad、PLL**。
- 经典论文里的对应图见 [仅索引清单](../INDEX_ONLY.md#第2层--asic-组件与结构)。
