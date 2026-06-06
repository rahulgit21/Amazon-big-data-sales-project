"""
Copyright (c) 2026 Rahul

All Rights Reserved.

Unauthorized copying, modification,
distribution, or use is prohibited.
"""








import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

print("All libraries loaded successfully")

import pandas as pd

df = pd.read_csv(r"C:\amazon tech and sales project\dataset\Amazon_Big_Sales_Dataset_2026.csv")

print(df.head())
print(df.columns)
print(df.shape)
print(df.info())

# Total Products
print("Total Products:", df.shape[0])

# Average Rating
print("Average Rating:", round(df["Rating"].mean(),2))

# Total Reviews
print("Total Reviews:", df["Review_Count"].sum())

# Average Price
print("Average Price:", round(df["Price_USD"].mean(),2))

import numpy as np

df["Popularity_Score"] = (
    df["Rating"] *
    np.log1p(df["Review_Count"])    ####Business Metric
)

df.head()

hidden_gems = df[
    (df["Rating"] >= 4.5)
    &
    (df["Review_Count"] < df["Review_Count"].median())  ####Products that Need More Marketing?
]

hidden_gems.sort_values(
    by="Rating",
    ascending=False
).head(10)

risk_products = df[
    (df["Rating"] < 4)
    &
    (df["Review_Count"] > df["Review_Count"].mean())    ###Products Are Risky?
]
risk_products

category_analysis = (
    df.groupby("Category")
      .agg({
          "Rating":"mean",
          "Review_Count":"sum",         ####Category Deserves More Investment?
          "Price_USD":"mean"
      })
      .reset_index()
)

category_analysis

category_analysis["Investment_Score"] = (
    category_analysis["Rating"]
    *
    np.log1p(category_analysis["Review_Count"])
)

category_analysis.sort_values(
    by="Investment_Score",
    ascending=False
)

conditions = [

    (df["Rating"] >= 4.5)
    &
    (df["Review_Count"] >= 1000),              ##Product Portfolio Matrix

    (df["Rating"] >= 4.5)
    &
    (df["Review_Count"] < 1000),

    (df["Rating"] < 4)
    &
    (df["Review_Count"] >= 1000)

]

choices = [
    "Star Product",
    "Emerging Product",
    "Risk Product"
]

df["Product_Status"] = np.select(
    conditions,
    choices,
    default="Average Product"
)

print(df["Product_Status"].value_counts())


import matplotlib.pyplot as plt

category_reviews = (
    df.groupby("Category")["Review_Count"]
      .sum()
      .sort_values(ascending=False)
)

category_reviews.plot(kind="bar")

plt.title("Customer Engagement by Category")
plt.ylabel("Total Reviews")
plt.show()

import matplotlib.pyplot as plt

category_reviews = (
    df.groupby("Category")["Review_Count"]
      .sum()
      .sort_values(ascending=False)
)

category_reviews.plot(kind="bar")

plt.title("Customer Engagement by Category")
plt.ylabel("Total Reviews")
plt.show()

top_products = df.nlargest(
    10,
    "Popularity_Score"
)

plt.figure(figsize=(10,6))

sns.barplot(
    data=top_products,
    x="Popularity_Score",
    y="Product_Name"
)

plt.title("Top 10 Products by Popularity")
plt.show()