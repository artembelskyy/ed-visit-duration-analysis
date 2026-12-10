# PHASE 1 — DATA PIPELINE / ETL 
#  ✓ Clean missing values/types
#  ✓ Reshape long → wide
#  ✓ Create hospital-level dataset
#  ✓ Save processed dataset

# CMS API
#    ↓
# 138,084 raw rows
#    ↓
# filter ED measures
#    ↓
# clean missing/numeric values
#    ↓
# pivot to hospital level
#    ↓
# merge hospital information
#    ↓
# 4,658 hospitals × 13 columns
#    ↓
# data/processed/ed_hospital_metrics.csv

# CMS ED raw data ──────────┐
#                           ├─ clean → reshape → merge → processed dataset
# CMS hospital details ─────┘

#Importing pandas from pypi and create dataframe
import pandas as pd #allowing this script to use pandas as well

care_metrics_df = pd.read_csv( #setting the var to read the previously loaded hospital performance table 
    'data/raw/cms_timely_effective_care.csv', #via this filepath
     dtype = {'facility_id': 'string'} #while reading hosp_id as string to preserve leading zeroes, match with the other table 
)
# Finding the list of measure id's containing keyword 'emergency' in their name.
print(care_metrics_df.shape) # prints num of rows and columns 
print(care_metrics_df.head()) # first five rows + labels 
print( 
    care_metrics_df.loc[ # looks for rows marked true and their specified corresponding values 
        care_metrics_df['measure_name'].str.contains('emergency', case = False, na = False), # marks all strings with the keyword as true in the measure_name column, ignoring case and discounting missing values as false. 
        ['measure_id','measure_name'] #returns corresponding measure id's and measure names for the matching true parameters in the search column. 
    ].drop_duplicates() # discounts duplicates
)
#Isolating ED Measures and Preparing their Scores for Cleaning and Pivoting

#list of measure id's containing keyword 'emergency' in their measure name, OP_22 in condition, verifyied to reflect emergency department-related metrics.
ed_metrics = ['EDV','OP_18a','OP_18b','OP_18c','OP_18d','OP_22'] 
#marks rows true with measure id's that correspond with the 6 ones we isolated in ed_metrics. Creates a smaller, ed-centered table for us to work with.
ed_metrics_df = care_metrics_df[care_metrics_df['measure_id'].isin(ed_metrics)] 
# a copy of our working ed-centered table for us to process without changing the original.
ed_metrics_df = ed_metrics_df.copy() 
#seraching the score column and replacing any Not Available with pandas marker for missing data (pd.NA), saving the result back to the score column.
ed_metrics_df['score'] = ed_metrics_df['score'].replace('Not Available', pd.NA) 

# We want to pivot our selected subset. The pivot won't happen with duplicates present. To avoid an error, er first checked for duplicates.
# Cleaing: flagging duplicates. .duplicated method flags all repeating rows with values that match between columns specified in the subset, flags every occurence 'true' with keep = false. Can exclude first or last row of the duplicate occurence depening on if keep = first/last.
duplicates = ed_metrics_df.duplicated(
    subset =['facility_id', 'measure_id'],
    keep = False
)
print(ed_metrics_df[duplicates].shape) #printing num of (rows, columns) for all marked true (duplicates). None found. We may proceed with the pivot. 

#Right now our table is displayed in a long format with 
# Cleaning: pivoting the table
ed_wide = ed_metrics_df.pivot( #.pivot takes specified labels and values from our subset of the long csv data and arranges it in a wide format.
    index = 'facility_id', # the column upon which each row is based
    columns = 'measure_id', # takes measure ids, present as values in our data subset and turns them in to column labels.
    values = 'score' # displays scores corresponding with different measure ids as values under said new measure id columns. 
)

# # print(ed_wide.head())

# # Cleaning: converting scores into numbers (EDV excluded bc it is in strings) 
numeric_columns = ['OP_18a', 'OP_18b', 'OP_18c', 'OP_18d', 'OP_22'] #we specify a column list to be converted to numbers
ed_wide[numeric_columns] = ed_wide[numeric_columns].apply( #we index our column label list in our data subset and use .apply to apply . to_numberic fnc across indexed columns to a number dtype (int or float) while using errors = 'coerce' to mark any failed conversions as missing numeric values (NaN).
    pd.to_numeric,
    errors = 'coerce'
)
# print(ed_wide.dtypes)

