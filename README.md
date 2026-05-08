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

# 
error handling demonstarted in video are 
- socket exception (no internet):
Turning off wifu and hiting the back button or restarting the app. u should get the "No internet connection" msg with the Retry button. turn wifi back on, hit retry, and it should load.
api exception (non-200 status):
going to lib/services/country_api_service.dart. change '/v3.1/all' to '/v3.1/alllllll'. save and hot restart. the api will return a 404 error, and u should see the custom "HTTP 404: server returned non-200 status..." message on the screen. 
timeout exception:
in the same service file, change const Duration(seconds: 10) to const Duration(milliseconds: 1). hot restart. it will fail instantly and show "Request timed out. Please try again." 
format exception:
hard to trigger naturally unless the api breaks, but if u temporarily change jsonDecode(response.body) to jsonDecode('definitely not json'), the app will catch it and show "Unexpected data format received".