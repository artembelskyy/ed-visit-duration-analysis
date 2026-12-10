# PHASE 1 — DATA PIPELINE / ETL                
#   ✓ Extract CMS ED data via API
#   ✓ Handle API pagination
#   ✓ Save raw data

import requests #lets python send get requests 
import pandas as pd # lets us process data into dataframes

#Importing API data rows. Each call produces up to 1500 data rows. We make a loop to collect all rows. 
url = 'https://data.cms.gov/provider-data/api/1/datastore/query/yv7e-xc69/0' #API link for the hospital performance metrics plus basic demographics i.e. facility_id, address, name, etc. We're gonna join it later with a table of expanded demographics using facility_id as a key. 
all_results = [] #a list will compile rows of data each call until break
offset = 0 #the number by which the call advances each loop, starts at 0. 
limit = 1500 #we found that the API was returning only 1500 per request. 
while True: #the while loop continues long as all_results < data
    params = { #this quary parameters dictionary tells CMS where to start and stop grabbing data rows each request, it updates each loop.
        'offset': offset, #starts at 0 the first run
        'limit': limit #caps at 1500 each run
    }

    response = requests.get(url, params=params) #sends get request to our API with specified params, HTTP response containing table data as JSON text, stores in RAM.
    data = response.json() #turns HTTP response body into a dictionary
    
    all_results.extend(data['results'])# queries dictionary for data rows  under 'results' key and appends them into our all_results list.
    print(f'Downloaded {len(all_results)} rows') #gives us a messege in terminal with a number of list items in a replacement field.
    if len(all_results) >= data['count']: #'count' is the key for total rows of data in our json which we can find via print(response.text), along with finding out that in this instance we only receive 1500 of those rows at a time with actual data each get request. If num of items in all_results starts to equal or exceed the number of total rows in 'count', we initiate break
        break

    offset += limit #otherwise new offset becomes old offset + limit and we restart the loop. until the break condition is met. 

df = pd.DataFrame(all_results) #turns all_results list into a table 
print(df.shape) #.shape extracts num of rows and columns from df, fnc print prints it in terminal. 

df.to_csv('data/raw/cms_timely_effective_care.csv', index=False)
print('Saved raw CMS data.')
#to_csv() converts DataFrame into a CSV file
#'data/raw/...' tells Python where in the project to save the csv
#index = False leaves out DataFrame's row labels.

          