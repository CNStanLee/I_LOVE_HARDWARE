<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第1层 · FPGA 组件与结构

FPGA 器件内部能看到的“零件”：逻辑块（LUT / FF / 进位链）、块存储器（BRAM）、DSP 与新型硬核块、以及它们在器件上的排布。
本页所有图都是顶会论文作者的原图（FPGA / FCCM / FPL / FPT），图下标注出处、原图号、许可和该图实际用到的颜色。

**目录**：[1.1 逻辑块](#11-逻辑块lut--ff--进位链) · [1.2 块存储器 BRAM](#12-块存储器-bram) · [1.3 硬核块](#13-dsp-与新型硬核块) · [1.4 器件级排布](#14-器件级排布) · [本层还缺什么](#本层还缺什么)

---

## 1.1 逻辑块：LUT / FF / 进位链

### 知识要点

- **K-LUT**：2^K 个配置 SRAM 位 + 一棵 2^K:1 选择器树，可实现任意 K 输入布尔函数。主流器件 K=6。
- **可分裂 LUT（fracturable LUT）**：一个 K-LUT 内部本来就是两个 (K−1)-LUT 加一个 2:1 MUX。把两个小 LUT 的输出都引出来，就能在“一个 K 输入函数”和“两个共享输入的小函数”之间切换。Xilinx 的 LUT6_2、Intel 的 ALM 都是这个思路。
- **BLE（Basic Logic Element）**：LUT + 触发器 + 输出选择器（选“寄存输出”还是“组合直通”）。
- **算术模式**：把 LUT 再拆小（图中是 (K−2)-LUT），两个小 LUT 的输出送进一位全加器；进位 `Cin → Cout` 走**专用进位链**，纵向直连相邻 BLE，不经过通用布线，所以加法器很快。
- **逻辑簇（CLB / LAB）**：N 个 BLE + **局部交叉开关（local crossbar）**。簇的 I 个外部输入和 N 个 BLE 的反馈输出，经每个 LUT 输入前的一个选择器送进 LUT。
- **架构参数**（VTR / 学术界通用记号）：`K` LUT 输入数，`N` 每簇 BLE 数，`I` 每簇输入引脚数，`W` 布线通道宽度，`Fc_in / Fc_out` 引脚到通道的连接比例，`Fs` 开关盒灵活度。
- **商用器件对照**：Xilinx 7 系列一个 slice = 4×LUT6 + 8×FF + CARRY4（UltraScale 起一个 CLB = 8×LUT6 + 16×FF + CARRY8）；Intel Stratix/Arria 一个 LAB = 10 个 ALM，每个 ALM 有 8 个输入、2 个全加器、4 个 FF。

### 图：学术界的“标准逻辑块”画法

<p align="center"><a href="svg/fpga_baseline_logic_block__kratos2024.svg"><img src="svg/fpga_baseline_logic_block__kratos2024.svg" width="680" alt="基线 FPGA 逻辑块结构（VTR 架构探索用）"></a></p>

> **基线 FPGA 逻辑块结构（VTR 架构探索用）** — Xilai Dai, Yuzong Chen, Mohamed S. Abdelfattah, *Kratos: An FPGA Benchmark for Unrolled DNNs with Fine-Grained Sparsity and Mixed Precision*, **FPL 2024**，原图 Fig. 4 · [arXiv:2407.06033](https://arxiv.org/abs/2407.06033) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：学术界做架构探索（VTR）时常用的基线逻辑块。一个簇里有 N 个 BLE，每个 BLE 可以工作在“可分裂 K-LUT”或“算术”两种模式；输入经左侧的局部交叉开关进来，输出 O1 到 O4 回到布线通道，也反馈回交叉开关。  
> 用色：<img src="palette/fpga_baseline_logic_block__kratos2024.svg" height="28" alt="palette">


**画法要点**

- 信号**从左到右**：左侧竖排是局部交叉开关（一组竖线 + 选择器），中间是 LUT，右侧是 FF 和输出选择器，最右是输出引脚 `O1…O4`。
- **用底色分区**：两种工作模式（Fracturable K-LUT / Arithmetic Mode）各占一个浅灰虚线框，框名写在左下角；局部交叉开关单独一个灰框，名字竖排。
- **只给主角上色**：LUT、模式选择 MUX、加法器用橙色描边 + 浅橙填充，其余 MUX / FF 一律灰色。读者一眼能看到“可配置的核心”。
- 重复结构不画全：`⋮` 表示省略的输入，底部一条扁灰框写 `BLE` 加 `⋮ N BLEs` 表示“以下重复 N 个”。
- 进位链画成**竖直向下**的箭头并标 `Cout`，与水平的数据流方向正交，这是进位链最通用的画法。
- 斜体粗体写参数（*I input pins*、*K mux / BLE*、*W routing channel*），正体写模块名。

### 图：Intel ALM 及其改进（同一张图的三个版本）

<p align="center"><a href="svg/alm_stratix10_baseline__doubleduty2025.svg"><img src="svg/alm_stratix10_baseline__doubleduty2025.svg" width="600" alt="基线 Stratix-10 ALM 结构"></a></p>

> **基线 Stratix-10 ALM 结构** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 2a · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：Intel Stratix 10 的 ALM 基线结构：4 个 4-LUT 逐级合成 5-LUT 和 6-LUT，两个全加器串在自上而下的进位链上，右侧是四路可选寄存的输出。后面两张图都是在它上面做改动。  
> 用色：<img src="palette/alm_stratix10_baseline__doubleduty2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/alm_double_duty_dd5__doubleduty2025.svg"><img src="svg/alm_double_duty_dd5__doubleduty2025.svg" width="600" alt="Double-Duty-5 ALM：LUT 与加法链可同时使用"></a></p>

> **Double-Duty-5 ALM：LUT 与加法链可同时使用** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 2b · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：在基线 ALM 的加法器输入前加一级选择器（AddMux），外部信号 Z1 到 Z4 可以绕过 LUT 直接进加法器。这样加法器在用的时候，前面的 LUT 还能腾出来实现别的逻辑。红色部分就是新增的内容。  
> 用色：<img src="palette/alm_double_duty_dd5__doubleduty2025.svg" height="28" alt="palette">


<p align="center"><a href="svg/alm_double_duty_dd6__doubleduty2025.svg"><img src="svg/alm_double_duty_dd6__doubleduty2025.svg" width="600" alt="Double-Duty-6 ALM"></a></p>

> **Double-Duty-6 ALM** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 2c · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：同一思路的另一个版本（原文称 DD6）。和上一张图逐处对照，看 5-LUT、6-LUT 的输出和 AddMux 的接法有什么不同。  
> 用色：<img src="palette/alm_double_duty_dd6__doubleduty2025.svg" height="28" alt="palette">


**知识要点**

- 基线 ALM：4 个 4-LUT，两两组合成 5-LUT，再合成 6-LUT；两个全加器夹在 4-LUT 和输出之间，进位自上而下。
- 传统 ALM 用了加法器时，前面的 LUT 只能给加法器“打下手”。Double Duty 在加法器输入前加一级 **AddMux**，让外部信号 `Z1–Z4` 直接进加法器，于是同一个 ALM 里 **LUT 和加法链可以各干各的**。

**画法要点**

- 三张图**版式完全一致**，只叠加改动：新增的直连线用**红色粗线**，新增的选择器用**浅红填充**，并铺一块更浅的红色底衬；读者做“找不同”即可。
- 5-LUT / 6-LUT 这类“由小 LUT 合成的大 LUT”画成**窄梯形**并上色（蓝 / 紫），和真正存配置位的 4-LUT（灰色大方框）区分开。
- 输出端口名用两种颜色的字分组（O1、O3 橙色，O2、O4 蓝色），让颜色承担分类信息。

<p align="center"><a href="svg/addmux_crossbar__doubleduty2025.svg"><img src="svg/addmux_crossbar__doubleduty2025.svg" width="420" alt="AddMux 交叉开关：逻辑块输入到加法链直连路径"></a></p>

> **AddMux 交叉开关：逻辑块输入到加法链直连路径** — Junius Pun et al., *Double Duty: FPGA Architecture to Enable Concurrent LUT and Adder Chain Usage*, **FPL 2025**，原图 Fig. 3 · [arXiv:2507.11709](https://arxiv.org/abs/2507.11709) · [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0)  
> **讲解**：新增的 AddMux 交叉开关：把逻辑块已有的输入接到加法链的直连输入 Z1 到 Z4 上，让这些信号不经过 LUT 就能到达加法器。  
> 用色：<img src="palette/addmux_crossbar__doubleduty2025.svg" height="28" alt="palette">


---

## 1.2 块存储器 BRAM

### 知识要点

- **BRAM 的组成**：存储单元阵列（SRAM 位单元）+ 行译码器（驱动字线）+ 列译码器 / 列选择器 + 预充电 + **灵敏放大器（读）** + **写驱动（写）** + 位宽可配置译码逻辑。
- **真双端口**：上述读写电路有 A、B 两套，分别从阵列上下（或左右）接入。
- **与布线的接口**：地址 / 数据 / 控制信号经**输入交叉开关**进来，读出数据经**输出交叉开关**回到通用布线。
- **容量与位宽**：Intel M20K 为 20 Kb（512×40、1024×20、2048×10 …）；Xilinx RAMB36 为 36 Kb，可拆成两个 RAMB18。深度 × 宽度可配置，靠列选择（图中的 `4:1 MUX`）实现。
- **存内计算（Compute-in-BRAM）**：同时拉高两条字线，位线上就得到两行数据的 AND / NOR，再配合灵敏放大器旁的少量逻辑做位串行加法；或者像 BRAMAC 那样加一小块 dummy 阵列和加法器专做乘加。这是近几年 FPGA 架构方向的热点。

### 图：BRAM 顶层结构

<p align="center"><a href="svg/bram_top_level_cim__comefa2022.svg"><img src="svg/bram_top_level_cim__comefa2022.svg" width="600" alt="FPGA BRAM 顶层逻辑结构（存内计算新增模块高亮）"></a></p>

> **FPGA BRAM 顶层逻辑结构（存内计算新增模块高亮）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 4 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：FPGA BRAM 的顶层逻辑结构，红框是为存内计算新增或修改的模块。原图题特别说明：图上两个端口的灵敏放大器画得很远，但在物理版图里它们是相邻的，所以才有条件在旁边加一组处理单元。  
> 用色：<img src="palette/bram_top_level_cim__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_m20k_cim_top__bramac2023.svg"><img src="svg/bram_m20k_cim_top__bramac2023.svg" width="640" alt="基于 Intel M20K 改造的 BRAMAC 顶层框图"></a></p>

> **基于 Intel M20K 改造的 BRAMAC 顶层框图** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 1 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：在 Intel M20K 上改出来的 BRAMAC：主阵列不动，另外加了一个 7×160 的小阵列（dummy array）、符号扩展选择器、精度可配置的加法器和一个内嵌状态机，专门用来算乘加。新增模块全部是橙色。  
> 用色：<img src="palette/bram_m20k_cim_top__bramac2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_m20k_m4bram_top__m4bram2023.svg"><img src="svg/bram_m20k_m4bram_top__m4bram2023.svg" width="600" alt="基于 M20K 改造的 M4BRAM 顶层结构"></a></p>

> **基于 M20K 改造的 M4BRAM 顶层结构** — Yuzong Chen, Jordan Dotzel, Mohamed S. Abdelfattah, *M4BRAM: Mixed-Precision Matrix-Matrix Multiplication in FPGA Block RAMs*, **FPT 2023**，原图 Fig. 4 · [arXiv:2311.02758](https://arxiv.org/abs/2311.02758) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：M4BRAM 的顶层结构，同样基于 M20K，新增模块为橙色。可以和上面的 BRAMAC 对照，看两者新增的模块有什么差别。  
> 用色：<img src="palette/bram_m20k_m4bram_top__m4bram2023.svg" height="28" alt="palette">


**画法要点**（三篇论文画的是同一种结构，可以对照着学）

- **阵列居中，外围电路环绕**：行译码器放左右，预充电 / 灵敏放大器 / 写驱动放上下，输入、输出交叉开关画成最左、最右两条竖长条。这是存储器框图的固定版式。
- **双端口用两种颜色贯穿到底**：BRAMAC 图里端口 A 全部用红（线、框、位宽标注），端口 B 全部用蓝；阵列里每个 Cell 同时接红蓝两组线。
- **“这是我加的”要一眼可见**：CoMeFa 用**红色粗边框**圈出新增 / 修改的模块；BRAMAC、M4BRAM 用**橙色填充**并在图题里写明 “new circuit blocks are orange-shaded”。原有模块保持白底黑框。
- **位宽**：短斜线 + 数字（`40b`、`160b`）；双向数据用双向箭头。
- CoMeFa 图是“按功能上色”（译码器蓝、读写电路黄、时序逻辑紫），颜色多且饱和；BRAMAC 图是“按端口上色”，颜色少而克制。后者更接近近年顶会的主流风格。

### 图：三种 BRAM 存内计算方案的数据流对比

<p align="center"><a href="svg/bram_cim_dataflow_compare__m4bram2023.svg"><img src="svg/bram_cim_dataflow_compare__m4bram2023.svg" width="680" alt="三种 BRAM 存内计算方案的顶层数据流对比"></a></p>

> **三种 BRAM 存内计算方案的顶层数据流对比** — Yuzong Chen, Jordan Dotzel, Mohamed S. Abdelfattah, *M4BRAM: Mixed-Precision Matrix-Matrix Multiplication in FPGA Block RAMs*, **FPT 2023**，原图 Fig. 2 · [arXiv:2311.02758](https://arxiv.org/abs/2311.02758) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：三种 BRAM 存内计算方案（CCB、CoMeFa、BRAMAC）的顶层数据流并排对比，假设数据字宽 4 位。对照着看：操作数放在阵列的哪里，运算发生在哪里，结果写回哪里。  
> 用色：<img src="palette/bram_cim_dataflow_compare__m4bram2023.svg" height="28" alt="palette">


### 图：存内计算的处理单元与时序

<p align="center"><a href="svg/bram_cim_pe_dual_port__comefa2022.svg"><img src="svg/bram_cim_pe_dual_port__comefa2022.svg" width="520" alt="BRAM 存内计算处理单元（CoMeFa-D）"></a></p>

> **BRAM 存内计算处理单元（CoMeFa-D）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 5 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：存内计算处理单元的一种实现（原文的 CoMeFa-D）。它夹在灵敏放大器（SA）和写驱动（WD）之间，对位线上同时读出的数据做位串行运算，再写回阵列。  
> 用色：<img src="palette/bram_cim_pe_dual_port__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_cim_pe_area__comefa2022.svg"><img src="svg/bram_cim_pe_area__comefa2022.svg" width="520" alt="BRAM 存内计算处理单元（CoMeFa-A）"></a></p>

> **BRAM 存内计算处理单元（CoMeFa-A）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 6 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：处理单元的另一种实现（原文的 CoMeFa-A）。和上一张图对照着看：同样的功能，电路组织方式不同，图中用颜色区分了各组信号。  
> 用色：<img src="palette/bram_cim_pe_area__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_cim_rw_cycle__comefa2022.svg"><img src="svg/bram_cim_rw_cycle__comefa2022.svg" width="480" alt="单周期内的读-算-写时序"></a></p>

> **单周期内的读-算-写时序** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 7 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：一个时钟周期内各控制信号的先后顺序：预充电、读字线、读选择、灵敏放大器使能、写字线、写选择、写驱动使能。读时序图时先看左侧信号名的分组，再看彩色小方块标出的关键时刻。  
> 用色：<img src="palette/bram_cim_rw_cycle__comefa2022.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_dummy_array_circuit__bramac2023.svg"><img src="svg/bram_dummy_array_circuit__bramac2023.svg" width="640" alt="BRAMAC 电路模块：双端口 dummy 阵列等"></a></p>

> **BRAMAC 电路模块：双端口 dummy 阵列等** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 3 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：BRAMAC 的三块关键电路：(a) 双端口的 dummy 阵列，(b) 可配置的符号扩展选择器（五个相同模块里画了一个），(c) 带读写电路的一位全加器。  
> 用色：<img src="palette/bram_dummy_array_circuit__bramac2023.svg" height="28" alt="palette">


<p align="center"><a href="svg/bram_mac_pipeline__bramac2023.svg"><img src="svg/bram_mac_pipeline__bramac2023.svg" width="640" alt="4-bit MAC2 的流水时序"></a></p>

> **4-bit MAC2 的流水时序** — Yuzong Chen, Mohamed S. Abdelfattah, *BRAMAC: Compute-in-BRAM Architectures for Multiply-Accumulate on FPGAs*, **FCCM 2023**，原图 Fig. 5 · [arXiv:2304.03974](https://arxiv.org/abs/2304.03974) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：4 位乘加运算在两个变体里的流水时序。横轴是周期，每格写这一拍读哪行、算什么、写回哪行；相邻两次运算有重叠的周期，用虚线标出。  
> 用色：<img src="palette/bram_mac_pipeline__bramac2023.svg" height="28" alt="palette">


**画法要点**

- 晶体管级 / 门级电路图用标准符号：灵敏放大器画成三角形（内写 `SA`），写驱动画成三角形（内写 `WD`），选择器画梯形。
- **时序图**：信号名竖排在左，波形用粗黑线，总线用“交叉网纹 + 六边形数据眼”表示，用彩色小方块标出关键事件所在的周期。
- **流水线时序表**：横轴是周期编号，每行是一个操作，格子里写这一拍在做什么，重叠（overlap）区域用虚线标出。

---

## 1.3 DSP 与新型硬核块

### 知识要点

- **DSP 硬核**是“预加器 → 乘法器 → 后加器 / 累加器”三段式数据通路，各段之间有可旁路的流水寄存器。Xilinx DSP48E2：27 位预加器、27×18 乘法器、48 位 ALU；Intel DSP：两个 18×19 或一个 27×27。DSP48E2 的数据通路图放在第 3 层（运算结构）里：

<p align="center"><a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg"><img src="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg" width="520" alt="DSP48E2 简化数据通路（预加器→乘法器→累加器）"></a></p>

> **DSP48E2 简化数据通路（预加器→乘法器→累加器）** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 1 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：DSP48E2 的简化数据通路：A 和 D 先在预加器里相加，再和 B 相乘，最后与 C 或级联输入相加；每一段之间都有寄存器。  
> 用色：纯黑白灰


- **面向 AI 的硬核块**：在 DSP 之外增加专做张量运算的块，例如 Intel Stratix 10 NX 的 AI Tensor Block、学术界的 Tensor Slice。下面的 Systolic Sparse Tensor（SST）slice 是把一个 4×4 脉动阵列做成硬核，并支持多种稀疏模式。
- 硬核块与通用布线的接口同样是**输入 / 输出引脚 + 专用级联线**（图中的 dedicated inputs / outputs），级联线只连相邻的同类硬核，不占通用布线。

### 图：把脉动阵列做成 FPGA 硬核

<p align="center"><a href="svg/sst_slice_arch__sst2025.svg"><img src="svg/sst_slice_arch__sst2025.svg" width="560" alt="Systolic Sparse Tensor slice 硬核结构"></a></p>

> **Systolic Sparse Tensor slice 硬核结构** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 2 · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：硬核内部是 4×4 的脉动稀疏单元（SPE）阵列。a、b 两路数据先经过阶梯状的寄存器组对齐，再从左、上两侧进入阵列，结果 c 从右下输出；虚线是只连相邻硬核的专用级联口。  
> 用色：<img src="palette/sst_slice_arch__sst2025.svg" height="28" alt="palette">


**画法要点**

- 硬核边界用一个**浅紫色细框**圈起来，框内右上角写硬核名；框外的箭头就是它与 FPGA 布线的接口。
- **线型区分信号来源**：实线 = 来自通用布线，**虚线 = 专用级联线**（只连相邻硬核）；绿、蓝、浅橙三种颜色分别对应 b 数据、a 数据、结果 c，颜色从输入一直跟到输出。
- 阵列单元用统一的小方块 + 两行文字（`SPE` + 行列号）；寄存器组画成“三角形里放几个带时钟标记的小方块”，表示脉动阵列需要的阶梯状延迟。
- 注释文字放在框外，用**虚线箭头**指向所说明的部件，不压住电路。

<p align="center"><a href="svg/sst_sparse_element_modes__sst2025.svg"><img src="svg/sst_sparse_element_modes__sst2025.svg" width="680" alt="脉动稀疏单元的各稀疏模式"></a></p>

> **脉动稀疏单元的各稀疏模式** — Endri Taka et al., *Systolic Sparse Tensor Slices: FPGA Building Blocks for Sparse and Dense AI Acceleration*, **FPGA 2025**，原图 Fig. 3 · [arXiv:2502.03763](https://arxiv.org/abs/2502.03763) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：单个脉动稀疏单元在各种稀疏模式下的等效结构。原图为了清楚，省略了模式切换用的选择器。  
> 用色：<img src="palette/sst_sparse_element_modes__sst2025.svg" height="28" alt="palette">


---

## 1.4 器件级排布

### 知识要点

- 现代 FPGA 是**列式结构**：逻辑块（LB）、DSP、BRAM 各占整列，列与列之间是布线通道。DSP / BRAM 列的密度是架构设计的一个可调参数（面向深度学习的架构会加密这两类列）。
- 更进一步的器件把**硬核加速块**和**片上网络（NoC）**也嵌进织构：NoC 路由器按网格分布，硬核块放在织构旁边，通过 NoC 与可编程逻辑通信。

### 图：列式排布与新型器件

<p align="center"><a href="svg/fpga_column_layouts__koios2021.svg"><img src="svg/fpga_column_layouts__koios2021.svg" width="560" alt="FPGA 列式版图（LB / DSP / BRAM 列排布）"></a></p>

> **FPGA 列式版图（LB / DSP / BRAM 列排布）** — Aman Arora et al., *Koios: A Deep Learning Benchmark Suite for FPGA Architecture and CAD Research*, **FPL 2021**，原图 Fig. 5 · [arXiv:2106.07087](https://arxiv.org/abs/2106.07087) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：架构探索里用到的几种器件列排布。B 是 BRAM 列，L 是逻辑块列，D 是 DSP 列。上面一组从基线逐步加密硬核列，下面一组分别加重 DSP 或 BRAM 的比例。  
> 用色：<img src="palette/fpga_column_layouts__koios2021.svg" height="28" alt="palette">


<p align="center"><a href="svg/rad_fpga_noc_accel__radsim2022.svg"><img src="svg/rad_fpga_noc_accel__radsim2022.svg" width="520" alt="RAD 器件示例：FPGA 织构 + 硬核加速块 + 片上网络"></a></p>

> **RAD 器件示例：FPGA 织构 + 硬核加速块 + 片上网络** — Andrew Boutros, Eriko Nurvitadhi, Vaughn Betz, *RAD-Sim: Rapid Architecture Exploration for Novel Reconfigurable Acceleration Devices*, **FPL 2022**，原图 Fig. 1 · [arXiv:2301.04767](https://arxiv.org/abs/2301.04767) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：一种新型可重构器件的示意：常规 FPGA 织构，旁边一组粗粒度的加速硬核，再加一张贯穿全片的分组交换片上网络，负责各部分之间的通信。  
> 用色：<img src="palette/rad_fpga_noc_accel__radsim2022.svg" height="28" alt="palette">


**画法要点**

- 列式排布不用画真实版图，**一行字母方块**就够：`B / L / D` 分别表示 BRAM / 逻辑 / DSP 列，三种浅色（绿 / 蓝 / 粉）区分，末尾 `…` 表示周期重复。多行并排就能比较不同架构。
- 器件级示意图常用**斜投影的 2.5D 画法**：把芯片画成一块倾斜的板，网格是可编程织构，红色的网格线与节点是片上网络（链路与路由器），黄色块是加速硬核，周围用引线标注各类资源。

---

## 本层还缺什么

下面这些内容在这一轮没有找到“顶刊顶会 + CC 许可 + 矢量原图”的来源，所以暂时没有图，后续补充：

- **布线结构**：开关盒（switch block）、连接盒（connection block）、线段长度、布线选择器的晶体管级结构。
- **时钟网络**（全局缓冲、时钟树 / 时钟脊）、**I/O 块**、**配置存储与位流**。
- **Xilinx 官方 slice / CLB 结构图、DSP48E2 完整框图**：这些在厂商用户手册（UG474、UG574、UG579）里，版权归厂商，不能放进仓库；经典论文里的对应图见 [仅索引清单](../INDEX_ONLY.md#第1层--fpga-组件与结构)。
