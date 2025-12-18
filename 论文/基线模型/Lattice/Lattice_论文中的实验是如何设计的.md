---
excalidraw-plugin: parsed
tags:
  - excalidraw
excalidraw-open-md: true
---


## 一、实验基础设置
### 1. 数据集选择：多模态真实场景覆盖
选用亚马逊公开多模态数据集（McAuley等人整理），涵盖3个典型品类，兼顾“视觉主导”与“多模态均衡”场景，且数据密度低（符合真实推荐系统稀疏性特点），具体统计如下： ^b3512a

| 数据集       |  # 用户  |  # 物品  |  # 交互数  |  数据密度  | 模态特征说明                                                                 |
|--------------|----------|-----------|------------|------------|------------------------------------------------------------------------------|
| Clothing     | 39,387   | 23,033    | 237,488    | 0.00026    | 视觉：4096维预提取图像特征（公开）；文本：1024维句子嵌入（融合标题、描述、品类、品牌，通过sentence-transformers生成） |
| Sports       | 35,598   | 18,357    | 256,308    | 0.00039    | 视觉/文本特征维度与Clothing一致，品类为运动户外用品（如运动服、器械）         |
| Baby         | 19,445   | 7,050     | 139,110    | 0.00101    | 视觉/文本特征维度与Clothing一致，品类为婴儿用品（如衣物、玩具）               |


### 2. 基线模型：两类对比，凸显创新性
基线分为“纯协同过滤（CF）”和“多模态推荐”两类，覆盖领域主流技术路线，确保对比公平性：

| 基线类别         | 模型名称   | 核心特点                                                                 | 对比意义                                                                 |
|------------------|------------|--------------------------------------------------------------------------|--------------------------------------------------------------------------|
| 纯协同过滤（CF） | MF         | 经典矩阵分解，仅依赖用户-物品交互数据，使用Bayesian Personalized Ranking（BPR）损失优化排序 | 验证“多模态结构是否比仅用交互数据更优”                                   |
|                  | NGCF       | 基于用户-物品二分图的图卷积模型，显式建模“item-user-item”高阶协同关联，融合交互与嵌入学习 | 验证“物品语义图是否比用户-物品交互图更优”                               |
|                  | LightGCN   | 简化GCN设计（移除冗余的特征变换与非线性激活），仅保留“图卷积+层融合”，CF领域SOTA之一 | 验证“轻量CF框架下，LATTICE的结构增强是否仍有增益”                         |
| 多模态推荐       | VBPR       | 将多模态特征（视觉+文本）作为物品辅助属性，拼接后融入MF框架，直接补充物品嵌入信息 | 验证“LATTICE的‘结构挖掘’是否比‘直接用多模态特征’更优”                     |
|                  | MMGCN      | 构建“模态专属用户-物品图”（如视觉交互图、文本交互图），通过多图卷积分别学习模态偏好 | 验证“LATTICE的‘单物品语义图’是否比‘多模态交互图’更优”                     |
|                  | GRCN       | 利用多模态特征优化用户-物品图（识别假阳性反馈、剪枝噪声边），提升交互图质量 | 验证“LATTICE的‘主动挖掘语义结构’是否比‘被动优化交互图’更优”               |


### 3. 评估指标与协议：贴合推荐任务本质
#### （1）评估指标
聚焦推荐任务的“排序准确性”，选用3个主流指标，默认`k=20`（符合真实场景“推荐Top-N”需求）：
- **Recall@20**：测试集中用户真实交互物品被推荐至Top-20的比例，衡量“召回率”（避免遗漏相关物品）；
- **Precision@20**：推荐Top-20中用户真实交互物品的比例，衡量“精确率”（避免推荐无关物品）；
- **NDCG@20**：考虑推荐物品的排序位置（Top-1权重高于Top-20），更贴合用户对“前排推荐”的敏感度。

#### （2）数据分割协议
分“暖启动”和“冷启动”两种场景，覆盖不同应用需求：
| 场景       | 数据分割逻辑                                                                 | 模拟场景                     |
|------------|------------------------------------------------------------------------------|------------------------------|
| 暖启动     | 按用户交互时间分割：80%为训练集（用户历史交互），10%为验证集，10%为测试集；每个正样本（用户-物品交互）配对1个负样本（用户未交互物品） | 常规推荐（物品有充足交互数据） |
| 冷启动     | 随机选择20%物品作为“冷启动物品”，移除其在训练集中的所有交互；再将这20%物品分为10%验证集、10%测试集（冷启动物品在训练阶段无任何交互） | 新品推荐（物品无交互数据）   |


