---
excalidraw-plugin: parsed
tags:
  - excalidraw
excalidraw-open-md: true
---
# LightGCN中的“嵌入（Embedding）”与矩阵分解解析
## 一、嵌入（Embedding）的定义：用户与物品的向量表示
在LightGCN及推荐系统场景中，**嵌入（Embedding）本质就是用户或物品的低维向量表示**，完全匹配你理解的“用户和物品的向量表示”，具体可从以下角度深化认知：
1. **核心作用：将“离散ID”转化为“连续向量”**  
用户和物品在原始数据中通常以离散ID形式存在（如用户ID“123”、物品ID“456”），这类离散标识无法直接用于计算相似度或偏好关联。嵌入的核心功能就是将这些离散ID映射到一个低维连续的向量空间（比如维度为64的向量），让向量的数值大小、方向能刻画用户偏好或物品特征——例如，偏好相似的用户，其嵌入向量在空间中的距离会更近；内容相关的物品，其嵌入向量也会更相似。
2. **LightGCN中的嵌入类型**  
LightGCN中存在两类嵌入，均为向量形式：
   - **初始嵌入（$e_{u}^{(0)}$、$e_{i}^{(0)}$）**：模型初始化时为每个用户$u$和物品$i$分配的初始向量，是模型唯一的可训练参数，与矩阵分解（MF）的初始向量完全一致，仅通过ID区分不同用户和物品，无额外语义信息。
   - **传播后嵌入（$e_{u}^{(k)}$、$e_{i}^{(k)}$，$k≥1$）**：通过多层轻量级图卷积（LGC）聚合邻居信息后得到的向量，在初始嵌入基础上融入了“邻居关联信息”（如用户嵌入融入其交互物品的向量特征），维度与初始嵌入一致，最终通过加权求和组合为“最终嵌入”用于推荐预测。


## 二、矩阵分解（MF）的功能与函数比喻
### 1. 矩阵分解在推荐场景中的核心作用
矩阵分解是传统协同过滤的经典方法，其核心目标是**从“用户-物品交互矩阵”中提取用户偏好和物品特征的低维向量**，以解决“交互矩阵稀疏性”问题（即大多数用户仅与少数物品交互，矩阵中大量元素缺失），具体能做到两点：
   - **补全交互矩阵**：假设用户-物品交互矩阵为$R \in \mathbb{R}^{M×N}$（$M$为用户数，$N$为物品数，$R_{u,i}=1$表示用户$u$交互过物品$i$，否则为0），矩阵分解会将$R$分解为“用户嵌入矩阵$U \in \mathbb{R}^{M×T}$”和“物品嵌入矩阵$V \in \mathbb{R}^{N×T}$”（$T$为向量维度，通常远小于$M$和$N$），通过$U$和$V^T$的矩阵乘法（$R \approx U·V^T$）预测用户对未交互物品的偏好分数，实现“稀疏矩阵补全”。
   - **捕捉潜在关联**：分解得到的用户向量$U_u$（$U$的第$u$行）和物品向量$V_i$（$V$的第$i$列），其內积可直接作为用户$u$对物品$i$的偏好预测分数，向量中的每个维度可理解为“潜在特征”（如“喜欢科幻”“适合通勤听”等抽象偏好），从而捕捉用户与物品之间未显式表达的关联。



# Excalidraw Data

## Text Elements
%%
## Drawing
```compressed-json
N4KAkARALgngDgUwgLgAQQQDwMYEMA2AlgCYBOuA7hADTgQBuCpAzoQPYB2KqATLZMzYBXUtiRoIACyhQ4zZAHoFAc0JRJQgEYA6bGwC2CgF7N6hbEcK4OCtptbErHALRY8RMpWdx8Q1TdIEfARcZgRmBShcZQUebQBGAFZtAGYaOiCEfQQOKGZuAG1wMFAwMogSbgh4gCkAJQBpKHojAEF0sshYRCqoLCgO8sxuZxT4vmLIGG4ANnjtAE4ZnkSA

BiSVgA4Adk2F1Zn+cooSdW5No8hJBEJlaW4Vy4hrZWDuVafmKFI2AGsEADCbHwbFIVQAxPEEFCoYNIJpcNhfsofkIOMQgSCwRJvtZmHBcIFcnCIAAzQj4fAAZVgbwkgg8JK+P3+AHVTpIHp9vn8EDSYHT0AzKk9UXcOOF8mh4k82ATsGpptLVh9JhAUcI4ABJYhS1AFAC6T1J5GyOu4HCElKehHRWCquFWJNR6IlzD1lutarCCGI3HGCwALPttjN

VgsnowWOwuGgLmqo6xOAA5ThibiBxKBuY8bY8CNqwjMAAimT6frQ3yECCemmE6IAosFsrkPVb8E8hHBiLhy/7tol9tnMzMgxNOhAiBxfhb208QUjfdxSQQwk8+pgBhJnZQACr9Kok0mcKBUwhGcS8VUT4+5ABiuH0FKVqES6/6rSIylj6GCpIGkZMFA5gEJ+tw/tAcoknouS4LaTDmmgnodmqoK3LaBD7puh5PLgQhQGwdThOel5VjWapTggAASN

x3FuqDzCsxQAL7gEadC4HAcA0r2l6lF01zZFUX73EcDCEAgFAAEKIsiLoYsCoIQqSKmqYMEDYCIRJQFqfT6DSLKAop2LoJC0LmepmmkNpulZDJSIamiClYr05AcPihI5ABxQaVpXm2fod4UtStKXhAwp+mJVk2XpBm8uyxBnGg46QNF/mxTy/z8oK4XAiKPlpbkAV1MI4qSv6UV+UVekAPLyoq/oqpV1npVkd4ng+T74C+b4FVVOl6e1uRnheDzX

ql/UBVhUBgd+wkIP+lmTRlhIzdZbAUNcuAVqgyHNTFWQNuirTrZtIQ7c8p1LS11VZCdPwULu8BhfJ10HYFpoICVgp7T5zDYD8lIABrcIOvXlP9gP4AAmv6MybIsyzBikewzIGmyBijYlGGwBjcPxkD0AQ1b+ix+2tfoJVOW6eoQK9YkoiQI2Xjw43qqQTN9HAoMMxzxAALJsMQCBHbgmjBDtK74GuPmM85SloATEBScCF2kMoCIABQ8PE2zULwuv

6zreuoKs2iJAAlCSRHKFahJVOrWs8CkHy8C7Rvu6b5tW2TfU3aemUIHVwGcG2XrlCaj5fTkwscxwyj42qORixL3BkU82BENzlakNWTwcFHae5+RE7CFAlFF3nar6IS/ykMmhc51XE416Qdei+LS5NwgvvlHYABWCDYHkVIF3AgvCx3qdoFLMvlIiwGMLuuP4InE7dGFYTBMPMbQUIXwGE9PRIXOFFsIukuriXEc/PpmQ75wy5X/OoQzTvS8r7OlI

seAzH8GSFJwj41YsxIAA
```
%%