# Preparing for the first merge.
# Our pivot didn't preserve hospital info columns from the original ed_metrics_df. We could have specified them as additional index columns during the pivot, but that runs the danger of duplicating facility ids and splitting care metrics into separate rows if inconsistencies in hospital_info naming exist. To avoid that, we will create a new data subset with hospital info columns only, keep the first row per facility_id, and merge it from the left with ed_wide using facility_id as key.
hospital_info = care_metrics_df[ #we select the listed columns we want to keep from care_metrics_df.
    [
        'facility_id',
        'facility_name',
        'address',
        'citytown',
        'state',
        'zip_code',
        'countyparish'
    ]
].drop_duplicates(subset = 'facility_id') #by default, .drop_duplicates preserves the first row from any repeating facility_id rows (since facility_id is tagged in the subset).

# # print(hospital_info.shape)
# # print(hospital_info.head())

# JOIN 
# Joining our sub-tables together via facility_id as a mutual key. how = 'left' means our hospital_info table stays on the left with all data rows preserved. Only the rows that match the left table's keys are added from the ed_wide, though multiple matching keys can duplicate left table's rows. The two key columns merge into one. Extra keys not found in the left table aren't added. Rows of the left table without matches from ed_wide are filled with NaN on the ed_wide side. 
final_df = hospital_info.merge(
    ed_wide,
    on = 'facility_id',
    how = 'left'
)
# # print(final_df.shape)
# # print(final_df.head())

# CLEAN: Swapping measure_id column labels for their readable measure_name counterparts.
# final_df.rename passes the dictionary through the our final_df, the dictionary maps each old column name to the new, labels not specified in the dictionary are skipped. We reassign the new table to the existing final_df variable.
final_df = final_df.rename(columns = {
    'EDV': 'ed_volume',
    'OP_18a': 'median_ed_time_all',
    'OP_18b': 'median_ed_time_discharged',
    'OP_18c': 'median_ed_time_psych',
    'OP_18d': 'median_ed_time_transferred',
    'OP_22': 'left_without_being_seen'
})
# print(final_df.columns.tolist()) # complete table of 4658 hospitals and 13 variables
# print('Saved processed ED dataset.')

# Brining our previously-loaded hospital details table into the script
hospital_df = pd.read_csv(
        'data/raw/cms_hospital_details.csv',
        dtype = {'facility_id':'string'} # changing facility ID to string to match dtype in ed_wide and be used as the key               
)

# Isolating only the information we want from the hospital_details table.
hospital_details = hospital_df[
    [
        'facility_id',
        'hospital_type',
        'hospital_ownership',
        'emergency_services',
        'hospital_overall_rating'
    ]
]
# print(hospital_details.head())
# print(hospital_details.shape)
# print(hospital_details['facility_id'].duplicated().sum())

#Joining tables again. This time adding hospital_details to our final_df, with it being on the left. Following the same method and principles described in a prior join.
final_df = final_df.merge(
        hospital_details,
        on = 'facility_id',
        how = 'left'    
)


# Cleaninng: Converting numerical strings to numeric dtype and nonnumerics to NaN.
# We are searching hospital_overall_rating column in our final_df again, this time converting any value that can be converted to numeric dtype, while setting other nonnumeric to NaN via errors = 'coerce'.
final_df['hospital_overall_rating'] = pd.to_numeric(
    final_df['hospital_overall_rating'],
    errors = 'coerce' # 
)

# SAVING: setting our final_df table into a separate csv file via a specified filepath. 
final_df.to_csv(
    'data/processed/ed_merged_hospital_metrics.csv',
    index = False
)

# SUMMARY: displaying any key insights in the terminal
print(f'Processed {len(final_df)} hospitals.') #printing number of rows in our fininshed table
print(final_df.isna().sum()) # detecting and summing the number of empty cells in each column in our table
print('Saved processed ED dataset.')
print(final_df['hospital_overall_rating'].value_counts(dropna = False)) #scans the rating column and counts all values, including NaN.
print(final_df['facility_id'].duplicated().sum()) #summing any duplicates. 

# python src/clean_merge_cms_data.py