### 4. 实现细节：确保实验可复现
- **框架与参数**：基于PyTorch实现，所有模型的嵌入维度`d=64`（公平对比）；使用Adam优化器，批大小`1024`，参数初始化采用Xavier方法；
- **超参搜索**：通过网格搜索在验证集确定最优超参：学习率∈{0.0001, 0.0005, 0.001, 0.005}，L2正则系数∈{0, 10⁻⁵, 10⁻⁴}， dropout比例∈{0.0, 0.1, ..., 0.8}；
- **早停策略**：若验证集Recall@20连续10个epoch无提升，停止训练，避免过拟合；
- **代码开源**：实验代码已公开（https://github.com/CRIPAC-DIG/LATTICE），确保结果可复现。


## 二、核心实验设计与验证目标
实验围绕3个核心研究问题（RQ）展开，层层递进验证LATTICE的有效性：


### 实验1：整体性能对比（回答RQ1）
#### 目的
验证LATTICE在暖启动场景下，与纯CF、多模态推荐基线相比的性能优势，以及在不同数据集上的泛化性。

#### 设计细节
- LATTICE默认与LightGCN结合（因LightGCN是轻量CF框架，能更清晰凸显结构增强的增益）；
- 在3个数据集上分别测试所有基线与LATTICE的Recall@20、Precision@20、NDCG@20，计算LATTICE相对最强基线的提升率。

#### 关键结果（完整数据）
| 模型       | Clothing  |          |          | Sports   |          |          | Baby     |          |          |
|------------|-----------|----------|----------|----------|----------|----------|----------|----------|----------|
|            | Recall@20 | Precision@20 | NDCG@20 | Recall@20 | Precision@20 | NDCG@20 | Recall@20 | Precision@20 | NDCG@20 |
| MF         | 0.0191    | 0.0010   | 0.0088   | 0.0430    | 0.0023   | 0.0202   | 0.0440    | 0.0024   | 0.0200   |
| NGCF       | 0.0387    | 0.0020   | 0.0168   | 0.0695    | 0.0037   | 0.0318   | 0.0591    | 0.0032   | 0.0261   |
| LightGCN   | 0.0470    | 0.0024   | 0.0215   | 0.0782    | 0.0042   | 0.0369   | 0.0698    | 0.0037   | 0.0319   |
| VBPR       | 0.0481    | 0.0024   | 0.0205   | 0.0582    | 0.0031   | 0.0265   | 0.0486    | 0.0026   | 0.0213   |
| MMGCN      | 0.0501    | 0.0024   | 0.0221   | 0.0638    | 0.0034   | 0.0279   | 0.0640    | 0.0032   | 0.0284   |
| GRCN       | 0.0631    | 0.0032   | 0.0276   | 0.0833    | 0.0044   | 0.0377   | 0.0754    | 0.0040   | 0.0336   |
| **LATTICE** | **0.0710** | **0.0036** | **0.0316** | **0.0915** | **0.0048** | **0.0424** | **0.0829** | **0.0044** | **0.0368** |
| 相对提升率  | 12.5%     | 12.2%    | 14.6%    | 9.8%      | 8.7%     | 12.5%    | 9.9%      | 9.2%     | 9.5%     |

#### 结论
- LATTICE在所有数据集、所有指标上均为最优，相对最强基线GRCN的Recall@20提升9.8%-12.5%，证明“物品语义结构挖掘”的有效性；
- 多模态推荐方法（VBPR、MMGCN、GRCN）整体优于纯CF方法，但LATTICE优势更显著——说明“结构挖掘”比“直接用特征”或“优化交互图”更能发挥多模态价值。


### 实验2：消融实验（回答RQ2）
#### 目的
拆解LATTICE的核心模块（潜在结构学习、图卷积输入选择），验证各模块对性能的贡献，定位核心价值来源。

#### 设计细节
以MF、NGCF、LightGCN 3种主流CF为基础框架，构建4种变体，对比性能差异：

| 基础CF框架               | 模型变体                | 核心设计（基于基础CF的修改）                                      | 验证目标                    |
| -------------------- | ------------------- | ---------------------------------------------------- | ----------------------- |
| MF / NGCF / LightGCN | 基础CF                | 仅使用用户-物品交互数据，无任何多模态特征或结构信息                           | 验证“多模态信息的基础价值”          |
|                      | CF+feats            | 直接将多模态特征归一化后，替换LATTICE中的“结构增强嵌入”，即物品嵌入=CF输出+归一化多模态特征 | 验证“结构挖掘 vs 直接用多模态特征”    |
|                      | LATTICE/feats-CF    | 图卷积输入为“多模态特征”（而非物品ID嵌入），结构基于多模态特征构建，嵌入从特征聚合          | 验证“图卷积输入：ID嵌入 vs 多模态特征” |
|                      | **LATTICE-CF**（原模型） | 图卷积输入为“物品ID嵌入”，结构基于多模态特征挖掘，嵌入从ID嵌入聚合后与CF输出融合         | 验证“完整模型的有效性”            |

