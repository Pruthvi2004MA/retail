import pandas as pd
import matplotlib.pyplot as mp
import seaborn as sns
#reading cleaned csv file
df=pd.read_csv("retail.csv")
df.head()
df.info()
#describe the revenue profit unitsold inventory leve
df[['revenue', 'profit', 'units_sold', 'inventory_level']].describe()
#create new column inventory turnover
df['invntory_turnover']=df['units_sold']/df['inventory_level']
#correction of speling mistake
df.rename(columns={'invntory_turnover':'inventory_turnover'},inplace=True)
#print the new column(inventory turnover)
print(df.columns.tolist())
#check the information
print(df[['units_sold','inventory_level','inventory_turnover']].head())
#dose inventory turnover helpse to get high profit
print(df[['inventory_turnover', 'profit']].corr())
print(df[['inventory_turnover']].describe())
#visualization 
sns.scatterplot(data=df,x='inventory_turnover',y='profit')
mp.show()
#seasonal analysis which helps to high profitable season 
print(df.groupby('seasonality')[['revenue','profit']].mean())
#slov moving stock(inventory)
slow_moving=df[(df['inventory_status']=='over_stock') &(df['inventory_level']<0.5)]
print(slow_moving)
df.to_csv("retail_tableau_ready.csv", index=False)
