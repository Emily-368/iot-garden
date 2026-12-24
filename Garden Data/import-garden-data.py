# Import libraries
import requests

# Define the URL of the data source and the output file path
url = 'http://ras-4:5000/api/export.csv?hours=720'
output_file = 'garden-data.csv'


# Download the data from the URL and save it to a local file
try:
    response = requests.get(url, timeout=15)
    response.raise_for_status()  # Check for HTTP errors

    with open(output_file, 'wb') as f:
        f.write(response.content)

    print(f"Data successfully downloaded and saved to {output_file}")

except requests.exceptions.RequestException as e:
    print(f"Error downloading data: {e}")

