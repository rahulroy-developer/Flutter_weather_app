import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/theme/my_theme.dart';
import '../../../../config/translations/localization_service.dart';
import '../../../../utils/constants.dart';
import '../../../data/local/my_shared_pref.dart';
import '../../../data/models/weather_model.dart';
import '../../../services/api_call_status.dart';
import '../../../services/base_client.dart';
import '../../../services/location_service.dart';
import '../views/widgets/location_dialog.dart';

class HomeController extends GetxController {
  static HomeController get instance => Get.find();

  // Replace 'YOUR_WEATHERAPI_KEY' or pass --dart-define=WEATHER_API_KEY=your_key
  static const String _weatherApiKey = String.fromEnvironment(
    'WEATHER_API_KEY',
    defaultValue: 'YOUR_WEATHERAPI_KEY',
  );

  // Get the current language code
  var currentLanguage = LocalizationService.getCurrentLocal().languageCode;

  // Hold current weather data
  late WeatherModel currentWeather;

  // Hold the weather around the world
  List<WeatherModel> weatherArroundTheWorld = [];

  // For update
  final dotIndicatorsId = 'DotIndicators';
  final themeId = 'Theme';

  // API call status
  ApiCallStatus apiCallStatus = ApiCallStatus.loading;

  // For app theme
  var isLightTheme = MySharedPref.getThemeIsLight();

  // For weather slider and dot indicator
  var activeIndex = 1;

  // Controller to capture search text
  final searchController = TextEditingController();

  // Reactive list to hold user's favorite cities
  RxList<String> favoriteCities = <String>[].obs;

  // List to hold detailed weather data for favorite cities
  List<WeatherModel> savedWeatherCards = [];

  @override
  void onInit() async {
    super.onInit();

    // Load saved favorite cities
    _loadFavorites();

    // Get user's current location
    if (!await LocationService().hasLocationPermission()) {
      Get.dialog(const LocationDialog());
    } else {
      getUserLocation();
    }
  }

  /// Get the user location
  getUserLocation() async {
    var locationData = await LocationService().getUserLocation();

    if (locationData != null) {
      await getCurrentWeather(
        '${locationData.latitude},${locationData.longitude}',
      );
    }
  }

  /// Get current weather
  getCurrentWeather(String location) async {
    await BaseClient.safeApiCall(
      Constants.currentWeatherApiUrl,
      RequestType.get,
      queryParameters: {
        Constants.key: _weatherApiKey,
        Constants.q: location,
        Constants.lang: currentLanguage,
      },
      onSuccess: (response) async {
        currentWeather = WeatherModel.fromJson(response.data);

        await getWeatherArroundTheWorld();

        apiCallStatus = ApiCallStatus.success;
        update();
      },
      onError: (error) {
        BaseClient.handleApiError(error);

        // Revert the status to success so the previous city
        // stays on screen instead of freezing on the loading shimmer.
        apiCallStatus = ApiCallStatus.success;
        update();
      },
    );
  }

  /// Get weather around the world
  getWeatherArroundTheWorld() async {
    weatherArroundTheWorld.clear();

    final cities = ['London', 'Cairo', 'Alaska'];

    await Future.forEach(cities, (city) {
      BaseClient.safeApiCall(
        Constants.currentWeatherApiUrl,
        RequestType.get,
        queryParameters: {
          Constants.key: _weatherApiKey,
          Constants.q: city,
          Constants.lang: currentLanguage,
        },
        onSuccess: (response) {
          weatherArroundTheWorld.add(
            WeatherModel.fromJson(response.data),
          );

          update();
        },
        onError: (error) => BaseClient.handleApiError(error),
      );
    });
  }

  // ============================================================
  // FAVORITES LOGIC
  // ============================================================

  /// Load favorite cities from local storage
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    // Get saved cities, or use an empty list if none exist
    final saved = prefs.getStringList('favorite_cities') ?? [];

    favoriteCities.value = saved;

    // Fetch weather data for all saved cities
    await _fetchWeatherForFavorites();
  }

  /// Save a city to favorites
  Future<void> saveCityToFavorites(String cityName) async {
    final city = cityName.trim();

    // Don't add empty city names
    if (city.isEmpty) {
      return;
    }

    // Only add the city if it isn't already in favorites
    if (!favoriteCities.contains(city)) {
      favoriteCities.add(city);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setStringList(
        'favorite_cities',
        favoriteCities.toList(),
      );

      // Fetch weather for the newly added city
      await _fetchWeatherForFavorites();
    }
  }

  /// Remove a city from favorites
  Future<void> removeCityFromFavorites(String cityName) async {
    favoriteCities.remove(cityName);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'favorite_cities',
      favoriteCities.toList(),
    );

    // Refresh the saved weather cards
    await _fetchWeatherForFavorites();
  }

  /// Fetch weather data for all favorite cities
  Future<void> _fetchWeatherForFavorites() async {
    savedWeatherCards.clear();

    // Fetch weather for each favorite city
    for (String city in favoriteCities) {
      try {
        final response = await BaseClient.dio.get(
          Constants.currentWeatherApiUrl,
          queryParameters: {
            Constants.key: _weatherApiKey,
            Constants.q: city,
            Constants.lang: currentLanguage,
          },
        );

        savedWeatherCards.add(
          WeatherModel.fromJson(response.data),
        );
      } catch (e) {
        // Skip this city if its API request fails
        // so other favorite cities can still load.
        continue;
      }
    }

    // Tell GetX UI to rebuild
    update();
  }

  // ============================================================
  // SEARCH LOGIC
  // ============================================================

  /// When the user submits a weather search
  onSearchSubmitted(String query) async {
    if (query.trim().isNotEmpty) {
      // Hide the keyboard instantly
      FocusManager.instance.primaryFocus?.unfocus();

      // Show loading state
      apiCallStatus = ApiCallStatus.loading;
      update();

      // Search weather by city/location
      await getCurrentWeather(query.trim());

      // Clear the search field after searching
      searchController.clear();
    }
  }

  // ============================================================
  // OTHER CONTROLLER LOGIC
  // ============================================================

  /// When the user slides the weather card
  onCardSlided(index, reason) {
    activeIndex = index;

    update([dotIndicatorsId]);
  }

  /// When the user presses the change theme icon
  onChangeThemePressed() {
    MyTheme.changeTheme();

    isLightTheme = MySharedPref.getThemeIsLight();

    update([themeId]);
  }

  /// When the user presses the change language icon
  onChangeLanguagePressed() async {
    currentLanguage = currentLanguage == 'ar' ? 'en' : 'ar';

    await LocalizationService.updateLanguage(currentLanguage);

    apiCallStatus = ApiCallStatus.loading;

    update();

    await getUserLocation();

    // Refresh favorite city weather using the new language
    await _fetchWeatherForFavorites();
  }

  /// Dispose controllers when the controller is removed
  @override
  void onClose() {
    searchController.dispose();

    super.onClose();
  }
}