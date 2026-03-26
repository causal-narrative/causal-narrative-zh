# `Causal-Narrative`

一个基于语义角色标注与事件聚类，用于从文本中提取和分析因果叙事的 Python 软件包。

## 本软件包能做什么？

### 1. 因果关系检测与抽取

识别文本中的因果关系，并提取原因/结果片段：

- **基于规则的检测**：利用语言模式和连接词（如"因为"、"因此"、"导致"等）
- **基于分类器的检测**：使用机器学习模型进行因果关系分类
- **基于大语言模型的检测**：通过提示词引导大语言模型进行复杂因果推理
- **片段抽取**：从因果句中提取原因和结果片段

**示例：**
```
输入："疫情导致了大规模失业。"
输出：{
  "is_causality": True,
  "cause_span": "疫情",
  "effect_span": "大规模失业"
}
```

### 2. 语义角色标注（SRL）

从因果片段中提取语义角色（施事-动词-受事 / ARG0-V-ARG1）：

- **依存句法 SRL**（英文）：基于 spaCy 依存解析的快速抽取
- **AllenNLP SRL**（英文）：更精确的基于 Transformer 的抽取
- **HanLP SRL**（中文）：面向中文文本的语义角色标注

**示例：**
```
输入："政府提高了利率。"
输出：{
  "ARG0": "政府",
  "V": "提高",
  "ARG1": "利率"
}
```

### 3. 事件聚类

将相似的因果事件归入可解释的聚类：

- **基于角色的事件嵌入**：分别嵌入 ARG0、V、ARG1 后拼接
- **基于短语的嵌入**：直接嵌入原始文本片段
- **多种聚类算法**：DP-Means、K-Means、HDBSCAN
- **自动事件命名**：使用出现频率最高的主谓宾或短语作为聚类名称

**示例：**
```
聚类 1："政府提高利率"
  - "美联储上调基准利率"
  - "央行提高了存款准备金率"
  - "货币政策持续收紧"
  
聚类 2："疫情导致失业"
  - "新冠疫情造成大量岗位流失"
  - "病毒蔓延引发大规模裁员"
```

### 4. 因果网络构建

基于聚类事件构建并可视化因果网络：

- **网络图**：原因 → 结果关系的有向图
- **社区检测**：识别叙事主题
- **交互式可视化**：探索因果叙事

## 安装说明

### Python 版本要求

- **Python 3.8+**：支持基础功能
- **Python 3.9-3.10**：支持 AllenNLP SRL

### 语言支持

- **英文**：完整支持 spaCy、AllenNLP 及 BERT 模型
- **中文**：通过 HanLP SRL 和多语言 BERT 嵌入模型提供支持

### 方案一：完整安装（含 AllenNLP SRL）

**仅限 Python 3.9 或 3.10**

```bash
# 创建 Python 3.10 环境
conda create -n causal-narrative python=3.10 -y
conda activate causal-narrative

# 安装含 AllenNLP 支持的 causal-narrative
python -m pip install -U pip wheel setuptools
python -m pip install -U 'causal-narrative[allennlp]'

# 下载 spaCy 模型（用于英文）
python -m spacy download en_core_web_sm
```

**AllenNLP 重要说明：**
- 正确的模型下载地址：`https://storage.googleapis.com/allennlp-public-models/structured-prediction-srl-bert.2020.12.15.tar.gz`
- 首次下载后，模型将缓存于 `~/.allennlp/`
- 如遇网络问题，可手动下载模型并指定本地路径

### 方案二：不含 AllenNLP SRL（仅依存句法解析）

**支持 Python 3.8、3.9、3.10、3.11 或 3.12**

```bash
# 创建环境
conda create -n causal-narrative python=3.11 -y
conda activate causal-narrative

# 安装不含 AllenNLP 的 causal-narrative
python -m pip install -U pip wheel setuptools
python -m pip install -U causal-narrative

# 下载 spaCy 模型（用于英文）
python -m spacy download en_core_web_sm
```

**包含功能：**
- ✅ 因果关系检测
- ✅ 基于依存句法的 SRL（速度更快，适用于大多数场景）
- ✅ 事件聚类
- ✅ 网络构建与可视化
- ❌ 基于 AllenNLP 的 SRL（精度更高，但需要 Python 3.9-3.10）



### 重要说明：基于余弦相似度的 DP-Means 聚类

**DP-Means 聚类**功能使用了基于余弦相似度的专用实现，专为句子嵌入的聚类设计，需要自定义安装。

#### 标准安装

本包默认使用 `pdc-dp-means`，可通过 pip 安装：

```bash
pip install pdc-dp-means
```

#### 进阶：自定义余弦相似度 DP-Means

如需使用专用的**基于余弦相似度的 MiniBatch PDC-DP-Means** 实现（去除随机初始化，针对句子嵌入优化），请按以下步骤操作：

**注意**：此方案需要从源码编译 scikit-learn，并有特定版本要求。

**版本要求：**
```
scikit-learn>=1.2,<1.3
numpy>=1.23.0,<2.0
```

**安装步骤：**

1. **克隆专用 DP-Means 实现：**
   ```bash
   git clone https://github.com/hanshanley/narrative-influence.git
   cd narrative-influence/dpmeans_clustering
   ```

2. **克隆 scikit-learn：**
   ```bash
   git clone https://github.com/scikit-learn/scikit-learn.git
   cd scikit-learn
   git checkout 1.2.2  # 使用 1.2.x 版本
   ```

3. **替换 scikit-learn 文件：**
   ```bash
   # 将 narrative-influence/dpmeans_clustering 中的修改文件
   # 复制到 scikit-learn 克隆的 sklearn/cluster/ 目录下：
   # - __init__.py
   # - _k_means_lloyd.pyx
   # - _kmeans.py
   ```

4. **从源码编译并安装 scikit-learn：**
   
   参考官方指南：https://scikit-learn.org/stable/developers/advanced_installation.html#install-bleeding-edge
   
   ```bash
   pip install --editable . --no-build-isolation
   ```

5. **验证安装：**
   ```python
   from sklearn.cluster import MiniBatchDPMeans, DPMeans
   print("基于余弦相似度的 DP-Means 安装成功！")
   ```

**使用方法：**

安装完成后，可像使用 K-Means 一样使用 DP-Means：

```python
from sklearn.cluster import MiniBatchDPMeans

clusterer = MiniBatchDPMeans(
    delta=0.1,           # 距离阈值参数
    batch_size=50,       # MiniBatch 变体的批次大小
    random_state=42
)
labels = clusterer.fit_predict(embeddings)
```

**参考资料：**
- 原始实现：[BGU-CS-VIL/pdc-dp-means](https://github.com/BGU-CS-VIL/pdc-dp-means/tree/main/paper_code)
- 余弦相似度版本：[hanshanley/narrative-influence/dpmeans_clustering](https://github.com/hanshanley/narrative-influence/tree/main/dpmeans_clustering)

**适用场景：**
- 需要使用余弦相似度度量（标准 DP-Means 使用欧氏距离）
- 对句子嵌入进行聚类且不需要随机初始化
- 对大规模聚类有特定性能要求


## 使用教程

请参阅 `notebook/` 目录中的实操教程：

- **`tutorial_minimal_zh.ipynb`**：最小实例的中文版教程（约 2 分钟），用于快速了解核心流程。


## 许可证

MIT 许可证——详见 LICENSE 文件



## 免责声明

本工具为学术研究和实验目的而开发，用于生产环境前请对结果进行验证。