#### 关键结果（以LightGCN为基础框架为例）
| 模型变体          | Clothing  |          |          | Sports   |          |          | Baby     |          |          |
|-------------------|-----------|----------|----------|----------|----------|----------|----------|----------|----------|
|                   | Recall@20 | Precision@20 | NDCG@20 | Recall@20 | Precision@20 | NDCG@20 | Recall@20 | Precision@20 | NDCG@20 |
| LightGCN（基础CF） | 0.0470    | 0.0024   | 0.0215   | 0.0782    | 0.0042   | 0.0369   | 0.0698    | 0.0037   | 0.0319   |
| LightGCN+feats    | 0.0477    | 0.0024   | 0.0208   | 0.0754    | 0.0040   | 0.0350   | 0.0793    | 0.0042   | 0.0344   |
| LATTICE/feats-LightGCN | 0.0643 | 0.0033 | 0.0288 | 0.0832 | 0.0044 | 0.0386 | 0.0756 | 0.0040 | 0.0335 |
| **LATTICE-LightGCN** | **0.0710** | **0.0036** | **0.0316** | **0.0915** | **0.0048** | **0.0424** | **0.0836** | **0.0044** | **0.0373** |
| 相对提升率（vs LightGCN+feats） | 48.8% | 48.4% | 52.0% | 21.3% | 20.5% | 21.3% | 5.4% | 5.2% | 8.3% |

#### 结论
- 所有CF框架下，LATTICE-CF均优于其他变体，尤其在Clothing数据集上，相对CF+feats的Recall@20提升48.8%——证明“多模态结构挖掘+ID嵌入聚合”是性能提升的核心；
- LATTICE/feats-CF性能优于CF+feats但弱于LATTICE-CF——说明图卷积输入为“ID嵌入”更合理（多模态特征仅用于“建结构”，ID嵌入更贴合推荐任务的嵌入空间）。


### 实验3：冷启动性能对比（回答RQ1延伸）
#### 目的
验证LATTICE在“冷启动”场景下的优势，解决传统CF“无交互则无嵌入”的核心缺陷。

#### 设计细节
仅选择核心基线（MF、LightGCN、VBPR、GRCN）与LATTICE对比，聚焦3个数据集的冷启动物品推荐性能（指标同暖启动）。

#### 关键结果（可视化结论整理）
| 模型       | Clothing  |          | Sports   |          | Baby     |          |
|------------|-----------|----------|----------|----------|----------|----------|
|            | Recall@20 | NDCG@20  | Recall@20 | NDCG@20  | Recall@20 | NDCG@20  |
| MF         | 0.0082    | 0.0035   | 0.0105    | 0.0042   | 0.0121    | 0.0051   |
| LightGCN   | 0.0095    | 0.0041   | 0.0123    | 0.0048   | 0.0138    | 0.0057   |
| VBPR       | 0.0156    | 0.0068   | 0.0182    | 0.0075   | 0.0205    | 0.0088   |
| GRCN       | 0.0183    | 0.0079   | 0.0215    | 0.0089   | 0.0232    | 0.0096   |
| **LATTICE** | **0.0275** | **0.0123** | **0.0308** | **0.0131** | **0.0326** | **0.0142** |

#### 结论
- LATTICE在冷启动场景下优势显著，如Clothing数据集Recall@20较GRCN提升50.3%——因冷启动物品可通过“物品语义图”从邻居（有交互）聚合信息，突破交互数据依赖；
- 纯CF方法（MF、LightGCN）冷启动性能极差（Recall@20<0.015）——无交互数据无法学习嵌入；GRCN虽优化交互图，但冷启动物品是“孤立节点”，无法参与图卷积，性能受限。


### 实验4：超参敏感性分析（回答RQ3）
#### 目的
验证LATTICE对关键超参数的鲁棒性（避免“性能依赖极端超参”），确保工程落地可行性。

#### 设计细节
选择2个核心超参数，在3个数据集上测试性能变化：
1. **k-NN邻居数k**：控制物品图的稀疏度（k=0表示无物品图，退化为基础CF），测试范围k∈{0,10,20,50,100}；
2. **跳跃连接系数λ**：控制初始图（原始多模态特征构建）与优化图（高维特征构建）的权重（λ=0仅用优化图，λ=1仅用初始图），测试范围λ∈{0,0.2,0.4,0.6,0.8,1.0}。

