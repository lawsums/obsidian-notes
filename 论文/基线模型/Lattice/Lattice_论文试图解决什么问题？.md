## 1. 多模态推荐中物品 - 物品语义关系挖掘不足

现有多媒体推荐方法（如 VBPR、MMGCN、GRCN 等）多将多模态特征（图像、文本等）作为 “辅助信息” 融入协同过滤（CF）或图神经网络框架，仅通过 “物品 - 用户 - 物品” 的[[高阶协同关系]]**隐式**捕捉物品关联，未直接挖掘多模态特征背后蕴含的**物品 - 物品语义关系**（如视觉相似的服装、文本描述相近的商品）。这种方式导致模型难以触达真实的物品语义关联，存在 “[[协同关系]]” 与 “[[语义关系]]” 的差距，限制了物品表示的准确性和推荐候选的全面性。 ^cff406

## 2. 传统方法对[[冷启动问题]]缓解能力有限

依赖用户 - 物品交互数据的推荐方法（如 MF、LightGCN，甚至部分图基多模态方法 GRCN），在 “冷启动物品”（无或极少交互数据）场景下性能大幅下降。这类方法难以更新冷启动物品的表示，而多模态特征虽含物品固有信息，却未被有效用于构建物品间的关联以传递信息 ——Lattice 认为，若能从多模态特征中学习物品图结构，冷启动物品可通过 “[[邻域聚合]]” 获取相似物品的反馈信息，从而缓解冷启动问题。

## 3. 多模态特征的利用方式不够高效

现有内容感知推荐模型（如 VBPR）的性能高度依赖多模态特征的 “代表性”：在视觉特征能清晰反映物品属性的场景（如服装推荐）表现较好，但在特征与属性关联较弱的场景（如婴儿用品）性能波动大。Lattice 指出，直接使用原始多模态特征易受[[噪声]]、数据采集误差影响，而挖掘特征背后的 “[[潜在结构]]” 能降低对特征直接代表性的依赖，提升模型在不同数据集上的稳定性。


> [!PDF|] [[Lattice.pdf#page=1&selection=232,0,238,3|Lattice, p.1]]
> > Despite their effectiveness, previous attempts fail to explicitly model item relationships, which have been proved to be important in recommender systems [ 31 ]. 
> 
> 尽管以前的方法是有效的，但是没有证明其建模关系

> [!PDF|] [[Lattice.pdf#page=1&selection=238,17,242,12|Lattice, p.1]]
> > the majority of previous work concentrates on modeling user-item interactions by constructing better interaction graphs or designing sophisticated user-item aggregation strategies, following the traditional CF paradigm.
> 
> 以前的大部分工作都集中在通过构建更好的交互图或设计复杂的用户-项目聚合策略来建模用户-项目交互上，遵循传统的 CF（协同过滤） 范式。

Therefore, only collaborative item relationships are implicitly discovered through modeling high-order item-user-item co-occurrences, which potentially leads to a gap to the genuine item-item relations that carry semantic relationships. 
因此，通过建模高阶物品-用户-物品共现，只能隐式地发现协作物品关系，这可能导致与携带语义关系的真正物品-物品关系之间的差距。

>  semantic 语义上的

> [!PDF|] [[Lattice.pdf#page=2&selection=55,29,59,26|Lattice, p.2]]
> > Considering that items are associated with rich multimodal features, the latent connections underlying multimodal contents would facilitate learning better item representations and assist the recommender models to comprehensively discover candidate items.
> 
> 考虑到**物品**与多模态元素相连，这些潜在的联系可能有助于更好的学习物品的表示（embedding）并协助推荐模型全面的发现候选物品

> [!PDF|] [[Lattice.pdf#page=2&selection=76,30,93,2|Lattice, p.2]]
> > As shown in Figure 2, the proposed LATTICE consists of three key components. Firstly, we develop a novel modality-aware structure learning layer, which learns modality-aware item structures from multimodal features and aggregates modality-aware item graphs to construct latent multimodal item graphs. After that, we perform graph convolutions on the learned latent graphs to explicitly consider item relationships. The resulting item representations are thus **infused** with high-order item relationships, which will be added into the output item embeddings of CF models. Please kindly note that distinct from previous work that **leverages** raw features of multimodal contents as side information in addition to ID embeddings, in our work, multimodal features are only used to learn graph structures, and graph convolutions are employed on ID embeddings to directly model item-item affinities.
> 
> 就像图二展示的一样，The proposed lattice 由三个关键组件组成。
> 首先，我们构建了一个全新的多模态认知的学习层... 
> 然后，我们在被学习到的潜在的图上面使用[[图卷积]]来显式地考虑物品关系...
> 必须明确指出，区别于以前的工作中利用(leverage)原始信息，加入 ID embedding 中，我们只利用它来学习 graph 结构。

