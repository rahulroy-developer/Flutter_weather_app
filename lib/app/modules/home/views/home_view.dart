import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:get/get.dart';

import '../../../../config/translations/strings_enum.dart';
import '../../../components/api_error_widget.dart';
import '../../../components/custom_icon_button.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/home_controller.dart';
import 'widgets/home_shimmer.dart';
import 'widgets/weather_card.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 26.w),
          child: GetBuilder<HomeController>(
            builder: (_) => MyWidgetsAnimator(
              apiCallStatus: controller.apiCallStatus,
              loadingWidget: () => const HomeShimmer(),
              errorWidget: () => ApiErrorWidget(
                retryAction: () => controller.getUserLocation(),
              ),
              successWidget: () => ListView(
                children: [
                  20.verticalSpace,
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, Rahul!',
                              style: theme.textTheme.displayMedium,
                            ),
                            8.verticalSpace,
                            Text(
                              Strings.discoverTheWeather.tr,
                              style: theme.textTheme.displayMedium,
                            ),
                          ],
                        ),
                      ),
                      // Removed the 20.horizontalSpace and Language Button here
                      CustomIconButton(
                        onPressed: () => controller.onChangeThemePressed(),
                        icon: GetBuilder<HomeController>(
                          id: controller.themeId,
                          builder: (_) => Icon(
                            controller.isLightTheme
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            color: theme.iconTheme.color,
                          ),
                        ),
                        borderColor: theme.dividerColor,
                      ),
                    ],
                  ).animate().fade().slideX(
                    duration: 300.ms,
                    begin: -1,
                    curve: Curves.easeInSine,
                  ),
                  24.verticalSpace,

                  // --- SEARCH BAR UI ---
                  Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: TextField(
                      controller: controller.searchController,
                      onSubmitted: (value) => controller.onSearchSubmitted(value),
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search city (e.g., Kolkata, Barrackpore)...',
                        hintStyle: theme.textTheme.bodySmall,
                        prefixIcon: Icon(Icons.search, color: theme.iconTheme.color),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                      ),
                    ),
                  ).animate().fade().slideX(
                    duration: 300.ms,
                    begin: 1,
                    curve: Curves.easeInSine,
                  ),
                  8.verticalSpace,

                  // --- SAVE THIS LOCATION BUTTON ---
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () {
                        controller.saveCityToFavorites(controller.currentWeather.location.name);
                        Get.snackbar(
                          "Saved",
                          "${controller.currentWeather.location.name} added to favorites!",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: theme.primaryColor,
                          colorText: Colors.white,
                          margin: EdgeInsets.all(16.r),
                        );
                      },
                      icon: Icon(Icons.favorite_border, color: theme.primaryColor),
                      label: Text(
                        "Save this Location",
                        style: TextStyle(color: theme.primaryColor),
                      ),
                    ),
                  ).animate().fade(duration: 300.ms),
                  16.verticalSpace,

                  // --- MAIN CAROUSEL ---
                  SizedBox(
                    height: 170.h,
                    child: CarouselSlider.builder(
                      options: CarouselOptions(
                        enableInfiniteScroll: false,
                        viewportFraction: 1.0,
                        enlargeCenterPage: true,
                        onPageChanged: controller.onCardSlided,
                      ),
                      itemCount: 3,
                      itemBuilder: (context, itemIndex, pageViewIndex) {
                        return WeatherCard(weather: controller.currentWeather);
                      },
                    ).animate().fade().slideY(
                      duration: 300.ms,
                      begin: 1,
                      curve: Curves.easeInSine,
                    ),
                  ),
                  16.verticalSpace,
                  GetBuilder<HomeController>(
                    id: controller.dotIndicatorsId,
                    builder: (_) => Center(
                      child: AnimatedSmoothIndicator(
                        activeIndex: controller.activeIndex,
                        count: 3,
                        effect: WormEffect(
                          activeDotColor: theme.primaryColor,
                          dotColor: theme.colorScheme.secondary,
                          dotWidth: 10.w,
                          dotHeight: 10.h,
                        ),
                      ),
                    ),
                  ),
                  24.verticalSpace,

                  // --- MY FAVORITES SECTION ---
                  Text(
                    "My Favorites",
                    style: theme.textTheme.displayMedium,
                  ).animate().fade().slideX(
                    duration: 300.ms,
                    begin: -1,
                    curve: Curves.easeInSine,
                  ),
                  16.verticalSpace,

                  // --- DYNAMIC LIST ---
                  controller.savedWeatherCards.isEmpty
                      ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: Center(
                      child: Text(
                        "No saved locations yet.\nSearch and save one!",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                      : ListView.separated(
                    shrinkWrap: true,
                    primary: false,
                    itemCount: controller.savedWeatherCards.length,
                    separatorBuilder: (context, index) => 16.verticalSpace,
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          WeatherCard(
                            weather: controller.savedWeatherCards[index],
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.white70),
                              onPressed: () {
                                controller.removeCityFromFavorites(
                                  controller.savedWeatherCards[index].location.name,
                                );
                              },
                            ),
                          )
                        ],
                      ).animate(delay: (100 * index).ms).fade().slideY(
                        duration: 300.ms,
                        begin: 1,
                        curve: Curves.easeInSine,
                      );
                    },
                  ),
                  24.verticalSpace,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}