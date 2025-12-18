---
excalidraw-plugin: parsed
tags:
  - excalidraw
excalidraw-open-md: false
---
表3是论文中[[消融实验]]的核心结果表，目的是验证LATTICE模型的“结构挖掘能力”在不同下游协同过滤（CF）框架（MF、NGCF、LightGCN）下的有效性——通过对比“基础CF”“CF+多模态特征”“LATTICE变体”的性能差异，明确LATTICE核心设计（多模态潜在结构+图卷积ID嵌入聚合）的价值。以下从“表结构解读→核心变体定义→关键结果分析→结论”四步展开解释：


## 一、先看懂表的基础结构
| 维度           | 说明                                                                                                                                                                     |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 行（模型）        | 以3种主流CF方法为“基础框架”，每种框架下衍生4种模型（基础CF→CF+feats→LATTICE/feats-CF→LATTICE-CF），共12种模型+提升率（Improv.）                                                                            |
| 列（指标/数据集）    | 覆盖3个数据集（Clothing、Sports、Baby），每个数据集对应3个推荐排序指标：<br>- R@20：Recall@20（Top20推荐中召回用户真实交互物品的比例）<br>- P@20：Precision@20（Top20推荐中真实交互物品的比例）<br>- NDCG@20：考虑排序位置的综合评分（前排命中权重更高） |
| 提升率（Improv.） | 计算基准是“CF+feats”（带多模态特征的基础CF），而非“基础CF”——目的是排除“多模态特征本身的增益”，只看“LATTICE结构挖掘带来的额外增益”                                                                                        |


## 二、关键模型变体的核心区别（重点理解！）
表中4种模型变体的设计是“层层递进”的，每一步都在验证一个核心假设，具体定义如下：

| 模型变体                | 核心设计（基于对应基础CF框架）                                                                 | 验证目标（解决“什么问题”）                                                                 |
|-------------------------|------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------|
| 基础CF（如MF、NGCF）    | 只用“用户-物品交互数据”，完全不引入多模态特征或结构信息                                       | 作为“基线底线”，验证“多模态信息是否有基础价值”                                             |
| CF+feats                | 在基础CF的基础上，**直接将多模态特征（视觉+文本）归一化后拼接到物品嵌入中**（无结构挖掘）       | 验证“直接用多模态特征辅助” vs “基础CF”的差异，为LATTICE的“结构挖掘”做对比基准               |
| LATTICE/feats–CF        | 用多模态特征“构建潜在物品图”，但**图卷积的输入是“多模态特征”而非物品ID嵌入**（结构用了，但嵌入空间错了） | 验证“图卷积的输入：多模态特征 vs 物品ID嵌入”哪个更合理                                     |
| LATTICE–CF（LATTICE原模型） | 用多模态特征“构建潜在物品图”，**图卷积的输入是“物品ID嵌入”**（多模态只负责“建结构”，图卷积作用于推荐常用的ID嵌入空间） | 验证“完整LATTICE设计”的有效性，是最终要证明的目标模型                                       |


## 三、分CF框架解读关键结果
### 1. 第一组：以MF为基础框架（最简单的CF模型）
MF（矩阵分解）是最经典的CF方法，无图结构设计，能最直观体现LATTICE的“结构增益”：
- 性能递进关系：**MF < MF+feats < LATTICE/feats–MF < LATTICE–MF**  
  例：Clothing数据集R@20从MF的0.0191→MF+feats的0.0456（多模态特征带来显著提升）→LATTICE/feats–MF的0.0519（加结构后更好）→LATTICE–MF的0.0577（用ID嵌入做图卷积最优）。
- 提升率（Improv.）：LATTICE–MF相对MF+feats，在Clothing的R@20提升26.5%、NDCG@20提升24.7%——说明即使搭最简单的CF，LATTICE的结构挖掘也能带来巨大增益。


### 2. 第二组：以NGCF为基础框架（带图结构的CF）
NGCF本身已用“用户-物品二分图”建模高阶交互，但未考虑“物品-物品语义结构”：
- 性能递进关系：**NGCF < NGCF+feats < LATTICE/feats–NGCF < LATTICE–NGCF**  
  例：Sports数据集NDCG@20从NGCF的0.0318→NGCF+feats的0.0344→LATTICE/feats–NGCF的0.0374→LATTICE–NGCF的0.0381。
