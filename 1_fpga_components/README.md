<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->

# 第1层 · FPGA 组件与结构

FPGA 器件内部能看到的“零件”：逻辑块（LUT / FF / 进位链）、块存储器（BRAM）、DSP 与新型硬核块、以及它们在器件上的排布。
本页所有图都是顶会论文作者的原图（FPGA / FCCM / FPL / FPT），图下标注出处、原图号、许可和该图实际用到的颜色。

**目录**：[1.0 先认识零件](#10-先认识零件fpga-里有哪些资源) · [1.1 逻辑块](#11-逻辑块lut--ff--进位链) · [1.2 块存储器 BRAM](#12-块存储器-bram) · [1.3 硬核块](#13-dsp-与新型硬核块) · [1.4 器件级排布](#14-器件级排布) · [本层还缺什么](#本层还缺什么)

---

## 1.0 先认识零件：FPGA 里有哪些资源

后面几节的论文图，一张图里往往同时出现七八种零件。这一节先把它们拆开，一个一个认：每种资源是什么、两家厂商各自怎么叫、在论文图里长什么样。认全了再去看 1.1 之后的整图，剩下的问题就只有“它们是怎么连起来的”。

表格里的小图**全部是从本库收录的论文原图上裁下来的局部**：只裁剪，不重画、不改色、不改字，图下的小字写明裁自哪张图。许可不允许改动的图（带 ND 的）不能裁，就把整张图放出来，配一张“图中标注 → 中文 → 作用”的对照表。

### 一张表看全

FPGA 里的东西可以粗分成三类：**做逻辑的**（LUT、触发器、进位链，打包成逻辑块）、**现成的硬核**（存储器、乘法器这类用 LUT 搭不划算的功能）、**把它们连起来的布线**。时钟、I/O、配置存储是让这三类能工作的配套设施。

| 资源 | 是什么 | AMD（Xilinx）的叫法 | Intel（Altera）的叫法 | 论文图里通常怎么画 | 详见 |
|---|---|---|---|---|---|
| **查找表 LUT** | 存着 2^K 个配置位的小存储器，K 个输入当地址读出 1 位，能实现任意 K 输入的逻辑函数 | LUT6，可拆成两个共享输入的 LUT5 | ALM 里的 4 个 4-LUT，可拼成一个 6-LUT | 写着 `LUT` 的方框 | [1.1](#11-逻辑块lut--ff--进位链) |
| **触发器 FF** | 存 1 位状态，时钟沿更新，紧跟在 LUT 后面 | 每个 LUT 配 2 个 FF | 每个 ALM 有 4 个 FF | 小方框，一角带时钟三角 | [1.1](#11-逻辑块lut--ff--进位链) |
| **进位链** | 相邻逻辑单元之间专用的加法进位通路，不走通用布线 | CARRY4（7 系列）、CARRY8（UltraScale 起） | 每个 ALM 有 2 个全加器，进位纵向直连 | 圆圈加号，加竖直方向的 `Cin`、`Cout` 箭头 | [1.1](#11-逻辑块lut--ff--进位链) |
| **逻辑块** | 若干组“LUT + FF + 进位”加一个局部互连，是可编程织构的基本格子 | slice，再组成 CLB | ALM，10 个组成一个 LAB | 虚线框或底色圈出的一组，重复的部分用 `⋮` 省略 | [1.1](#11-逻辑块lut--ff--进位链) |
| **LUT 当存储器用** | 把 LUT 里的配置位当成小 RAM 或移位寄存器，几十位的小表不必占用 BRAM | 分布式 RAM、SRL（只有 SLICEM 类的 slice 支持） | MLAB（640 位） | 本库暂无图 | 无 |
| **块存储器 BRAM** | 整块的双端口 SRAM，几十 Kb 一块 | RAMB36（36 Kb，可拆成两个 RAMB18） | M20K（20 Kb） | 中间一块方格阵列，四周环绕译码器和读写电路 | [1.2](#12-块存储器-bram) |
| **大容量存储** | 更大更密的片上 RAM，位宽和端口不如 BRAM 灵活 | UltraRAM（URAM288，288 Kb） | eSRAM（部分型号） | 和 BRAM 类似，或只画成一个方块 | [第 3 层](../3_fpga_arithmetic/README.md) |
| **DSP 块** | 硬核乘法器，前后各带一个加法器，级间有寄存器 | DSP48E1（25×18）、DSP48E2（27×18）、DSP58（27×24） | 可变精度 DSP：两个 18×19 或一个 27×27 | 圆圈叉号（乘）和圆圈加号（加）串成一条数据通路 | [1.3](#13-dsp-与新型硬核块)、[第 3 层](../3_fpga_arithmetic/README.md) |
| **布线** | 布线通道里一段段的金属线，加上连接盒（线接到逻辑块引脚）和开关盒（线接到线）；通常占可编程织构面积的一半以上 | 互连、开关矩阵 | 行、列互连 | 一组平行线加梯形选择器 | 本节下文 |
| **时钟** | 把时钟低偏斜地送到全片的专用网络，加上做倍频、分频、移相的锁相环 | BUFG、MMCM、PLL | 全局时钟网络、IOPLL | 本库暂无图 | 无 |
| **I/O 与收发器** | 引脚驱动、串并转换、高速串行收发器 | IOB、ISERDES、OSERDES、GT 收发器 | IOE、LVDS SERDES、收发器 | 本库暂无图 | 无 |
| **配置存储** | 决定以上所有零件“当什么用、怎么连”的 SRAM 位，上电时由位流写入 | 配置存储器，位流是 `.bit` 文件 | CRAM，位流是 `.sof` 文件 | 带叉的小方框 | 本节 BRAM 图 |

**数量级**：以 ZCU102 开发板上的 XCZU9EG 为例，片上有 274,080 个 LUT、548,160 个触发器、912 块 36 Kb 的 BRAM 和 2,520 个 DSP48E2；ZCU104 上的 XCZU7EV 是 230,400 个 LUT、312 块 BRAM、96 块 UltraRAM 和 1,728 个 DSP（数字取自 AMD 器件手册 DS891）。逻辑是几十万的量级，硬核是几百到几千的量级，所以论文的资源表里 LUT 常以“k”为单位，BRAM 和 DSP 直接数个数。

### 逻辑块里的零件

下面 8 张小图裁自同一张图：学术界做架构研究时最常用的“标准逻辑块”。整图和画法分析在 [1.1](#11-逻辑块lut--ff--进位链)。

| 零件 | 论文图里的样子 | 是什么，怎么认 |
|---|---|---|
| **LUT**<br>查找表 | <a href="parts/lut.svg"><img src="parts/lut.svg" width="200" alt="LUT 查找表"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 一块存着配置位的小存储器：K 个输入当地址，读出其中 1 位，所以能实现任意 K 输入的逻辑函数。画法就是一个写着 `LUT` 的方框，输入在左，输出在右，`⋮` 表示还有几根输入没画出来。框里写 `(K-1)-LUT`，意思是它比完整的 K-LUT 少一个输入，是半个 K-LUT。 |
| **MUX**<br>选择器 | <a href="parts/mux.svg"><img src="parts/mux.svg" width="90" alt="MUX 选择器"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 多选一的开关。**梯形**是它的固定画法：宽边进，窄边出，从斜边进去的线是选择端。这个橙色 MUX 由 LUT 的第 K 个输入控制，所以选择端画出来了；FPGA 里更多的 MUX 由配置位控制（图里灰色的那些），选择端通常省略不画。 |
| **可分裂 LUT** | <a href="parts/frac_lut.svg"><img src="parts/frac_lut.svg" width="260" alt="可分裂 LUT"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 一个 K-LUT 本来就是“两个 (K−1)-LUT 加一个 2:1 MUX”。把下面那个小 LUT 的输出也单独引出去，同一块硬件就能在“一个 K 输入函数”和“两个小函数”之间选。底色框圈出一种工作模式，左下角的字是模式名。 |
| **触发器**和**输出选择器** | <a href="parts/ff_outmux.svg"><img src="parts/ff_outmux.svg" width="220" alt="触发器与输出选择器"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | `FF` 是触发器，在时钟沿存 1 位；框左下角的小三角是时钟输入的记号，时钟线本身通常不画。后面的灰色 MUX 由配置位控制，选“经过 FF 的寄存输出”还是“绕过 FF 的组合输出”。输出 `O1` 上的圆点表示它还接到一根竖线上，这根线把输出送回逻辑块的输入端，叫**局部反馈**。 |
| **全加器**和**进位链** | <a href="parts/adder_carry.svg"><img src="parts/adder_carry.svg" width="110" alt="全加器与进位链"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 圆圈加号是一位全加器。左边两根线是两个小 LUT 送来的加数，右边是和；**竖直方向**的线是进位，从上一位进来，再送往下一位。进位走相邻单元之间的专用连线，不绕通用布线，所以 FPGA 上的加法器很快。 |
| **算术模式** | <a href="parts/arith_mode.svg"><img src="parts/arith_mode.svg" width="260" alt="算术模式"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 逻辑单元的另一种工作模式：每个 (K−1)-LUT 再对半拆成两个 (K−2)-LUT，输出送进全加器，一个单元能做 2 位加法。上下两个加法器之间的竖线，加上底部送往下一个单元的 `Cout`，连起来就是进位链。 |
| **局部交叉开关** | <a href="parts/local_xbar.svg"><img src="parts/local_xbar.svg" width="100" alt="局部交叉开关"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 逻辑块内部的小型互连。左边的竖线是逻辑块的 `I` 根输入和各单元输出绕回来的反馈线；每个 LUT 输入前有一个 MUX，从这些竖线里挑一根接上，线上的圆点表示“这个 MUX 可以选到这根线”。`K mux / BLE` 是说每个单元有 K 个这样的 MUX。 |
| **重复的单元** | <a href="parts/ble_stack.svg"><img src="parts/ble_stack.svg" width="260" alt="BLE 的重复"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 一个逻辑块里有 N 个相同的单元（BLE，Basic Logic Element）。图里只细画一个，其余用一条写着 `BLE` 的扁框加 `⋮ N BLEs` 带过。从上面进来的箭头是上一个单元传下来的进位。 |

Intel 的逻辑单元叫 ALM，零件相同，画法略有区别。下面 4 张小图裁自 Stratix 10 的 ALM 结构图（整图同样在 1.1）。

| 零件 | 论文图里的样子 | 是什么，怎么认 |
|---|---|---|
| **4-LUT** | <a href="parts/alm_4lut.svg"><img src="parts/alm_4lut.svg" width="140" alt="ALM 里的 4-LUT"></a><br><sub>裁自 <a href="svg/alm_stratix10_baseline__doubleduty2025.svg">Pun et al., FPL 2025, Fig. 2a</a> · CC BY-SA 4.0</sub> | ALM 里真正存配置位的是 4 个 4 输入 LUT，画成灰色的大方框。 |
| **全加器** | <a href="parts/alm_adder.svg"><img src="parts/alm_adder.svg" width="110" alt="ALM 里的全加器"></a><br><sub>裁自 <a href="svg/alm_stratix10_baseline__doubleduty2025.svg">Pun et al., FPL 2025, Fig. 2a</a> · CC BY-SA 4.0</sub> | 还是圆圈加号，这张图给它填了浅橙色。每个 ALM 有两个，`Cin` 从上面进来，进位竖直往下传。 |
| **5-LUT、6-LUT** | <a href="parts/alm_56lut.svg"><img src="parts/alm_56lut.svg" width="100" alt="5-LUT 与 6-LUT"></a><br><sub>裁自 <a href="svg/alm_stratix10_baseline__doubleduty2025.svg">Pun et al., FPL 2025, Fig. 2a</a> · CC BY-SA 4.0</sub> | 窄梯形，本质是 MUX：两个 4-LUT 的输出经它二选一，就合成了一个 5-LUT；两个 5-LUT 再经一个 MUX 合成 6-LUT。画成梯形并上色（蓝、紫），是为了和真正存配置位的 4-LUT 区分开。 |
| **输出级** | <a href="parts/alm_outstage.svg"><img src="parts/alm_outstage.svg" width="130" alt="ALM 的输出级"></a><br><sub>裁自 <a href="svg/alm_stratix10_baseline__doubleduty2025.svg">Pun et al., FPL 2025, Fig. 2a</a> · CC BY-SA 4.0</sub> | 竖长的方框、底边带三角的是触发器，后面的 MUX 选寄存输出还是组合输出。一个 ALM 有 4 个这样的输出 `O1…O4`。 |

### 布线的零件

| 零件 | 论文图里的样子 | 是什么，怎么认 |
|---|---|---|
| **布线通道** | <a href="parts/routing_chan.svg"><img src="parts/routing_chan.svg" width="280" alt="布线通道"></a><br><sub>裁自 <a href="svg/fpga_baseline_logic_block__kratos2024.svg">Dai et al., FPL 2024, Fig. 4</a> · CC BY 4.0</sub> | 逻辑块之间成组的平行线段。`W` 是通道宽度，即一条通道里有多少根线。左下角的小梯形是一个连接 MUX：从通道里挑一根线，接到逻辑块的输入引脚。 |
| **连接盒**<br>connection block | <a href="parts/conn_block.svg"><img src="parts/conn_block.svg" width="260" alt="连接盒"></a><br><sub>裁自 <a href="svg/addmux_crossbar__doubleduty2025.svg">Pun et al., FPL 2025, Fig. 3</a> · CC BY-SA 4.0</sub> | 把布线通道接到逻辑块输入引脚的那一排 MUX（黄色底衬）。下方花括号收拢的是候选信号：横向、纵向通道上的线，以及相邻逻辑块的直连线。图里的数字是 Stratix 10 的规模：一个 LAB 有 60 个输入、40 个输出。 |

开关盒（switch block，在通道交叉处让线段转弯或直行的那组开关）目前没有找到许可合适的图，见[本层还缺什么](#本层还缺什么)。

### 块存储器 BRAM 里的零件

BRAM 的框图几乎都是同一个版式：存储阵列居中，四周是负责读写它的外围电路。下面这张图的许可不允许裁剪，所以整张放出，对照表在图后。

<p align="center"><a href="svg/bram_top_level_cim__comefa2022.svg"><img src="svg/bram_top_level_cim__comefa2022.svg" width="600" alt="FPGA BRAM 顶层逻辑结构（存内计算新增模块高亮）"></a></p>

> **FPGA BRAM 顶层逻辑结构（存内计算新增模块高亮）** — Aman Arora et al., *CoMeFa: Compute-in-Memory Blocks for FPGAs*, **FCCM 2022**，原图 Fig. 4 · [arXiv:2203.12521](https://arxiv.org/abs/2203.12521) · [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0)（禁止改画）  
> **讲解**：FPGA BRAM 的顶层逻辑结构，红框是为存内计算新增或修改的模块。原图题特别说明：图上两个端口的灵敏放大器画得很远，但在物理版图里它们是相邻的，所以才有条件在旁边加一组处理单元。  
> 用色：<img src="palette/bram_top_level_cim__comefa2022.svg" height="28" alt="palette">


| 图中标注 | 中文 | 作用 |
|---|---|---|
| Memory Cell Array | 存储单元阵列 | BRAM 的主体：SRAM 位单元排成的二维阵列。横向是字线（选中一行），纵向是位线（读写这一列的数据）。 |
| Row Decoder | 行译码器 | 把地址译成字线，选中阵列里的一行。 |
| Column Decoder | 列译码器 | 一行里存着好几个字，由它选出其中的哪几列。BRAM 的“深度 × 位宽”可以配置（如 512×40、1024×20），靠的就是列选择。 |
| Precharge | 预充电 | 每次读之前，先把位线充到高电平。 |
| Write Drivers and Sense Amplifiers | 写驱动与灵敏放大器 | 写：强驱动位线，把数据压进单元。读：把位线上很小的电压差放大成 0 或 1。 |
| Width-Configurable Decoder | 位宽可配置译码 | 配合列译码器实现可变位宽：按配置的位宽决定一次读写哪些列。 |
| Sequencing Logic | 时序控制逻辑 | 安排预充电、开字线、放大器使能这一串内部脉冲的先后顺序。 |
| Input Crossbar、Output Crossbar | 输入、输出交叉开关 | BRAM 与通用布线的接口，画成最左、最右两条竖长条：地址和写数据从左边进，读出的数据从右边出。 |
| `port_a_…`、`port_b_…` | 端口 A、端口 B | 真双端口：两套独立的地址、数据输入和数据输出。所以译码器、预充电、读写电路在阵列两侧各有一套。 |
| 带叉的小方框（`mode`） | 配置位 | 一个 SRAM 配置位，位流写进去之后就不再变。这里用它选普通存储模式还是存内计算模式。 |
| 红色粗边框 | 论文新增或修改的模块 | 这篇论文研究的是在 BRAM 里做计算，红框标出它新增或改动过的模块；其余模块是普通 BRAM 原有的。 |

### DSP 块里的零件

DSP 块是一条固定的数据通路：**预加器 → 乘法器 → 后加器**，每一级之间有寄存器。整张图收在第 3 层，这里先放一次：

<p align="center"><a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg"><img src="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg" width="520" alt="DSP48E2 简化数据通路（预加器→乘法器→累加器）"></a></p>

> **DSP48E2 简化数据通路（预加器→乘法器→累加器）** — Jan Sommer et al., *DSP-Packing: Squeezing Low-precision Arithmetic into FPGA DSP Blocks*, **FPL 2022**，原图 Fig. 1 · [arXiv:2203.11028](https://arxiv.org/abs/2203.11028) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0)  
> **讲解**：DSP48E2 的简化数据通路：A 和 D 先在预加器里相加，再和 B 相乘，最后与 C 或级联输入相加；每一段之间都有寄存器。  
> 用色：纯黑白灰


| 零件 | 论文图里的样子 | 是什么，怎么认 |
|---|---|---|
| **寄存器**和**位宽标注** | <a href="../3_fpga_arithmetic/parts/dsp_inreg.svg"><img src="../3_fpga_arithmetic/parts/dsp_inreg.svg" width="170" alt="输入寄存器与位宽标注"></a><br><sub>裁自 <a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg">Sommer et al., FPL 2022, Fig. 1</a> · CC BY 4.0</sub> | 带时钟三角的方框是一级流水寄存器，DSP 里的寄存器都可以配置成旁路。信号线上一道短斜线加一个数字表示位宽，这里输入 `A` 是 27 位。 |
| **预加器** | <a href="../3_fpga_arithmetic/parts/dsp_preadd.svg"><img src="../3_fpga_arithmetic/parts/dsp_preadd.svg" width="240" alt="预加器"></a><br><sub>裁自 <a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg">Sommer et al., FPL 2022, Fig. 1</a> · CC BY 4.0</sub> | `A` 和 `D` 先相加（或相减），结果再去做乘法。遇到 (a+d)×b 这种式子，例如对称 FIR 滤波器，就省掉了一个用 LUT 搭的加法器。 |
| **乘法器** | <a href="../3_fpga_arithmetic/parts/dsp_mult.svg"><img src="../3_fpga_arithmetic/parts/dsp_mult.svg" width="220" alt="乘法器"></a><br><sub>裁自 <a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg">Sommer et al., FPL 2022, Fig. 1</a> · CC BY 4.0</sub> | 圆圈里一个叉。DSP48E2 是 27×18 位有符号乘法，乘积扩展到 48 位后进入后面的加法器。 |
| **后加器**、输出寄存器、级联输出 | <a href="../3_fpga_arithmetic/parts/dsp_postadd.svg"><img src="../3_fpga_arithmetic/parts/dsp_postadd.svg" width="200" alt="后加器、输出寄存器与级联输出"></a><br><sub>裁自 <a href="../3_fpga_arithmetic/svg/dsp48e2_dataflow__sommer2022.svg">Sommer et al., FPL 2022, Fig. 1</a> · CC BY 4.0</sub> | 48 位加法器把乘积和 `C` 或级联输入 `Pin` 相加（图里从下方进来的两根线），得到输出 `P`。向上引出的 `Pcout` 直接连到相邻 DSP 的 `Pin`，是专用的级联线：乘加链靠它串起来，不占通用布线。 |

### 新型硬核块与器件排布里的零件

| 零件 | 论文图里的样子 | 是什么，怎么认 |
|---|---|---|
| **阵列单元** | <a href="parts/sst_spe.svg"><img src="parts/sst_spe.svg" width="170" alt="脉动阵列单元"></a><br><sub>裁自 <a href="svg/sst_slice_arch__sst2025.svg">Taka et al., FPGA 2025, Fig. 2</a> · CC BY 4.0</sub> | 脉动阵列这类规则结构，每个单元画成一样的小方块，写上名字和行列号（`SPE` 是这篇论文里处理单元的名字）。不同颜色的箭头是不同的数据：蓝色横向传 a，绿色纵向传 b，浅橙色是结果 c。 |
| **阶梯寄存器组** | <a href="parts/sst_regs.svg"><img src="parts/sst_regs.svg" width="150" alt="阶梯寄存器组"></a><br><sub>裁自 <a href="svg/sst_slice_arch__sst2025.svg">Taka et al., FPGA 2025, Fig. 2</a> · CC BY 4.0</sub> | 三角形里的小方块是寄存器（带时钟三角）。每一路比前一路多延迟一拍，排出来就是阶梯形，作用是让各路数据错开时间进入阵列。右边的大梯形还是 MUX。 |
| **硬核边界**和**专用级联线** | <a href="parts/sst_cascade.svg"><img src="parts/sst_cascade.svg" width="280" alt="硬核边界与专用级联输入"></a><br><sub>裁自 <a href="svg/sst_slice_arch__sst2025.svg">Taka et al., FPGA 2025, Fig. 2</a> · CC BY 4.0</sub> | 浅紫色细框是硬核块的边界，框内角上写硬核的名字。实线是来自通用布线的信号；**虚线**是专用级联线（`Dedicated inputs`），只连相邻的同类硬核，和 DSP 的 `Pcout → Pin` 是一回事。 |
| **按列排布** | <a href="../3_fpga_arithmetic/parts/col_floorplan.svg"><img src="../3_fpga_arithmetic/parts/col_floorplan.svg" width="280" alt="硬核块按列排布"></a><br><sub>裁自 <a href="../3_fpga_arithmetic/svg/hardblock_floorplan_block__rapidlayout2020.svg">Zhang et al., FPL 2020, Fig. 4</a> · CC0 1.0</sub> | 硬核资源在器件上整列分布：黄色竖条是 DSP48 列，蓝色是 BRAM 列，品红是 URAM 列，竖条之间主要是逻辑块（图里没画）。坐标轴是器件上的格点坐标，灰色区域是一个设计模块占用的范围。 |

零件认完了，下面按 1.1 到 1.4 的顺序看整图。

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

> **FPGA BRAM 顶层逻辑结构（存内计算新增模块高亮）**（这张图前面已经出现过，出处、讲解和用色见上文）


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

- **DSP 硬核**是“预加器 → 乘法器 → 后加器 / 累加器”三段式数据通路，各段之间有可旁路的流水寄存器。Xilinx DSP48E2：27 位预加器、27×18 乘法器、48 位 ALU；Intel DSP：两个 18×19 或一个 27×27。DSP48E2 的数据通路已经在 [1.0 节](#10-先认识零件fpga-里有哪些资源)拆开讲过，整图和它的各种用法在[第 3 层](../3_fpga_arithmetic/README.md)。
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

- **布线结构**：开关盒（switch block）、线段长度、布线选择器的晶体管级结构；连接盒（connection block）目前只有 1.0 节里的一张局部图。
- **时钟网络**（全局缓冲、时钟树 / 时钟脊）、**I/O 块**、**配置存储与位流**。
- **Xilinx 官方 slice / CLB 结构图、DSP48E2 完整框图**：这些在厂商用户手册（UG474、UG574、UG579）里，版权归厂商，不能放进仓库；经典论文里的对应图见 [仅索引清单](../INDEX_ONLY.md#第1层--fpga-组件与结构)。
