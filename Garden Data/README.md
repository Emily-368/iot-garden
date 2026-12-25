#  - Garden Database -

## Purpose:
Purpose of this file and the python scripts is for me to learn basic data modelling with python Pandas package. I'm trying to do all of this with no AI (Copilot has been disable for inline suggestions as well to actually learn the ol-fashioned way)

## How it gets the data:
- 1 script pulls from the Pi directly via HTTP
- Outputs to a CSV to then be read in the main script: data-garden.py 


## Functions:
```

get_file_age()
     Checks how old the csv is to ensure current data is being used
     Will exit the script immedietly and print script to update to current CSV and last modified datetimestamp

     Otherwise:
        Script will continue as normal
        Will still output the date timestamp of last modification

plot_rssi()
    Will check that the rssi & timestamp columns exist in the DataFrame
    Plots a line graph of RSSI over time
    Creates markers of the max and min RSSI

plot_temp() 
    Will check that the temp & timestamp columns exist in the DataFrame
    Plots a line graph of Temperature over time
    Creates markers of the max and min Temps


rssi_stats()
    Pulls all stats from the last 24hrs and prints them in the terminal:
        Average
        Maximum
        Minimum


temp_stats()
    Pulls all the stats from temp and prints in the terminal:
        Average
        Maximum
        Minimum
    This will help calibrate the temperature sensor as it's not the most accurate
        

```