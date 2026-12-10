# PHASE 1 — DATA PIPELINE / ETL 
#   → Pull hospital characteristics            
#   → Join them to our ED table
#   → Validate final analytical dataset

# CMS General Hospital Information API
#              ↓
# cms_hospital_details.py
#              ↓
# hospital type / ownership / rating / etc.
#              ↓
# join on facility_id
#              ↓
# our existing 4,658-hospital table

# Importing libraries
import requests # library gives python the ability to send HTTP requests to servers/APIs
import pandas as pd # library enables python to work with tables and data

url = 'https://data.cms.gov/provider-data/api/1/datastore/query/xubh-q36u/0'
response = requests.get(url)

print(response.status_code, response.reason)

data = response.json()
print(data.keys()) # print list of keys in t
print(data['results'][0]) #print the first row of the results key
print(data['count']) #returns an integer of the total data rows in the json
all_results = [] # empty list to accumulate each batch 
offset = 0 #tells cms where to start
limit = 1500 #how many rows we want per request
# we run the same loops as last time.
while True: # keeping looping while specs are true
    params = { #params object with out offset and limit
        'offset': offset,
        'limit': limit
    }

    response = requests.get(url, params=params) # we send get request to url with our params 
    data = response.json() # we get a get reuqest back and convert to python structure

    all_results.extend(data['results']) # .extend() takes every item from data['results'] (actual hospital records from the results) and adds it individually to all_results each iteration.
    print(f'Downloaded {len(all_results)} rows') # len() num of records accumulated in all_results, f'' inserts them in to a meesage.
    if len(all_results) >= data['count']:break # break the loop if num of inserted records equals or exceeeds count of total data in response.json()
    
    offset += limit # if no break initiated, new offset becomes old offset + limit.

df = pd.DataFrame(all_results) #convert all results into a programmable table
df.to_csv(
    'data/raw/cms_hospital_details.csv',
    index = False
)


# python src/cms_hospital_details.py