- 关键发现：NGCF本身有图结构，但LATTICE仍能提升——因为NGCF的图是“用户-物品交互图”（协同关联），而LATTICE的图是“物品-物品语义图”（多模态关联），二者互补，说明“语义结构”是对“协同结构”的有效补充。


### 3. 第三组：以LightGCN为基础框架（轻量最优CF）
LightGCN是CF领域的“轻量SOTA”（简化了NGCF的冗余设计，只保留“图卷积+层融合”），也是LATTICE的最优搭配：
- 性能递进关系：**LightGCN ≈ LightGCN+feats < LATTICE/feats–LightGCN < LATTICE–LightGCN**  
  这里有个关键细节：LightGCN+feats的性能甚至略低于基础LightGCN（如Clothing的NDCG@20：LightGCN 0.0215 vs LightGCN+feats 0.0208）——说明“直接把多模态特征拼到LightGCN的ID嵌入里，可能导致语义偏移（多模态特征与ID嵌入空间不兼容）”，反而起反作用。
- 提升率（Improv.）：LATTICE–LightGCN的增益最显著！比如Clothing数据集：  
  R@20从LightGCN+feats的0.0477→0.0710（提升48.8%），NDCG@20从0.0208→0.0316（提升52.0%）——证明LATTICE的“先建结构、再用图卷积优化ID嵌入”的设计，完美解决了“多模态特征与CF嵌入空间不兼容”的问题，且在轻量CF框架上增益最大。


## 四、跨数据集的共性与差异
### 1. 共性：所有数据集都验证了同一个结论
无论用哪种CF框架、哪个数据集，**LATTICE–CF（原模型）的性能始终是同框架下最优**，且：  
`基础CF < CF+feats < LATTICE/feats–CF < LATTICE–CF`  
这说明两个核心设计的必要性：  
- 多模态特征的价值：要通过“构建潜在结构”发挥，而非“直接拼接”；  
- 图卷积的输入：必须是“物品ID嵌入”（而非多模态特征），才能贴合推荐任务的嵌入空间。


### 2. 差异：不同数据集的提升率不同
- **Clothing数据集提升最大**（如LATTICE–LightGCN的R@20提升48.8%）：  
  原因是Clothing是“视觉主导品类”（衣服的款式、颜色等视觉特征能清晰区分物品语义），多模态特征构建的“物品语义图”质量更高；且Clothing的交互密度最低（表1中密度0.00026），基础CF性能差，结构挖掘的“补全语义关联”作用更明显。  
- **Baby数据集提升最小**（如LATTICE–LightGCN的R@20仅提升5.4%）：  
  原因是Baby数据集的交互密度最高（表1中密度0.00101），基础CF（如LightGCN）已能通过交互数据捕捉足够的协同关联；且Baby物品的多模态特征（如婴儿玩具的视觉/文本）对“语义区分”的贡献不如衣服，结构挖掘的增益被稀释。


## 五、表3的核心结论（一句话总结）
LATTICE是一个**“插件式的结构增强模块”**：无论搭在MF、NGCF还是LightGCN上，都能显著提升性能（尤其搭LightGCN最优）；其核心价值是“用多模态特征建语义图，再通过图卷积优化ID嵌入”——这比“直接用多模态特征辅助CF”更有效，且在“视觉主导、交互稀疏”的数据集上增益最显著。


# Excalidraw Data

## Text Elements
CF+feats：基础 CF + 直接拼接 “多模态特征（视觉 + 文本）” 辅助； ^ZaAIRjxp

基础 CF（如 MF、NGCF、LightGCN）：仅用 “用户 - 物品交互”，无多模态特征； ^tcNZomsz

LATTICE/feats–CF：用多模态特征 “构建物品语义图”，但图卷积的输入是 “多模态特征”（验证 “图卷积输入选什么”）； ^1XptDx8B

LATTICE–CF（LATTICE 原模型）：用多模态特征 “构建物品语义图”，但图卷积的输入是 “物品 ID 嵌入”（LATTICE 核心设计，也是最终要验证的模型）。 ^iu43NSNt

每种 CF 框架下，做了 4 类模型的对比（层层验证 LATTICE 的价值）： ^8juc5L0p

和 LightGCN 结合效果最优 ^fYhqtiRf

与Lattice结合的Improv.始终是正向的 ^42Pjgxzc

## Embedded Files
325f9f95dc0eaeb67b11ffb1f43a979408b15df4: [[Pasted Image 20251005194406_013.png]]

%%
## Drawing
```compressed-json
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
```
%%