# scBridge-FM：跨测序平台单细胞转录组基础模型与虚拟基因扰动工作台

[![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-0f766e.svg)](#快速开始)
[![PyTorch 2.x](https://img.shields.io/badge/PyTorch-CUDA%20%7C%20MPS%20%7C%20CPU-2563eb.svg)](#跨平台硬件自适应)
[![License: MIT](https://img.shields.io/badge/License-MIT-7c3aed.svg)](LICENSE)

**scBridge-FM**（Single-Cell Bridge Foundation Model）是一个面向消费级本地算力（单卡 RTX 4060 8 GB / macOS Apple Silicon MPS / 纯 CPU）的开源单细胞转录组（scRNA-seq）基础模型与可解释虚拟基因扰动分析系统。

项目提出融合稀疏基因共表达图先验的线性复杂度基因 Transformer 架构 **BioGraph-ISAB**，在 5 套真实人类公开单细胞图谱（**71,658 个细胞**）上完成多器官自监督预训练、跨平台/跨队列注释与 12 组系统消融，并构建集 **公理化积分梯度标志基因归因**、**单/双基因计算机虚拟敲除（In-Silico Knockout）**、**开放集未见亚群发现** 与 **本地 32B Ollama / 离线知识库双模 GPTCelltype 命名** 于一体的零云端依赖交互式工作台。

---

## 核心特性

1. **BioGraph-ISAB 线性复杂度共表达基因骨干**：通过 $M=64$ 个可学习隐式基因调控程序瓶颈（Native SDPA，$O(G \cdot M)$）结合每层残差注入的对称归一化 Top-16 基因共表达图消息传递，将 Light（512 基因 / 4L / 1.22M）、Base（1024 基因 / 6L / 6.83M）乃至 Large（2048 基因 / 8L / 20.07M）的预训练峰值显存分别控制在 **1.74 GB、2.10 GB 与 3.63 GB**。
2. **多器官自监督预训练与跨平台域对齐**：联合掩码基因表达重建（MSE + Pearson $r$）与双视图随机 Dropout 对比学习（InfoNCE）进行 Stage-1 预训练；Stage-2 挂载类平衡余弦原型分类头与无监督 Deep CORAL 对齐，并完整内置 RBF-MMD、DANN、Linear Probe 与 LoRA（$r \in \{8, 16\}$）对照实现。
3. **四维生物学可解释与因果验证闭环**：
   - **公理化积分梯度归因**：经典标志基因 Top-10 命中率达 **45.11%**（显著超越 Deep MLP 的 36.83% 与 Scratch 的 32.97%）。
   - **单/双基因虚拟敲除引擎**：在胰岛 $\alpha$、$\beta$ 与腺泡细胞中，经典 Marker 敲除引发的潜空间漂移是 25 个随机对照基因的 **83.43×**（$p=9.75\times 10^{-5}$）、**49.73×**（$p=2.99\times 10^{-3}$）与 **17.64×**（$p=2.73\times 10^{-6}$），且 `IAPP+HADH`、`REG1A+PRSS1` 双敲均呈现显著超加性协同效应。
   - **开放集未见亚群检测**：融合余弦与马氏距离新颖性评分，自动触发 Wilcoxon DEG 差异基因挖掘。
   - **双模 GPTCelltype 命名与通路解读**：支持本地 Ollama 32B 文本模型（按需加载，`keep_alive=0` 自动释放显存）与零依赖离线经典标志基因知识库优雅降级。
4. **全本地化跨平台工程与零外部 CDN 工作台**：支持 Windows CUDA 与 macOS Apple Silicon MPS / CPU 自动分级，内置 3 套真实轻量 `.h5ad` 演示切片（`data/demo/`）与 `start_web.bat` / `start_web.sh` 一键启动脚本。

---

## 交互式 Web 工作台实拍

| 跨平台单细胞图谱注释与校正前后 UMAP | 计算机虚拟基因敲除潜空间漂移矢量场 |
| :---: | :---: |
| ![跨平台注释 UMAP](docs/ui_tab1_umap.png) | ![虚拟基因敲除矢量场](docs/ui_tab3_knockout.png) |

| 公理化积分梯度标志基因归因与 Marker 检验 | 本机实测消融、缩放律与论文图谱看板 |
| :---: | :---: |
| ![标志基因归因](docs/ui_tab2_markers.png) | ![实验基准看板](docs/ui_tab5_benchmarks.png) |

---

## 本地实测核心结果（RTX 4060 Laptop 8 GB）

### 1. 三器官跨平台与跨队列基准对比

| 基准队列 | 方法 | Accuracy | Macro-F1 | Rare Recall | scIB 综合分 | Batch Mixing |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **Human Pancreas** | PCA+kNN (Scanpy) | 97.48% | 89.92% | 90.48% | -- | -- |
| **Human Pancreas** | Logistic Regression | 97.27% | 92.63% | 100.00% | -- | -- |
| **Human Pancreas** | Deep MLP | 97.51% | 92.81% | 100.00% | -- | -- |
| **Human Pancreas** | scBridge-FM (Scratch) | 94.42% | 81.53% | 71.43% | 0.9150 | 0.9153 |
| **Human Pancreas** | **scBridge-FM (Pan-Organ Base)** | **96.82%** | **91.65%** | **85.71%** | **0.9243** | **0.9411** |
| **Human Pancreas** | **scBridge-FM (w/o Rank 变体)** | **97.32%** | **94.04%** | **90.48%** | 0.9199 | -- |
| **Pan-Cancer Myeloid** | Logistic Regression | 61.28% | 64.57% | 87.95% | -- | -- |
| **Pan-Cancer Myeloid** | scBridge-FM (Scratch) | 61.78% | 58.87% | 70.52% | 0.5468 | 0.5257 |
| **Pan-Cancer Myeloid** | **scBridge-FM (Pan-Organ Base)** | 58.72% | 59.84% | **84.65%** | **0.5859** | **0.6454** |
| **Multiple Sclerosis** | Deep MLP | 76.94% | 65.07% | 56.81% | -- | -- |
| **Multiple Sclerosis** | scBridge-FM (Scratch) | 60.65% | 48.43% | 35.46% | 0.7059 | 0.9449 |
| **Multiple Sclerosis** | **scBridge-FM (Pan-Organ Base)** | 57.57% | 48.41% | **43.74%** | **0.7142** | **0.9917** |

### 2. 关键消融、少样本迁移与因果扰动摘要（Human Pancreas）

- **稀疏共表达图先验消融**：移除 BioGraph-ISAB 共表达图消息传递后，Macro-F1 由 **91.65% 骤降至 77.23%（-14.42%）**，稀有细胞召回率由 **85.71% 暴跌至 47.62%（-38.09%）**。
- **少样本迁移标签效率（Scratch → Pan-Organ Pretrain）**：
  - `5%` 标注样本：`19.06% → 51.60%`（**+32.54%**）
  - `10%` 标注样本：`26.65% → 76.85%`（**+50.20%**）
  - `25%` 标注样本：`67.91% → 86.48%`（**+18.57%**，超越 100% 标注 Scratch 的 81.53%）
- **参数高效微调（PEFT）**：`Linear Probe (3.3K) 34.89%` → `LoRA r=8 (89.6K, 1.3%) 70.96%` → `LoRA r=16 (175.6K, 2.6%) 79.22%` → `Full 91.65%`。
- **经典标志基因归因 Hit@10**：`scBridge-FM (Scratch) 32.97%` < `Deep MLP 36.83%` < **`scBridge-FM (Full) 45.11%`**。
- **单/双基因虚拟敲除验证**：$\alpha$ 细胞 **83.43×**（`GCG+TM4SF4` 双敲 $\Delta z=0.9953, \Delta p=-83.76\%$）；$\beta$ 细胞 **49.73×**（`IAPP+HADH` 超加性协同 +17.5%，$\Delta z=0.3236$）；腺泡细胞 **17.64×**（`REG1A+PRSS1` 超加性协同 +12.6%，$\Delta z=0.3308$）。
- **本地 32B GPTCelltype 对比**：离线权威 Marker 知识库达 **90%–100%（<0.01s）**，显著优于纯零样本 `qwen2.5:32b`（50%–60%，45s，存在候选首位偏置）与 `deepseek-r1:32b`（60%–70%，220s）；在结合定量敲除结果进行生物学通路解读时，`deepseek-r1:32b` 可精准识别 `PDIA4`（内质网应激）与 `HADH/PGM1`（代谢调控）机制。

---

## 快速开始

### 1. 环境安装（Windows / macOS / Linux 通用）

```bash
git clone https://github.com/mi1tsu1ki/Bioinformatics.git
cd Bioinformatics

python3 -m venv .venv
# Windows (PowerShell): .\.venv\Scripts\Activate.ps1
# macOS / Linux:        source .venv/bin/activate

pip install -r requirements.txt
pip install -e .
```

> **提示**：如在配备 NVIDIA GPU 的 Windows/Linux 机器上使用，请先按本机 CUDA 版本安装对应 PyTorch（如 `pip install torch --index-url https://download.pytorch.org/whl/cu124`）。macOS Apple Silicon（M1/M2/M3/M4）安装标准 `torch` 即可自动启用 MPS 或安全回退至 CPU。

### 2. 获取预训练权重（自动校验 SHA256）

项目在 GitHub Release 提供 5 份收敛权重（含 6.7 MB 轻量 `Light` 档位与 34 MB `Base` 档位），支持一键下载并自动校验 SHA256：

```bash
python scripts/download_weights.py --repo mi1tsu1ki/Bioinformatics --tag v0.1.0
```

| 权重文件 | 适用组织与模型规格 | 体积 | SHA256 |
| :--- | :--- | :---: | :--- |
| `scbridge_hpancreas_light.pt` | Human Pancreas Light (512g / 4L / 1.22M, Mac 8GB/CPU 推荐) | 6.72 MB | `0fb4a7fb91dcd1713663707befbcdcb85aab4fc35127e81e627287de34201984` |
| `scbridge_hpancreas_base.pt` | Human Pancreas Base (1024g / 6L / 6.83M, MPS 16GB+/GPU) | 34.20 MB | `32dc8e98c277abf97fd0ba278055733cfa569be167d1c559e47ebdbd69b63364` |
| `scbridge_hpancreas_large.pt` | Human Pancreas Large (2048g / 8L / 20.07M, GPU) | 108.85 MB | `5bdbe802f1293510bdb42224383d30131975286fdfad8249515e6fa0b7cd40c4` |
| `scbridge_myeloid_base.pt` | Pan-Cancer Myeloid Base (1024g / 6L / 6.83M) | 34.38 MB | `8aa89c38e3042850448a3cfa7262d6ee016bee452c810f7da6fe31dd6d59d9f7` |
| `scbridge_ms_base.pt` | Multiple Sclerosis CNS Base (1024g / 6L / 6.83M) | 34.33 MB | `0257d6ce4c1624e5bb29b430ca5c99a537130bb484060488dfb00f1fa7b570a8` |

### 3. 一键启动交互式 Web 工作台

- **Windows**：双击或运行 `start_web.bat`
- **macOS / Linux**：
  ```bash
  chmod +x start_web.sh
  ./start_web.sh
  ```
启动后在浏览器访问 `http://127.0.0.1:8000` 即可直接载入内置真实演示切片或上传自定义 `.h5ad` 文件。

### 4. 命令行接口（CLI）

```bash
# 查看硬件探测、本地权重与 Ollama 状态
scbridge status

# 跨平台单细胞自动注释
scbridge annotate --input data/demo/hpancreas_demo.h5ad --dataset hpancreas

# 标志基因积分梯度归因
scbridge attribute --input data/demo/hpancreas_demo.h5ad --cell-type beta --top-k 15

# 单/双基因计算机虚拟敲除
scbridge perturb --input data/demo/hpancreas_demo.h5ad --cell-type beta --genes IAPP HADH

# GPTCelltype 零样本基因列表命名（自动检测本地 Ollama，无服务时离线降级）
scbridge gptcelltype --genes INS IAPP ADCYAP1 HADH --tissue "Human Pancreas"
```

---

## 全量实验复现与测试

```bash
# 1. 运行自动化单元与 API 测试
pytest -v

# 2. 下载 5 套真实人类公开单细胞图谱（共 71,658 个细胞，含 SHA256 校验）
python scripts/download_datasets.py

# 3. 复现全套 Stage-1 预训练、三器官基准、12 组消融、缩放律、少样本、归因、虚拟敲除与开放集实验（支持断点续跑）
python scripts/run_experiments.py

# 4. 运行本地 Ollama 32B 模型 GPTCelltype 评测（需本地已拉取 qwen2.5:32b / deepseek-r1:32b）
python scripts/benchmark_gptcelltype_32b.py

# 5. 生成全部 7 张高分辨率论文实验图表（输出至 outputs/figures/）
python scripts/generate_figures.py
```

---

## 跨平台硬件自适应

- **NVIDIA CUDA GPU**：自动启用原生 BF16/FP16 AMP 与 Memory-Efficient SDPA，支持单卡 8 GB 训练完整三档模型。
- **macOS Apple Silicon (MPS) / CPU**：自动降级安全精度（严禁非 CUDA 平台调用 `autocast("cuda")`），8 GB 内存设备默认推荐 `Light` 档位（6.72 MB 权重），无本地 Ollama 服务时所有分析界面自动使用内置权威经典标志基因知识库零报错运行。
- **缓存目录隔离**：所有下载缓存、Matplotlib/Numba 编译缓存均自动重定向至项目内 `.cache/` 目录，不污染系统盘。

## 许可证

本项目基于 [MIT License](LICENSE) 开源发布。
