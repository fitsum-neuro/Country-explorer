Fitsum Yoseph
ATE/5804/16
Country Explorer App (API: RestCountries)

#
a flutter app that lets users browse, search, and view detailed information about countries around the world. it features a dark "midnight neon" ui, custom error handling for all network states, search debouncing, and simulated pagination.

## How to Run Locally
1. clone the repository: `git clone [your repo link]`
2. cd into the directory: `cd flutter-country-explorer`
3. install dependencies: `flutter pub get`
4. run the app: `flutter run`


## API Endpoints Used
base url: `https://restcountries.com/v3.1`
* `GET /all?fields=name,flags,flag,region,population,cca3` — fetch all countries
* `GET /name/{name}` — search countries by name
* `GET /alpha/{code}` — fetch a single country by ISO code for full details

## some info
* the pagination is simulated locally because the RestCountries api does not support native offset/limit pagination.
* some smaller territories might be missing specific fields like capital or currencies from the api.