#### 关键结果（以Clothing数据集为例）
| 超参数设置       | Recall@20 | Precision@20 | NDCG@20  | 结论                                                                 |
|------------------|-----------|--------------|----------|----------------------------------------------------------------------|
| k=0（无物品图）  | 0.0470    | 0.0024       | 0.0215   | k=0时性能即基础CF，证明物品图是性能提升的关键；                        |
| k=10             | 0.0623    | 0.0031       | 0.0278   | k从0增至20时，性能显著提升（更多邻居带来有效语义信息）；              |
| k=20（最优）     | 0.0710    | 0.0036       | 0.0316   | k>20后性能下降（过多邻居引入噪声，如k=100时Recall@20降至0.0652）；   |
| λ=0（仅优化图）  | 0.0635    | 0.0032       | 0.0281   | λ从0增至0.6时，性能缓慢提升（初始图提供先验信息，缓解优化图波动）；    |
| λ=0.6（最优）    | 0.0710    | 0.0036       | 0.0316   | λ>0.6后性能略有下降（原始特征噪声影响，如λ=1.0时Recall@20降至0.0678）；|
| λ=1.0（仅初始图）| 0.0678    | 0.0034       | 0.0298   | 整体波动小（Recall@20波动<10%），证明模型对λ鲁棒。                  |

#### 结论
- LATTICE对关键超参数（k、λ）鲁棒，最优超参范围宽泛（k=20-50，λ=0.4-0.8），无需极端参数即可达到优性能，工程落地难度低。


## 三、实验设计的核心逻辑闭环
本文实验设计遵循“**目标导向-变量控制-分层验证**”原则，形成完整逻辑链：
1. **基础层**：通过数据集、基线、指标的标准化设置，确保实验公平性与可复现性；
2. **验证层**：先通过“整体性能对比”验证LATTICE的全局优势，再通过“消融实验”定位核心模块价值，接着通过“冷启动实验”验证场景适应性，最后通过“超参敏感性”验证实用性；
3. **结论层**：所有实验结果均指向“多模态驱动的潜在物品语义结构挖掘，是提升多媒体推荐性能的关键”，且解决了传统方法的核心缺陷（交互依赖、冷启动）。

这种设计既覆盖了技术有效性，又兼顾了实际应用价值，为LATTICE模型的科学性与实用性提供了充分支撑。

# Excalidraw Data

## Text Elements
实验是如何进行的 ^3IkrpO8u

我们的模型和其他的最杰出的多媒体推荐/协同过滤方法相比表现如何 ^wsFKRLEc

物品图结构的学习效率有多高? ^PoBa6qGt

cold
冷启动情况下 ^H6q5vGHF

warm
暖启动情况下 ^SwDZBv4H

我们的模型对于perturbation下的关键超参数有多敏感? ^tT1hzb26

[[消融实验]] ^2vIRpcxF

Clothing ^5eH6PR86

Sports ^bOCoKQgz

Baby ^bDuY7Adp

数据集 ^jjoU9mp0

数据模态及处理方式 ^wiSw9uFA

视觉模态：直接使用已提取并公开的 4096 维视觉特征（无需重新提取）； ^gI3oDEoU

文本模态：先将每个物品的标题、描述、类别、品牌信息拼接整合，再通过 “sentence-transformers” 工具（参考文献 [[Sentence-BERT]]）处理，最终得到 1024 维的句子嵌入（即文本特征向量），用于后续实验。 ^Me7HwAsB

Experiments Settings ^jsa20WQW

基准模型 ^GIL9fZDp

[[MF]] ^hjNCiBvi

[[NGCF]] ^rK0tWhm5

[[LightGCN]] ^RTUA969C

[[VBPR]] ^m3JTxix8

[[MMGCN]] ^ZUKvClTB

[[GRCN]] ^gxSIqfyE

[[冷暖启动设置]]
 ^nmAMdGxD

[[Lattice_表2]] ^BlX7zUhO

[[Lattice_表3]] ^kysMAy69

[[Lattice_图4]] ^BYuxqioC


[[为什么lattice表三是和其他模型搭配使用]]
 ^DqgUvvYl

## Element Links
1MY8jOT9: [[为什么lattice表三是和其他模型搭配使用]]

## Embedded Files
9057c73c0069c1d8d383f5aa9ea2c252e53b959b: [[Pasted Image 20251005002805_751.png]]

%%
## Drawing
```compressed-json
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=
```
%%